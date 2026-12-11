const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var result: usize = 0;
    for (try c.lines(a, source)) |line| {
        var values: [4]i64 = undefined;
        var it = std.mem.tokenizeAny(u8, line, "-,");
        for (&values) |*v| v.* = try std.fmt.parseInt(i64, it.next() orelse return error.InvalidRange, 10);
        if (it.next() != null or values[0] > values[1] or values[2] > values[3]) return error.InvalidRange;
        const contained = (values[0] <= values[2] and values[1] >= values[3]) or (values[2] <= values[0] and values[3] >= values[1]);
        if (if (part == 1) contained else @max(values[0], values[2]) <= @min(values[1], values[3])) result += 1;
    }
    return c.answer(a, result);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "2-8,3-7\n2-4,4-6\n1-2,8-9\n", 1, "1");
    try c.expect(a, @This(), "2-8,3-7\n2-4,4-6\n1-2,8-9\n", 2, "2");
}
