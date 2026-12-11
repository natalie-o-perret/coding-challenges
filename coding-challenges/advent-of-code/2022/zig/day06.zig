const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    const input = std.mem.trim(u8, source, "\r\n");
    const width: usize = if (part == 1) 4 else 14;
    var counts = [_]usize{0} ** 256;
    var distinct: usize = 0;
    for (input, 0..) |ch, i| {
        if (counts[ch] == 0) distinct += 1;
        counts[ch] += 1;
        if (i >= width) {
            counts[input[i - width]] -= 1;
            if (counts[input[i - width]] == 0) distinct -= 1;
        }
        if (i + 1 >= width and distinct == width) return c.answer(a, i + 1);
    }
    return error.NoMarker;
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "mjqjpqmgbljsphdztnvjfqwrcgsmlb\n", 1, "7");
    try c.expect(a, @This(), "mjqjpqmgbljsphdztnvjfqwrcgsmlb\n", 2, "19");
}
