const std = @import("std");
const Point = [4]i32;
pub fn solve(a: std.mem.Allocator, source: []const u8, dimensions: u8, cycles: usize) !usize {
    if (dimensions != 3 and dimensions != 4) return error.InvalidDimensions;
    var active = std.AutoHashMap(Point, void).init(a);
    defer active.deinit();
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    var y: i32 = 0;
    var width: ?usize = null;
    while (lines.next()) |raw| : (y += 1) {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len == 0 or (width != null and width.? != line.len)) return error.InvalidGrid;
        width = line.len;
        for (line, 0..) |c, x| {
            if (c != '.' and c != '#') return error.InvalidGrid;
            if (c == '#') try active.put(.{ @intCast(x), y, 0, 0 }, {});
        }
    }
    var offsets: std.ArrayList(Point) = .empty;
    defer offsets.deinit(a);
    var x: i32 = -1;
    while (x <= 1) : (x += 1) {
        var b: i32 = -1;
        while (b <= 1) : (b += 1) {
            var c: i32 = -1;
            while (c <= 1) : (c += 1) {
                var d: i32 = if (dimensions == 3) 0 else -1;
                while (d <= (if (dimensions == 3) @as(i32, 0) else 1)) : (d += 1) {
                    if (x != 0 or b != 0 or c != 0 or d != 0) try offsets.append(a, .{ x, b, c, d });
                }
            }
        }
    }
    for (0..cycles) |_| {
        var counts = std.AutoHashMap(Point, u8).init(a);
        defer counts.deinit();
        var points = active.keyIterator();
        while (points.next()) |p| {
            for (offsets.items) |delta| {
                var q: Point = undefined;
                for (0..4) |i| q[i] = try std.math.add(i32, p[i], delta[i]);
                const entry = try counts.getOrPut(q);
                if (!entry.found_existing) entry.value_ptr.* = 0;
                entry.value_ptr.* += 1;
            }
        }
        var next = std.AutoHashMap(Point, void).init(a);
        errdefer next.deinit();
        var it = counts.iterator();
        while (it.next()) |e| {
            if (e.value_ptr.* == 3 or (e.value_ptr.* == 2 and active.contains(e.key_ptr.*))) try next.put(e.key_ptr.*, {});
        }
        active.deinit();
        active = next;
    }
    return active.count();
}
pub fn check(a: std.mem.Allocator) !void {
    std.debug.assert(try solve(a, ".#.\n..#\n###", 3, 6) == 112);
    std.debug.assert(try solve(a, ".#.\n..#\n###", 4, 6) == 848);
    std.debug.assert(try solve(a, "#", 4, 6) == 0);
}
