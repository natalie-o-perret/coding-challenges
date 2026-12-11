const std = @import("std");
const Allocator = std.mem.Allocator;
const Point = struct { x: i64, y: i64 };
fn equal(a: Point, b: Point) bool {
    return a.x == b.x and a.y == b.y;
}
fn direction(a: Point, b: Point) Point {
    const dx = b.x - a.x;
    const dy = b.y - a.y;
    var x = @abs(dx);
    var y = @abs(dy);
    while (y != 0) {
        const r = x % y;
        x = y;
        y = r;
    }
    const g: i64 = @intCast(x);
    return .{ .x = @divExact(dx, g), .y = @divExact(dy, g) };
}
fn visible(a: Allocator, points: []const Point, base: Point) !usize {
    var dirs = std.AutoHashMap(Point, void).init(a);
    defer dirs.deinit();
    for (points) |p| {
        if (!equal(p, base)) try dirs.put(direction(base, p), {});
    }
    return dirs.count();
}
fn half(d: Point) u1 {
    return if (d.x > 0 or d.x == 0 and d.y < 0) 0 else 1;
}
fn distance(base: Point, p: Point) i128 {
    const dx: i128 = p.x - base.x;
    const dy: i128 = p.y - base.y;
    return dx * dx + dy * dy;
}
fn before(base: Point, a: Point, b: Point) bool {
    const da = direction(base, a);
    const db = direction(base, b);
    if (half(da) != half(db)) return half(da) < half(db);
    const cross = @as(i128, da.x) * db.y - @as(i128, da.y) * db.x;
    return if (cross != 0) cross > 0 else distance(base, a) < distance(base, b);
}
pub fn vaporize(a: Allocator, points: []const Point, base: Point, target: usize) !i64 {
    var remaining: std.ArrayList(Point) = .empty;
    defer remaining.deinit(a);
    for (points) |p| {
        if (!equal(p, base)) try remaining.append(a, p);
    }
    std.mem.sort(Point, remaining.items, base, before);
    var count: usize = 0;
    while (remaining.items.len > 0) {
        var previous: ?Point = null;
        var i: usize = 0;
        while (i < remaining.items.len) {
            const p = remaining.items[i];
            const d = direction(base, p);
            if (previous != null and equal(previous.?, d)) {
                i += 1;
                continue;
            }
            previous = d;
            _ = remaining.orderedRemove(i);
            count += 1;
            if (count == target) return 100 * p.x + p.y;
        }
    }
    return error.NotEnoughAsteroids;
}
fn asteroids(a: Allocator, text: []const u8, part: u8) !i64 {
    var points: std.ArrayList(Point) = .empty;
    defer points.deinit(a);
    var rows = std.mem.splitScalar(u8, std.mem.trim(u8, text, " \r\n\t"), '\n');
    var y: i64 = 0;
    var width: ?usize = null;
    while (rows.next()) |raw| {
        const row = std.mem.trim(u8, raw, "\r");
        if (row.len == 0 or (width != null and row.len != width.?)) return error.InvalidMap;
        width = row.len;
        for (row, 0..) |c, x| {
            if (c == '#') try points.append(a, .{ .x = @intCast(x), .y = y }) else if (c != '.') return error.InvalidMap;
        }
        y += 1;
    }
    if (points.items.len == 0) return error.NoAsteroids;
    var best: usize = 0;
    var base = points.items[0];
    for (points.items) |p| {
        const n = try visible(a, points.items, p);
        if (n > best) {
            best = n;
            base = p;
        }
    }
    return if (part == 1) @intCast(best) else vaporize(a, points.items, base, 200);
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try asteroids(a, text, part)});
}
pub fn check(a: Allocator) !void {
    std.debug.assert(try asteroids(a, ".#..#\n.....\n#####\n....#\n...##", 1) == 8);
    std.debug.assert(try vaporize(a, &.{ .{ .x = 1, .y = 1 }, .{ .x = 1, .y = 0 }, .{ .x = 2, .y = 1 }, .{ .x = 1, .y = 2 }, .{ .x = 0, .y = 1 }, .{ .x = 1, .y = 3 } }, .{ .x = 1, .y = 1 }, 5) == 103);
    std.debug.assert(try vaporize(a, &.{ .{ .x = 0, .y = 0 }, .{ .x = 2000000000, .y = -1999999999 }, .{ .x = 1999999999, .y = -1999999998 } }, .{ .x = 0, .y = 0 }, 1) == 198000000001);
}
