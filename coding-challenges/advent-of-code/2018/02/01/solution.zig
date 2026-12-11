const std = @import("std");

fn solve(source: []const u8) !u128 {
    var tokens = std.mem.tokenizeAny(u8, source, " \t\r\n");
    var twos: u128 = 0;
    var threes: u128 = 0;
    while (tokens.next()) |identifier| {
        var counts = [_]usize{0} ** 26;
        for (identifier) |c| {
            if (c < 'a' or c > 'z') return error.InvalidId;
            counts[c - 'a'] += 1;
        }
        var two = false;
        var three = false;
        for (counts) |count| {
            two = two or count == 2;
            three = three or count == 3;
        }
        twos += @intFromBool(two);
        threes += @intFromBool(three);
    }
    return std.math.mul(u128, twos, threes);
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve("abcdef bababc abbcde abcccd aabcdd abcdee ababab") == 12);
    std.debug.assert(try solve("aaaa") == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(input)});
}
