const std = @import("std");

pub fn solve(_: std.mem.Allocator, source: []const u8, part: usize) !i64 {
    const initial: u32 = if (part == 1) 0 else (1 << 26) - 1;
    var group = initial;
    var people: usize = 0;
    var total: i64 = 0;
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len == 0) {
            if (people > 0) total += @popCount(group);
            people = 0;
            group = initial;
        } else {
            var mask: u32 = 0;
            for (line) |c| {
                if (!std.ascii.isLower(c)) return error.InvalidAnswer;
                mask |= @as(u32, 1) << @intCast(c - 'a');
            }
            group = if (part == 1) group | mask else group & mask;
            people += 1;
        }
    }
    if (people > 0) total += @popCount(group);
    return total;
}
