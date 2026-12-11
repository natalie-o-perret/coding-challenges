const std = @import("std");

pub fn solve(_: std.mem.Allocator, source: []const u8, part: usize) !i64 {
    var seats = [_]bool{false} ** 1024;
    var lo: usize = 1024;
    var hi: usize = 0;
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len != 10) return error.InvalidPass;
        var id: usize = 0;
        for (line, 0..) |c, i| {
            if (if (i < 7) c != 'F' and c != 'B' else c != 'L' and c != 'R') return error.InvalidPass;
            id = id * 2 + @intFromBool(c == 'B' or c == 'R');
        }
        if (seats[id]) return error.DuplicateSeat;
        seats[id] = true;
        lo = @min(lo, id);
        hi = @max(hi, id);
    }
    if (part == 1) return @intCast(hi);
    var found: ?usize = null;
    if (lo < hi) for (lo + 1..hi) |s| {
        if (!seats[s] and seats[s - 1] and seats[s + 1]) {
            if (found != null) return error.AmbiguousSeat;
            found = s;
        }
    };
    return @intCast(found orelse return error.NoMissingSeat);
}
