const std = @import("std");

fn trees(rows: []const []const u8, dx: usize, dy: usize) i64 {
    var total: i64 = 0;
    var y = dy;
    var x: usize = dx % rows[0].len;
    while (y < rows.len) : (y += dy) {
        if (rows[y][x] == '#') total += 1;
        x = (x + dx) % rows[0].len;
    }
    return total;
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part: usize) !i64 {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(a);
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const r = std.mem.trimEnd(u8, raw, "\r");
        if (r.len == 0 or (rows.items.len > 0 and r.len != rows.items[0].len)) return error.InvalidMap;
        for (r) |c| if (c != '.' and c != '#') return error.InvalidMap;
        try rows.append(a, r);
    }
    if (part == 1) return trees(rows.items, 3, 1);
    var product: i64 = 1;
    for ([_][2]usize{ .{ 1, 1 }, .{ 3, 1 }, .{ 5, 1 }, .{ 7, 1 }, .{ 1, 2 } }) |s| product = try std.math.mul(i64, product, trees(rows.items, s[0], s[1]));
    return product;
}
