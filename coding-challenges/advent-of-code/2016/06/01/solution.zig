const std = @import("std");
fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}

fn solve(a: std.mem.Allocator, s: []const u8, part: u8) ![]const u8 {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(a);
    var lines = std.mem.splitScalar(u8, trim(s), '\n');
    while (lines.next()) |line| {
        try rows.append(a, trim(line));
    }
    if (rows.items.len == 0 or rows.items[0].len == 0) return error.InvalidMessage;
    const w = rows.items[0].len;
    for (rows.items) |row| {
        if (row.len != w) return error.InvalidMessage;
        for (row) |c| {
            if (c < 'a' or c > 'z') return error.InvalidMessage;
        }
    }
    const out = try a.alloc(u8, w);
    for (0..w) |j| {
        var counts = [_]usize{0} ** 26;
        for (rows.items) |r| {
            counts[r[j] - 'a'] += 1;
        }
        var best: ?usize = null;
        for (counts, 0..) |n, c| {
            if (n > 0 and (best == null or (if (part == 1) n > counts[best.?] else n < counts[best.?]))) best = c;
        }
        out[j] = @as(u8, @intCast(best.?)) + 'a';
    }
    return out;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "eedadn\ndrvtee\neandsr\nraavrd\natevrs\ntsrnev\nsdttsa\nrasrtv\nnssdts\nntnada\nsvetve\ntesnvt\nvntsnd\nvrdear\ndvrsen\nenarar", 1);
    defer a.free(sample);
    const expected = [_][]const u8{ "easter", "advent" };
    std.debug.assert(std.mem.eql(u8, sample, expected[1 - 1]));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input, 1);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
