const std = @import("std");
const c = @import("common.zig");
pub fn mix(a: c.Allocator, source: []const u8, rounds: usize, multiplier: i128) !i128 {
    const ns = try c.ints(a, source);
    if (ns.len < 2) return error.NotEnoughNumbers;
    const values = try a.alloc(i128, ns.len);
    var order: std.ArrayList(usize) = .empty;
    var zero: ?usize = null;
    for (ns, 0..) |n, i| {
        values[i] = @as(i128, n) * multiplier;
        try order.append(a, i);
        if (n == 0) {
            if (zero != null) return error.MultipleZeroes;
            zero = i;
        }
    }
    if (zero == null) return error.MissingZero;
    for (0..rounds) |_| for (values, 0..) |value, id| {
        const old = std.mem.indexOfScalar(usize, order.items, id).?;
        _ = order.orderedRemove(old);
        const index: usize = @intCast(@mod(@as(i128, @intCast(old)) + value, @as(i128, @intCast(order.items.len))));
        try order.insert(a, index, id);
    };
    const anchor = std.mem.indexOfScalar(usize, order.items, zero.?).?;
    var total: i128 = 0;
    for ([_]usize{ 1000, 2000, 3000 }) |offset| total += values[order.items[(anchor + offset) % order.items.len]];
    return total;
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    return c.answer(a, try mix(a, source, if (part == 1) 1 else 10, if (part == 1) 1 else 811589153));
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "1\n2\n-3\n3\n-2\n0\n4\n", 1, "3");
    try c.expect(a, @This(), "1\n2\n-3\n3\n-2\n0\n4\n", 2, "1623178306");
    std.debug.assert(try mix(a, "1\n1\n0\n", 1, 1) == 2);
}
