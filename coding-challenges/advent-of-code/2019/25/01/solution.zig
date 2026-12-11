const std = @import("std");
const ic = @import("year").intcode;
const Allocator = std.mem.Allocator;
const Status = enum { blocked, halted, running };
const Reply = struct { text: []const u8, state: Status };
const Room = struct { name: []const u8, doors: []const []const u8, items: []const []const u8 };
const Graph = std.StringHashMap(std.StringHashMap([]const u8));
const Item = struct { location: []const u8, name: []const u8 };
const Checkpoint = struct { location: []const u8, direction: []const u8 };

fn password(text: []const u8) ?[]const u8 {
    const start = (std.mem.indexOf(u8, text, "typing ") orelse return null) + 7;
    const tail = text[start..];
    const end = std.mem.indexOf(u8, tail, " on the keypad") orelse return null;
    if (end == 0) return null;
    for (tail[0..end]) |c| if (!std.ascii.isDigit(c)) return null;
    return tail[0..end];
}

fn section(a: Allocator, text: []const u8, heading: []const u8) ![]const []const u8 {
    var lines = std.mem.splitScalar(u8, text, '\n');
    var found = false;
    var values: std.ArrayList([]const u8) = .empty;
    while (lines.next()) |line| {
        if (!found) {
            if (std.mem.eql(u8, line, heading)) found = true;
        } else {
            if (!std.mem.startsWith(u8, line, "- ")) break;
            try values.append(a, line[2..]);
        }
    }
    return values.toOwnedSlice(a);
}

fn room(a: Allocator, text: []const u8) !Room {
    var lines = std.mem.splitScalar(u8, text, '\n');
    var offset: usize = 0;
    var name: ?[]const u8 = null;
    var tail: []const u8 = text;
    while (lines.next()) |line| {
        if (std.mem.startsWith(u8, line, "== ") and std.mem.endsWith(u8, line, " ==") and line.len >= 6) {
            name = line[3 .. line.len - 3];
            tail = text[offset..];
        }
        offset += line.len + 1;
    }
    return .{ .name = name orelse return error.MissingRoomDescription, .doors = try section(a, tail, "Doors here lead:"), .items = try section(a, tail, "Items here:") };
}

fn exchange(a: Allocator, vm: *ic.Vm, command: ?[]const u8) !Reply {
    if (command) |line| {
        for (line) |c| try vm.push(c);
        try vm.push(10);
    }
    var output: std.ArrayList(u8) = .empty;
    errdefer output.deinit(a);
    // shortcut: bounded trials reject non-terminating traps, raise limits for larger adventures
    while (output.items.len < 100_000) {
        switch (try vm.runLimited(1_000_000)) {
            .output => |value| {
                if (value < 0 or value >= 128) return error.NonAsciiAdventureOutput;
                try output.append(a, @intCast(value));
            },
            .blocked => return .{ .text = try output.toOwnedSlice(a), .state = .blocked },
            .halted => return .{ .text = try output.toOwnedSlice(a), .state = .halted },
            .running => return .{ .text = try output.toOwnedSlice(a), .state = .running },
        }
    }
    return .{ .text = try output.toOwnedSlice(a), .state = .running };
}

fn contains(values: []const []const u8, item: []const u8) bool {
    for (values) |value| if (std.mem.eql(u8, value, item)) return true;
    return false;
}

fn safeItem(a: Allocator, snapshot: *const ic.Vm, item: []const u8) !bool {
    var trial = try snapshot.clone();
    defer trial.deinit();
    const taken = try exchange(a, &trial, try std.fmt.allocPrint(a, "take {s}", .{item}));
    if (taken.state != .blocked) return false;
    const inventory = try exchange(a, &trial, "inv");
    if (inventory.state != .blocked or !contains(try section(a, inventory.text, "Items in your inventory:"), item)) return false;
    const dropped = try exchange(a, &trial, try std.fmt.allocPrint(a, "drop {s}", .{item}));
    if (dropped.state != .blocked) return false;
    const remaining = try exchange(a, &trial, "inv");
    return remaining.state == .blocked and !contains(try section(a, remaining.text, "Items in your inventory:"), item);
}

fn route(a: Allocator, graph: *const Graph, start: []const u8, target: []const u8) ![]const []const u8 {
    const Node = struct { name: []const u8, path: []const []const u8 };
    var queue: std.ArrayList(Node) = .empty;
    var seen = std.StringHashMap(void).init(a);
    defer queue.deinit(a);
    defer seen.deinit();
    try queue.append(a, .{ .name = start, .path = &.{} });
    try seen.put(start, {});
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const entry = queue.items[head];
        if (std.mem.eql(u8, entry.name, target)) return entry.path;
        var edges = graph.get(entry.name).?.iterator();
        while (edges.next()) |edge| {
            const neighbour = edge.value_ptr.*;
            if (seen.contains(neighbour)) continue;
            try seen.put(neighbour, {});
            const path = try a.alloc([]const u8, entry.path.len + 1);
            @memcpy(path[0..entry.path.len], entry.path);
            path[entry.path.len] = edge.key_ptr.*;
            try queue.append(a, .{ .name = neighbour, .path = path });
        }
    }
    return error.DisconnectedAdventureMap;
}

