const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var x: i64 = 1;
    var cycle: i64 = 0;
    var signal: i64 = 0;
    var pixels: std.ArrayList(u8) = .empty;
    for (try c.lines(a, source)) |line| {
        const noop = std.mem.eql(u8, line, "noop");
        if (!noop and !std.mem.startsWith(u8, line, "addx ")) return error.InvalidInstruction;
        const add = if (noop) 0 else try std.fmt.parseInt(i64, line[5..], 10);
        const ticks: usize = if (noop) 1 else 2;
        for (0..ticks) |_| {
            const col = @mod(cycle, 40);
            if (col == 0 and cycle != 0) try pixels.append(a, '\n');
            try pixels.append(a, if (@abs(col - x) <= 1) '#' else '.');
            cycle += 1;
            if (cycle <= 220 and @mod(cycle - 20, 40) == 0) signal += cycle * x;
        }
        x += add;
    }
    return if (part == 1) c.answer(a, signal) else pixels.toOwnedSlice(a);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "noop\naddx 3\naddx -5\n", 1, "0");
    try c.expect(a, @This(), "noop\naddx 3\naddx -5\n", 2, "#####");
}
