const std = @import("std");
const Point = struct { x: i64, y: i64 };
fn abs(x: i64) i64 {
    return if (x < 0) -x else x;
}
fn solve(a: std.mem.Allocator, source: []const u8) !i64 {
    var ps: std.array_list.Managed(Point) = .init(a);
    defer ps.deinit();
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len == 0) continue;
        var fields = std.mem.splitScalar(u8, line, ',');
        const x = try std.fmt.parseInt(i64, std.mem.trim(u8, fields.next().?, &std.ascii.whitespace), 10);
        const y = try std.fmt.parseInt(i64, std.mem.trim(u8, fields.next() orelse return error.InvalidPoint, &std.ascii.whitespace), 10);
        if (fields.next() != null or x < -1000000000 or x > 1000000000 or y < -1000000000 or y > 1000000000) return error.InvalidPoint;
        for (ps.items) |p| if (p.x == x and p.y == y) {
            return error.DuplicatePoint;
        };
        try ps.append(.{ .x = x, .y = y });
    }
    if (ps.items.len == 0) return error.MissingPoints;
    var xmin = ps.items[0].x;
    var xmax = xmin;
    var ymin = ps.items[0].y;
    var ymax = ymin;
    for (ps.items) |p| {
        xmin = @min(xmin, p.x);
        xmax = @max(xmax, p.x);
        ymin = @min(ymin, p.y);
        ymax = @max(ymax, p.y);
    }
    const areas = try a.alloc(i64, ps.items.len);
    defer a.free(areas);
    @memset(areas, 0);
    const infinite = try a.alloc(bool, ps.items.len);
    defer a.free(infinite);
    @memset(infinite, false);
    var y = ymin;
    while (y <= ymax) : (y += 1) {
        var x = xmin;
        while (x <= xmax) : (x += 1) {
            var best: i64 = std.math.maxInt(i64);
            var owner: ?usize = null;
            for (ps.items, 0..) |p, i| {
                const d = abs(x - p.x) + abs(y - p.y);
                if (d < best) {
                    best = d;
                    owner = i;
                } else if (d == best) {
                    owner = null;
                }
            }
            if (owner) |i| {
                areas[i] += 1;
                if (x == xmin or x == xmax or y == ymin or y == ymax) infinite[i] = true;
            }
        }
    }
    var best: i64 = 0;
    for (areas, infinite) |area, inf| {
        if (!inf) best = @max(best, area);
    }
    return best;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9") == 17);
    std.debug.assert(try solve(a, "0,0") == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
