const std = @import("std");
const c = @import("common.zig");
fn mask(s: []const u8) !u64 {
    var m: u64 = 0;
    for (s) |ch| {
        const p: u6 = if (ch >= 'a' and ch <= 'z') @intCast(ch - 'a') else if (ch >= 'A' and ch <= 'Z') @intCast(ch - 'A' + 26) else return error.InvalidItem;
        m |= @as(u64, 1) << p;
    }
    return m;
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    const ls = try c.lines(a, source);
    var total: u64 = 0;
    const step: usize = if (part == 1) 1 else 3;
    if (ls.len % step != 0) return error.IncompleteGroup;
    var i: usize = 0;
    while (i < ls.len) : (i += step) {
        var m: u64 = undefined;
        if (part == 1) {
            if (ls[i].len % 2 != 0) return error.OddRucksack;
            m = try mask(ls[i][0 .. ls[i].len / 2]) & try mask(ls[i][ls[i].len / 2 ..]);
        } else m = try mask(ls[i]) & try mask(ls[i + 1]) & try mask(ls[i + 2]);
        if (@popCount(m) != 1) return error.AmbiguousItem;
        total += @ctz(m) + 1;
    }
    return c.answer(a, total);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "abca\nxyzy\n", 1, "26");
    try c.expect(a, @This(), "ab\nac\nad\n", 2, "1");
}
