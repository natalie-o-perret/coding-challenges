const std = @import("std");

fn isNice(s: []const u8) bool {
    // Check for a pair that appears at least twice without overlapping
    var has_pair = false;
    var i: usize = 0;
    while (i + 1 < s.len) : (i += 1) {
        const pair = s[i .. i + 2];
        // Look for the same pair starting at least 2 positions later
        if (std.mem.indexOf(u8, s[i + 2 ..], pair) != null) {
            has_pair = true;
            break;
        }
    }
    if (!has_pair) {
        return false;
    }

    // Check for a letter that repeats with exactly one letter between
    var j: usize = 0;
    while (j + 2 < s.len) : (j += 1) {
        if (s[j] == s[j + 2]) {
            return true;
        }
    }

    return false;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;

    // Test cases with assertions
    std.debug.assert(isNice("qjhvhtzxzqqjkmpb") == true);
    std.debug.assert(isNice("xxyxx") == true);
    std.debug.assert(isNice("uurcxstgmygtbstg") == false);
    std.debug.assert(isNice("ieodomkazucvgmuy") == false);
    std.debug.assert(!isNice(""));
    std.debug.assert(!isNice("a"));
    std.debug.assert(!isNice("aa"));
    std.debug.assert(!isNice("aaa"));
    std.debug.assert(isNice("aaaa"));

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .limited(1024 * 1024));
    defer allocator.free(input);

    var count: u32 = 0;
    var lines = std.mem.splitSequence(u8, std.mem.trim(u8, input, &std.ascii.whitespace), "\n");
    while (lines.next()) |line| {
        if (isNice(std.mem.trimEnd(u8, line, "\r"))) {
            count += 1;
        }
    }

    std.debug.print("Zig: {d}\n", .{count});
}
