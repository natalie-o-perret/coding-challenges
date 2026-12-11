const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var total: i64 = 0;
    for (try c.lines(a, source)) |line| {
        if (line.len != 3 or line[1] != ' ' or line[0] < 'A' or line[0] > 'C' or line[2] < 'X' or line[2] > 'Z') return error.InvalidRound;
        const opponent: i64 = line[0] - 'A';
        const code: i64 = line[2] - 'X';
        const mine = if (part == 1) code else @mod(opponent + code - 1, 3);
        total += mine + 1 + @mod(mine - opponent + 1, 3) * 3;
    }
    return c.answer(a, total);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "A Y\nB X\nC Z\n", 1, "15");
    try c.expect(a, @This(), "A Y\nB X\nC Z\n", 2, "12");
}
