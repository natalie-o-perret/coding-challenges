const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, _: u8) ![]const u8 {
    var words = std.mem.tokenizeAny(u8, source, &std.ascii.whitespace);
    var keys: [2]u64 = undefined;
    for (&keys) |*key| {
        const s = words.next() orelse return error.MissingKey;
        for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidKey;
        key.* = try std.fmt.parseInt(u64, s, 10);
        if (key.* == 0 or key.* >= 20201227) return error.KeyOutOfRange;
    }
    if (words.next() != null) return error.ExtraKey;
    var value: u64 = 1;
    var encryption: u64 = 1;
    for (0..20201227) |_| {
        if (value == keys[0]) return std.fmt.allocPrint(a, "{d}", .{encryption});
        value = value * 7 % 20201227;
        encryption = encryption * keys[1] % 20201227;
    }
    return error.KeyOutsideSubjectSubgroup;
}
pub fn check(a: std.mem.Allocator) !void {
    std.debug.assert(std.mem.eql(u8, try solve(a, "5764801\n17807724", 1), "14897079"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "1\n7", 1), "1"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "7\n49", 1), "49"));
}
