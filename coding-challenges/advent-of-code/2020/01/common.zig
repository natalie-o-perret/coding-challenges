const std = @import("std");

pub fn solve(a: std.mem.Allocator, source: []const u8, part: usize) !i64 {
    var ns: std.ArrayList(i64) = .empty;
    defer ns.deinit(a);
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const s = std.mem.trimEnd(u8, raw, "\r");
        if (s.len == 0) return error.InvalidExpense;
        for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidExpense;
        try ns.append(a, try std.fmt.parseInt(i64, s, 10));
    }
    for (ns.items, 0..) |x, i| {
        if (x > 2020) continue;
        for (ns.items[i + 1 ..], i + 1..) |y, j| {
            if (y > 2020) continue;
            if (part == 1 and x + y == 2020) return x * y;
            if (part == 2) for (ns.items[j + 1 ..]) |z| {
                if (z <= 2020 and x + y + z == 2020) return x * y * z;
            };
        }
    }
    return error.NoCombination;
}
