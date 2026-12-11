const std = @import("std");
const Node = struct { name: []const u8, children: std.ArrayList(usize) = .empty, defined: bool = false };

fn intern(a: std.mem.Allocator, nodes: *std.ArrayList(Node), name: []const u8) !usize {
    if (name.len == 0) return error.InvalidDevice;
    for (name) |c| if (c < 'a' or c > 'z') return error.InvalidDevice;
    for (nodes.items, 0..) |node, i| if (std.mem.eql(u8, node.name, name)) return i;
    try nodes.append(a, .{ .name = name });
    return nodes.items.len - 1;
}

fn paths(nodes: []const Node, node: usize, old_seen: u2, required: bool, memo: [][4]u128, states: [][4]u8) anyerror!u128 {
    const name = nodes[node].name;
    const seen = old_seen | @as(u2, if (std.mem.eql(u8, name, "dac")) 1 else if (std.mem.eql(u8, name, "fft")) 2 else 0);
    if (std.mem.eql(u8, name, "out")) return @intFromBool(!required or seen == 3);
    if (states[node][seen] == 2) return memo[node][seen];
    if (states[node][seen] == 1) return error.CyclicGraph;
    states[node][seen] = 1;
    var total: u128 = 0;
    for (nodes[node].children.items) |child| total += try paths(nodes, child, seen, required, memo, states);
    states[node][seen] = 2;
    memo[node][seen] = total;
    return total;
}

fn solve(allocator: std.mem.Allocator, source: []const u8, required: bool) !u128 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var nodes: std.ArrayList(Node) = .empty;
    const start = try intern(a, &nodes, if (required) "svr" else "you");
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0) continue;
        var fields = std.mem.splitScalar(u8, line, ':');
        const name = fields.next().?;
        const outputs = fields.next() orelse return error.InvalidDevice;
        if (fields.next() != null) return error.InvalidDevice;
        const id = try intern(a, &nodes, name);
        if (nodes.items[id].defined) return error.DuplicateDevice;
        nodes.items[id].defined = true;
        var children = std.mem.tokenizeAny(u8, outputs, " \t");
        while (children.next()) |child| {
            const target = try intern(a, &nodes, child);
            try nodes.items[id].children.append(a, target);
        }
    }
    const memo = try a.alloc([4]u128, nodes.items.len);
    const states = try a.alloc([4]u8, nodes.items.len);
    @memset(states, .{ 0, 0, 0, 0 });
    return paths(nodes.items, start, 0, required, memo, states);
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "you: a b\na: out\nb: out\n", false) == 2);
    std.debug.assert(try solve(a, "svr: dac\ndac: fft\nfft: out\n", true) == 1);
    std.debug.assert(try solve(a, "svr: fft\nfft: dac\ndac: out\n", true) == 1);
    std.debug.assert(try solve(a, "svr: fft\nfft: out\n", true) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
