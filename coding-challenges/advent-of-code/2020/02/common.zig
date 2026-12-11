const std = @import("std");

pub fn solve(_: std.mem.Allocator, source: []const u8, part: usize) !i64 {
    var total: i64 = 0;
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        const dash = std.mem.indexOfScalar(u8, line, '-') orelse return error.InvalidPolicy;
        const space = std.mem.indexOfScalar(u8, line, ' ') orelse return error.InvalidPolicy;
        if (space <= dash + 1 or space + 4 >= line.len or line[space + 2] != ':' or line[space + 3] != ' ') return error.InvalidPolicy;
        for (line[0..dash]) |c| if (!std.ascii.isDigit(c)) return error.InvalidPolicy;
        for (line[dash + 1 .. space]) |c| if (!std.ascii.isDigit(c)) return error.InvalidPolicy;
        const lo = try std.fmt.parseInt(usize, line[0..dash], 10);
        const hi = try std.fmt.parseInt(usize, line[dash + 1 .. space], 10);
        const c = line[space + 1];
        const p = line[space + 4 ..];
        if (!std.ascii.isLower(c) or lo == 0 or lo > hi or (part == 2 and hi > p.len)) return error.InvalidBounds;
        for (p) |ch| if (!std.ascii.isLower(ch)) return error.InvalidPassword;
        const n = std.mem.count(u8, p, &.{c});
        if (if (part == 1) lo <= n and n <= hi else (p[lo - 1] == c) != (p[hi - 1] == c)) total += 1;
    }
    return total;
}
