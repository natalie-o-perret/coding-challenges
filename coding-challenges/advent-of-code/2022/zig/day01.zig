const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var totals: std.ArrayList(i64) = .empty;
    var total: i64 = 0;
    for (try c.lines(a, source)) |line| {
        if (line.len == 0) {
            try totals.append(a, total);
            total = 0;
        } else total += try std.fmt.parseInt(i64, line, 10);
    }
    try totals.append(a, total);
    std.mem.sort(i64, totals.items, {}, std.sort.desc(i64));
    total = 0;
    for (totals.items[0..@min(totals.items.len, if (part == 1) @as(usize, 1) else 3)]) |n| total += n;
    return c.answer(a, total);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "10\n20\n\n5\n\n40\n\n1\n", 1, "40");
    try c.expect(a, @This(), "10\n20\n\n5\n\n40\n\n1\n", 2, "75");
}
