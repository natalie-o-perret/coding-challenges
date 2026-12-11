const std = @import("std");

fn isNice(s: []const u8) bool {
    var vowels: usize = 0;
    var has_double = false;
    for (s, 0..) |c, i| {
        if (std.mem.indexOfScalar(u8, "aeiou", c) != null) vowels += 1;
        if (i == 0) continue;
        if (s[i - 1] == c) has_double = true;
        const pair = s[i - 1 .. i + 1];
        if (std.mem.eql(u8, pair, "ab") or std.mem.eql(u8, pair, "cd") or
            std.mem.eql(u8, pair, "pq") or std.mem.eql(u8, pair, "xy")) return false;
    }
    return vowels >= 3 and has_double;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;

    std.debug.assert(isNice("ugknbfddgicrmopn"));
    std.debug.assert(isNice("aaa"));
    std.debug.assert(!isNice("jchzalrnumimnmhp"));
    std.debug.assert(!isNice("haegwjzuvuyypxyu"));
    std.debug.assert(!isNice("dvszwmarrgswjxmb"));
    std.debug.assert(!isNice(""));
    std.debug.assert(!isNice("a"));
    std.debug.assert(!isNice("aa"));
    std.debug.assert(!isNice("aei"));
    std.debug.assert(isNice("aeixx"));
    std.debug.assert(!isNice("aaab"));
    std.debug.assert(!isNice("aaacd"));
    std.debug.assert(!isNice("aaapq"));
    std.debug.assert(!isNice("aaaxy"));

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .limited(1024 * 1024));
    defer allocator.free(input);

    var count: usize = 0;
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        if (isNice(std.mem.trimEnd(u8, line, "\r"))) count += 1;
    }

    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{count});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
