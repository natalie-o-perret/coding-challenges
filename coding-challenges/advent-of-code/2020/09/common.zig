const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, part: u8, preamble: usize) !u128 {
    var values: std.ArrayList(u128) = .empty;
    defer values.deinit(a);
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len == 0) return error.InvalidNumber;
        for (line) |c| if (!std.ascii.isDigit(c)) return error.InvalidNumber;
        const n = try std.fmt.parseInt(u128, line, 10);
        if (n == 0) return error.InvalidNumber;
        try values.append(a, n);
    }
    const v = values.items;
    if (preamble < 2 or v.len <= preamble) return error.NotEnoughNumbers;
    var target: ?u128 = null;
    for (preamble..v.len) |i| {
        var valid = false;
        for (i - preamble..i) |j| for (j + 1..i) |k| {
            const sum = @addWithOverflow(v[j], v[k]);
            if (sum[1] == 0 and sum[0] == v[i]) valid = true;
        };
        if (!valid) {
            target = v[i];
            break;
        }
    }
    const invalid = target orelse return error.NoInvalidNumber;
    if (part == 1) return invalid;
    for (0..v.len) |start| {
        var total: u128 = 0;
        var lo = v[start];
        var hi = lo;
        for (start..v.len) |end| {
            total = try std.math.add(u128, total, v[end]);
            lo = @min(lo, v[end]);
            hi = @max(hi, v[end]);
            if (total == invalid and end > start) return std.math.add(u128, lo, hi);
            if (total >= invalid) break;
        }
    }
    return error.NoContiguousRange;
}
pub fn check(a: std.mem.Allocator) !void {
    const s = "35\n20\n15\n25\n47\n40\n62\n55\n65\n95\n102\n117\n150\n182\n127\n219\n299\n277\n309\n576";
    std.debug.assert(try solve(a, s, 1, 5) == 127);
    std.debug.assert(try solve(a, s, 2, 5) == 62);
    std.debug.assert(try solve(a, "1\n2\n3\n4\n5\n10", 1, 5) == 10);
}