fn travel(a: Allocator, vm: *ic.Vm, graph: *const Graph, current: *[]const u8, target: []const u8) !void {
    for (try route(a, graph, current.*, target)) |direction| {
        const reply = try exchange(a, vm, direction);
        if (reply.state != .blocked) return error.FailedToFollowRoute;
        current.* = (try room(a, reply.text)).name;
    }
    if (!std.mem.eql(u8, current.*, target)) return error.RouteReachedWrongRoom;
}

fn subsets(a: Allocator, snapshot: *const ic.Vm, held: []const []const u8, direction: []const u8) !?[]const u8 {
    var trial = try snapshot.clone();
    defer trial.deinit();
    if (held.len == 0) return password((try exchange(a, &trial, direction)).text);
    const dropped = try exchange(a, &trial, try std.fmt.allocPrint(a, "drop {s}", .{held[0]}));
    if (dropped.state != .blocked) return error.CouldNotPrepareInventorySubset;
    if (try subsets(a, &trial, held[1..], direction)) |code| return code;
    return subsets(a, snapshot, held[1..], direction);
}

fn solve(a: Allocator, source: []const u8) ![]const u8 {
    const program = try ic.parse(a, source);
    var initial = try ic.Vm.init(a, program);
    defer initial.deinit();
    const opening = try exchange(a, &initial, null);
    if (password(opening.text)) |code| return code;
    if (opening.state != .blocked) return error.AdventureDidNotRequestCommand;
    const first = (try room(a, opening.text)).name;
    var snapshots = std.StringHashMap(ic.Vm).init(a);
    var descriptions = std.StringHashMap([]const u8).init(a);
    var graph = Graph.init(a);
    var queue: std.ArrayList([]const u8) = .empty;
    var items: std.ArrayList(Item) = .empty;
    defer {
        var states = snapshots.valueIterator();
        while (states.next()) |vm| vm.deinit();
        var maps = graph.valueIterator();
        while (maps.next()) |map| map.deinit();
        snapshots.deinit();
        descriptions.deinit();
        graph.deinit();
        queue.deinit(a);
        items.deinit(a);
    }
    try snapshots.put(first, try initial.clone());
    try descriptions.put(first, opening.text);
    try graph.put(first, std.StringHashMap([]const u8).init(a));
    try queue.append(a, first);
    var checkpoint: ?Checkpoint = null;
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const current = queue.items[head];
        const info = try room(a, descriptions.get(current).?);
        const snapshot = snapshots.get(current).?;
        for (info.items) |item| {
            if (try safeItem(a, &snapshot, item)) try items.append(a, .{ .location = current, .name = item });
        }
        for (info.doors) |direction| {
            if (!contains(&.{ "north", "south", "east", "west" }, direction)) return error.UnknownDirection;
            var trial = try snapshot.clone();
            var retained = false;
            defer if (!retained) trial.deinit();
            const reply = try exchange(a, &trial, direction);
            if (password(reply.text)) |code| return code;
            if (reply.state != .blocked) return error.MovementDidNotReturnToPrompt;
            if (std.mem.indexOf(u8, reply.text, "Alert!") != null) {
                checkpoint = .{ .location = current, .direction = direction };
                continue;
            }
            const destination = (try room(a, reply.text)).name;
            try graph.getPtr(current).?.put(direction, destination);
            if (!snapshots.contains(destination)) {
                try snapshots.put(destination, trial);
                retained = true;
                try descriptions.put(destination, reply.text);
                try graph.put(destination, std.StringHashMap([]const u8).init(a));
                try queue.append(a, destination);
            }
        }
    }
    const floor = checkpoint orelse return error.PressureFloorNotFound;
    var vm = try initial.clone();
    defer vm.deinit();
    var current = first;
    for (items.items) |item| {
        try travel(a, &vm, &graph, &current, item.location);
        const taken = try exchange(a, &vm, try std.fmt.allocPrint(a, "take {s}", .{item.name}));
        if (taken.state != .blocked) return error.CouldNotCollectSafeItem;
    }
    try travel(a, &vm, &graph, &current, floor.location);
    const inventory = try exchange(a, &vm, "inv");
    const held = try section(a, inventory.text, "Items in your inventory:");
    if (inventory.state != .blocked or held.len != items.items.len) return error.InventoryMismatch;
    for (items.items) |item| if (!contains(held, item.name)) return error.InventoryMismatch;
    return (try subsets(a, &vm, held, floor.direction)) orelse error.NoInventorySubsetPassed;
}

pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    try ic.selfTest(a);
    std.debug.assert(std.mem.eql(u8, password("typing 98765 on the keypad").?, "98765"));
    std.debug.assert(password("Room 42") == null);
    std.debug.assert(std.mem.eql(u8, (try room(a, "== Old ==\n\n== Dock ==\nDoors here lead:\n- east\n\nItems here:\n- coin\n")).name, "Dock"));
    var loop = try ic.Vm.init(a, &.{ 1105, 1, 0 });
    defer loop.deinit();
    std.debug.assert((try exchange(a, &loop, null)).state == .running);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, input)});
}
