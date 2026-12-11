const std = @import("std");

pub fn hex(text: []const u8) [32]u8 {
    var digest: [16]u8 = undefined;
    std.crypto.hash.Md5.hash(text, &digest, .{});
    return std.fmt.bytesToHex(digest, .lower);
}
