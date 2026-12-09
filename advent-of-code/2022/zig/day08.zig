const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    const grid = try c.lines(a, source);
    const h = grid.len;
    const w = grid[0].len;
    if (w == 0) return error.EmptyGrid;
    for (grid) |row| {
        if (row.len != w) return error.RaggedGrid;
        for (row) |ch| if (!std.ascii.isDigit(ch)) return error.InvalidHeight;
    }
    var visible: usize = 0;
    var best: usize = 0;
    for (0..h) |y| for (0..w) |x| {
        var seen = false;
        var score: usize = 1;
        for ([_][2]i64{ .{ 1, 0 }, .{ -1, 0 }, .{ 0, 1 }, .{ 0, -1 } }) |d| {
            var xx: i64 = @intCast(x);
            var yy: i64 = @intCast(y);
            var distance: usize = 0;
            var blocked = false;
            while (true) {
                xx += d[0];
                yy += d[1];
                if (xx < 0 or yy < 0 or xx >= w or yy >= h) break;
                distance += 1;
                if (grid[@intCast(yy)][@intCast(xx)] >= grid[y][x]) {
                    blocked = true;
                    break;
                }
            }
            seen = seen or !blocked;
            score *= distance;
        }
        if (seen) visible += 1;
        best = @max(best, score);
    };
    return c.answer(a, if (part == 1) visible else best);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "30373\n25512\n65332\n33549\n35390\n", 1, "21");
    try c.expect(a, @This(), "30373\n25512\n65332\n33549\n35390\n", 2, "8");
}
