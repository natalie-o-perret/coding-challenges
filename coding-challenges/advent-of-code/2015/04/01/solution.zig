const std = @import("std");

fn findAdventCoin(secret_key: []const u8) !u32 {
    var prefix = std.crypto.hash.Md5.init(.{});
    prefix.update(secret_key);
    var number: u32 = 1;
    while (true) : (number += 1) {
        var digits: [10]u8 = undefined;
        var md5 = prefix;
        md5.update(try std.fmt.bufPrint(&digits, "{d}", .{number}));
        var hash: [16]u8 = undefined;
        md5.final(&hash);

        // Check if first 2.5 bytes are zero (5 hex digits = 00000)
        // hash[0] == 0x00 -> "00"
        // hash[1] == 0x00 -> "00"
        // hash[2] & 0xF0 == 0 -> "0?"
        if (hash[0] == 0 and hash[1] == 0 and (hash[2] & 0xF0) == 0) {
            return number;
        }
    }
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;

    std.debug.assert(try findAdventCoin("abcdef60904") == 3);

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .limited(1024 * 1024));
    defer allocator.free(input);
    const secret_key = std.mem.trim(u8, input, &std.ascii.whitespace);

    const result = try findAdventCoin(secret_key);
    std.debug.print("Zig: {d}\n", .{result});
}
