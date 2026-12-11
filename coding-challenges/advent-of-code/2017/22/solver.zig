const std = @import("std");
pub fn infect(a: std.mem.Allocator, source: []const u8, bursts: usize, evolved: bool) !usize {
    const text = std.mem.trim(u8, source, "\r\n");
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(a);
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| try rows.append(a, std.mem.trimEnd(u8, line, "\r"));
    const n = rows.items.len;
    if (n % 2 == 0) return error.InvalidGrid;
    var nodes = std.AutoHashMap([2]i32, u8).init(a);
    defer nodes.deinit();
    for (rows.items, 0..) |row, y| {
        if (row.len != n) return error.InvalidGrid;
        for (row, 0..) |c, x| {
            if (c == '#') {
                try nodes.put(.{ @as(i32, @intCast(x)) - @as(i32, @intCast(n / 2)), @as(i32, @intCast(y)) - @as(i32, @intCast(n / 2)) }, 2);
            } else if (c != '.') return error.InvalidNode;
        }
    }
    const moves = [4][2]i32{ .{ 0, -1 }, .{ 1, 0 }, .{ 0, 1 }, .{ -1, 0 } };
    var x: i32 = 0;
    var y: i32 = 0;
    var direction: i32 = 0;
    var answer: usize = 0;
    for (0..bursts) |_| {
        const key = [2]i32{ x, y };
        const state = nodes.get(key) orelse 0;
        const turn: i32 = if (evolved) @as(i32, state) - 1 else if (state == 2) 1 else -1;
        direction = @mod(direction + turn, 4);
        const next = (state + @as(u8, if (evolved) 1 else 2)) % 4;
        if (next == 0) {
            _ = nodes.remove(key);
        } else {
            try nodes.put(key, next);
        }
        if (next == 2) answer += 1;
        const move = moves[@intCast(direction)];
        x += move[0];
        y += move[1];
    }
    return answer;
}
