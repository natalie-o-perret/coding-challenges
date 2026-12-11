const std = @import("std");
const c = @import("common.zig");
const Big = std.math.big.int.Managed;
fn decode(a: c.Allocator, source: []const u8) !Big {
    if (source.len == 0) return error.EmptySnafu;
    const five = try Big.initSet(a, @as(u8, 5));
    var value = try Big.initSet(a, @as(u8, 0));
    for (source) |ch| {
        const digit: i8 = switch (ch) {
            '2' => 2,
            '1' => 1,
            '0' => 0,
            '-' => -1,
            '=' => -2,
            else => return error.InvalidSnafu,
        };
        var multiplied = try Big.init(a);
        try multiplied.mul(&value, &five);
        var next = try Big.init(a);
        try next.addScalar(&multiplied, digit);
        value = next;
    }
    return value;
}
fn encode(a: c.Allocator, number: Big) ![]const u8 {
    if (number.eqlZero()) return "0";
    var value = try number.clone();
    const five = try Big.initSet(a, @as(u8, 5));
    var digits: std.ArrayList(u8) = .empty;
    while (!value.eqlZero()) {
        var quotient = try Big.init(a);
        var remainder = try Big.init(a);
        try Big.divTrunc(&quotient, &remainder, &value, &five);
        var digit = try remainder.toInt(i8);
        var correction: i8 = 0;
        if (digit < 0) {
            digit += 5;
            correction -= 1;
        }
        if (digit > 2) {
            digit -= 5;
            correction += 1;
        }
        var next = try Big.init(a);
        try next.addScalar(&quotient, correction);
        value = next;
        try digits.append(a, switch (digit) {
            -2 => '=',
            -1 => '-',
            0 => '0',
            1 => '1',
            2 => '2',
            else => unreachable,
        });
    }
    std.mem.reverse(u8, digits.items);
    return digits.toOwnedSlice(a);
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    if (part != 1) return error.NoComputationalPartTwo;
    var total = try Big.initSet(a, @as(u8, 0));
    for (try c.lines(a, source)) |line| {
        const value = try decode(a, line);
        var next = try Big.init(a);
        try next.add(&total, &value);
        total = next;
    }
    return encode(a, total);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "1=-0-2\n12111\n2=0=\n21\n2=01\n111\n20012\n112\n1=-1=\n1-12\n12\n1=\n122\n", 1, "2=-1=0");
    try c.expect(a, @This(), "=\n-\n", 1, "-2");
    try c.expect(a, @This(), "1\n-\n", 1, "0");
    var n: i64 = -100;
    while (n <= 100) : (n += 1) {
        const big = try Big.initSet(a, n);
        const encoded = try encode(a, big);
        std.debug.assert((try decode(a, encoded)).eql(big));
    }
}
