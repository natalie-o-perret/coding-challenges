const std = @import("std");
const ic = @import("../intcode.zig");
const Point = struct { x: i64, y: i64 };
const directions = [_]Point{ .{ .x = 0, .y = -1 }, .{ .x = 0, .y = 1 }, .{ .x = -1, .y = 0 }, .{ .x = 1, .y = 0 } };
const Tiles = std.AutoHashMap(Point, i64);
const Exploration = struct { tiles: Tiles, oxygen: Point, distance: usize };
const State = struct { p: Point, vm: ic.Vm, steps: usize };
fn move(vm: ic.Vm, command: i64) !struct { ic.Vm, i64 } {
    var next = try vm.clone();
    errdefer next.deinit();
    try next.push(command);
    const status = switch (try next.run()) {
        .output => |n| if (n >= 0 and n <= 2) n else return error.InvalidDroidResponse,
        else => return error.InvalidDroidResponse,
    };
    switch (try next.run()) {
        .blocked => {},
        else => return error.DroidDidNotWait,
    }
    return .{ next, status };
}
fn explore(a: std.mem.Allocator, program: []const i64) !Exploration {
    var tiles = Tiles.init(a);
    errdefer tiles.deinit();
    try tiles.put(.{ .x = 0, .y = 0 }, 1);
    var queue: std.ArrayList(State) = .empty;
    defer {
        for (queue.items) |*s| s.vm.deinit();
        queue.deinit(a);
    }
    try queue.append(a, .{ .p = .{ .x = 0, .y = 0 }, .vm = try ic.Vm.init(a, program), .steps = 0 });
    var oxygen: ?Point = null;
    var distance: usize = 0;
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const s = queue.items[head];
        for (directions, 0..) |d, k| {
            const p = Point{ .x = s.p.x + d.x, .y = s.p.y + d.y };
            if (tiles.contains(p)) continue;
            var next, const status = try move(s.vm, @intCast(k + 1));
            try tiles.put(p, status);
            if (status != 0) {
                try queue.append(a, .{ .p = p, .vm = next, .steps = s.steps + 1 });
            } else next.deinit();
            if (status == 2) {
                if (oxygen != null) return error.MultipleOxygenSystems;
                oxygen = p;
                distance = s.steps + 1;
            }
        }
    }
    return .{ .tiles = tiles, .oxygen = oxygen orelse return error.NoOxygenSystem, .distance = distance };
}
fn fill(a: std.mem.Allocator, tiles: Tiles, oxygen: Point) !usize {
    const Node = struct { p: Point, steps: usize };
    var queue: std.ArrayList(Node) = .empty;
    defer queue.deinit(a);
    var seen = std.AutoHashMap(Point, void).init(a);
    defer seen.deinit();
    try queue.append(a, .{ .p = oxygen, .steps = 0 });
    try seen.put(oxygen, {});
    var longest: usize = 0;
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const s = queue.items[head];
        longest = @max(longest, s.steps);
        for (directions) |d| {
            const p = Point{ .x = s.p.x + d.x, .y = s.p.y + d.y };
            if ((tiles.get(p) orelse 0) != 0 and !seen.contains(p)) {
                try seen.put(p, {});
                try queue.append(a, .{ .p = p, .steps = s.steps + 1 });
            }
        }
    }
    return longest;
}
pub fn solve(a: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    const program = try ic.parse(a, text);
    defer a.free(program);
    var result = try explore(a, program);
    defer result.tiles.deinit();
    return std.fmt.allocPrint(a, "{d}", .{if (part == 1) result.distance else try fill(a, result.tiles, result.oxygen)});
}
pub fn selfTest(a: std.mem.Allocator) !void {
    var result = try explore(a, &.{ 3, 200, 1008, 201, 0, 202, 1005, 202, 21, 1008, 200, 2, 202, 1005, 202, 42, 104, 0, 1105, 1, 0, 1008, 200, 1, 202, 1005, 202, 33, 104, 0, 1105, 1, 0, 1101, 1, 0, 201, 104, 2, 1105, 1, 0, 1101, 0, 0, 201, 104, 1, 1105, 1, 0 });
    defer result.tiles.deinit();
    std.debug.assert(result.distance == 1 and result.oxygen.x == 0 and result.oxygen.y == -1 and result.tiles.count() == 8 and try fill(a, result.tiles, result.oxygen) == 1);
}
