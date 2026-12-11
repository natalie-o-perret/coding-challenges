const std = @import("std");
const Point = struct { x: i64, y: i64 };
fn abs(x: i64) i64 {
    return if (x < 0) -x else x;
}
fn solve(a: std.mem.Allocator, source: []const u8, threshold: i64) !i64 {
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
    if (threshold <= 0) return 0;
    const xs = try a.alloc(i64, ps.items.len);
    defer a.free(xs);
    const ys = try a.alloc(i64, ps.items.len);
    defer a.free(ys);
    for (ps.items, 0..) |p, i| {
        xs[i] = p.x;
        ys[i] = p.y;
    }
    std.mem.sort(i64, xs, {}, std.sort.asc(i64));
    std.mem.sort(i64, ys, {}, std.sort.asc(i64));
    var minimum: i64 = 0;
    for (ps.items) |p| minimum += abs(p.x - xs[xs.len / 2]) + abs(p.y - ys[ys.len / 2]);
    if (minimum >= threshold) return 0;
    // Outside this margin, one axis alone reaches the threshold.
    const margin = @divTrunc(threshold - 1, @as(i64, @intCast(ps.items.len)));
    var yc: std.array_list.Managed(i64) = .init(a);
    defer yc.deinit();
    var y = ys[0] - margin;
    while (y <= ys[ys.len - 1] + margin) : (y += 1) {
        var c: i64 = 0;
        for (ys) |p| c += abs(y - p);
        try yc.append(c);
    }
    std.mem.sort(i64, yc.items, {}, std.sort.asc(i64));
    var total: i64 = 0;
    var x = xs[0] - margin;
    while (x <= xs[xs.len - 1] + margin) : (x += 1) {
        var c: i64 = 0;
        for (xs) |p| c += abs(x - p);
        var lo: usize = 0;
        var hi = yc.items.len;
        while (lo < hi) {
            const mid = lo + (hi - lo) / 2;
            if (yc.items[mid] < threshold - c) {
                lo = mid + 1;
            } else {
                hi = mid;
            }
        }
        total += @intCast(lo);
    }
    return total;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 32) == 16);
    std.debug.assert(try solve(a, "0,0", 3) == 13);
    std.debug.assert(try solve(a, "0,0\n100,100", 10) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, 10000)});
}
