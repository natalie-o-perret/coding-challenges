const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, part: u8) !u128 {
    var values: std.ArrayList(u128) = .empty;
    defer values.deinit(a);
    try values.append(a, 0);
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len == 0) return error.InvalidAdapter;
        for (line) |c| if (!std.ascii.isDigit(c)) return error.InvalidAdapter;
        const n = try std.fmt.parseInt(u128, line, 10);
        if (n == 0) return error.InvalidAdapter;
        try values.append(a, n);
    }
    std.mem.sort(u128, values.items, {}, std.sort.asc(u128));
    try values.append(a, try std.math.add(u128, values.items[values.items.len - 1], 3));
    const v = values.items;
    var ones: u128 = 0;
    var threes: u128 = 0;
    for (1..v.len) |i| {
        const d = v[i] - v[i - 1];
        if (d == 0 or d > 3) return error.DuplicateOrDisconnected;
        if (d == 1) ones += 1;
        if (d == 3) threes += 1;
    }
    if (part == 1) return std.math.mul(u128, ones, threes);
    const ways = try a.alloc(u128, v.len);
    defer a.free(ways);
    @memset(ways, 0);
    ways[0] = 1;
    for (1..v.len) |i| {
        var j = i;
        while (j > 0) {
            j -= 1;
            if (v[i] - v[j] > 3) break;
            ways[i] = try std.math.add(u128, ways[i], ways[j]);
        }
    }
    return ways[v.len - 1];
}
pub fn check(a: std.mem.Allocator) !void {
    const s = "16\n10\n15\n5\n1\n11\n7\n19\n6\n12\n4";
    std.debug.assert(try solve(a, s, 1) == 35);
    std.debug.assert(try solve(a, s, 2) == 8);
    std.debug.assert(try solve(a, "3", 2) == 1);
}
