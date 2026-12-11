const std = @import("std");
const Allocator = std.mem.Allocator;
fn valid(number: u32, part: u8) bool {
    if (number < 100000 or number > 999999) return false;
    var d: [6]u8 = undefined;
    var n = number;
    for (0..6) |i| {
        d[5 - i] = @intCast(n % 10);
        n /= 10;
    }
    var i: usize = 0;
    var pair = false;
    while (i < 6) {
        if (i > 0 and d[i] < d[i - 1]) return false;
        var j = i + 1;
        while (j < 6 and d[j] == d[i]) : (j += 1) {}
        if (if (part == 1) j - i >= 2 else j - i == 2) pair = true;
        i = j;
    }
    return pair;
}
fn count(text: []const u8, part: u8) !u64 {
    var bounds = std.mem.splitScalar(u8, std.mem.trim(u8, text, " \r\n\t"), '-');
    const lo = try std.fmt.parseInt(u32, bounds.next() orelse return error.InvalidRange, 10);
    const hi = try std.fmt.parseInt(u32, bounds.next() orelse return error.InvalidRange, 10);
    if (bounds.next() != null or lo < 100000 or lo > hi or hi > 999999) return error.InvalidRange;
    var total: u64 = 0;
    for (lo..hi + 1) |n| {
        if (valid(@intCast(n), part)) total += 1;
    }
    return total;
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try count(text, part)});
}
pub fn check(_: Allocator) !void {
    std.debug.assert(valid(111111, 1) and !valid(223450, 1) and !valid(123789, 1) and !valid(111111, 2) and valid(112233, 2) and valid(111122, 2) and !valid(123444, 2));
}
