const std = @import("std");
const c = @import("common.zig");
const Point = [3]i64;
const directions = [_]Point{ .{ 1, 0, 0 }, .{ -1, 0, 0 }, .{ 0, 1, 0 }, .{ 0, -1, 0 }, .{ 0, 0, 1 }, .{ 0, 0, -1 } };
fn add(p: Point, q: Point) Point {
    return .{ p[0] + q[0], p[1] + q[1], p[2] + q[2] };
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var cubes = std.AutoHashMap(Point, void).init(a);
    var lo = [_]i64{std.math.maxInt(i64)} ** 3;
    var hi = [_]i64{std.math.minInt(i64)} ** 3;
    for (try c.lines(a, source)) |line| {
        const ns = try c.ints(a, line);
        if (ns.len != 3) return error.InvalidCube;
        const p = Point{ ns[0], ns[1], ns[2] };
        if (cubes.contains(p)) return error.DuplicateCube;
        try cubes.put(p, {});
        for (0..3) |i| {
            lo[i] = @min(lo[i], p[i] - 1);
            hi[i] = @max(hi[i], p[i] + 1);
        }
    }
    var surface: usize = 0;
    if (part == 1) {
        var it = cubes.keyIterator();
        while (it.next()) |p| for (directions) |d| {
            if (!cubes.contains(add(p.*, d))) surface += 1;
        };
    } else {
        var visited = std.AutoHashMap(Point, void).init(a);
        var queue: std.ArrayList(Point) = .empty;
        try visited.put(lo, {});
        try queue.append(a, lo);
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) for (directions) |d| {
            const p = add(queue.items[head], d);
            var inside = true;
            for (0..3) |i| inside = inside and p[i] >= lo[i] and p[i] <= hi[i];
            if (!inside) continue;
            if (cubes.contains(p)) {
                surface += 1;
            } else if (!visited.contains(p)) {
                try visited.put(p, {});
                try queue.append(a, p);
            }
        };
    }
    return c.answer(a, surface);
}
pub fn tests(a: c.Allocator) !void {
    const sample = "2,2,2\n1,2,2\n3,2,2\n2,1,2\n2,3,2\n2,2,1\n2,2,3\n2,2,4\n2,2,6\n1,2,5\n3,2,5\n2,1,5\n2,3,5\n";
    try c.expect(a, @This(), sample, 1, "64");
    try c.expect(a, @This(), sample, 2, "58");
}
