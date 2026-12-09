const std = @import("std");
const c = @import("common.zig");
fn height(ch: u8) !u8 {
    return switch (ch) {
        'S' => 0,
        'E' => 25,
        'a'...'z' => ch - 'a',
        else => error.InvalidHeight,
    };
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    const grid = try c.lines(a, source);
    const w = grid[0].len;
    if (w == 0) return error.EmptyGrid;
    var end: ?usize = null;
    var start: ?usize = null;
    for (grid, 0..) |row, y| {
        if (row.len != w) return error.RaggedGrid;
        for (row, 0..) |ch, x| {
            _ = try height(ch);
            if (ch == 'E') {
                if (end != null) return error.DuplicateEnd;
                end = y * w + x;
            }
            if (ch == 'S') {
                if (start != null) return error.DuplicateStart;
                start = y * w + x;
            }
        }
    }
    if (end == null or start == null) return error.MissingEndpoint;
    const distance = try a.alloc(i64, w * grid.len);
    @memset(distance, -1);
    var queue: std.ArrayList(usize) = .empty;
    try queue.append(a, end.?);
    distance[end.?] = 0;
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const p = queue.items[head];
        const x: i64 = @intCast(p % w);
        const y: i64 = @intCast(p / w);
        const current = try height(grid[@intCast(y)][@intCast(x)]);
        if ((part == 1 and p == start.?) or (part == 2 and current == 0)) return c.answer(a, distance[p]);
        for ([_][2]i64{ .{ 1, 0 }, .{ -1, 0 }, .{ 0, 1 }, .{ 0, -1 } }) |d| {
            const xx = x + d[0];
            const yy = y + d[1];
            if (xx < 0 or yy < 0 or xx >= w or yy >= grid.len) continue;
            const next: usize = @as(usize, @intCast(yy)) * w + @as(usize, @intCast(xx));
            if (distance[next] >= 0 or try height(grid[@intCast(yy)][@intCast(xx)]) + 1 < current) continue;
            distance[next] = distance[p] + 1;
            try queue.append(a, next);
        }
    }
    return error.NoPath;
}
pub fn tests(a: c.Allocator) !void {
    const sample = "Sabqponm\nabcryxxl\naccszExk\nacctuvwj\nabdefghi\n";
    try c.expect(a, @This(), sample, 1, "31");
    try c.expect(a, @This(), sample, 2, "29");
}
