const std = @import("std");
const Point = [4]i128;
fn floorDiv(a: i128, b: i128) i128 {
    return @divFloor(a, b);
}
fn parse(alloc: std.mem.Allocator, text: []const u8) ![]Point {
    var points: std.ArrayList(Point) = .empty;
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t");
        if (!std.mem.startsWith(u8, line, "position=<") or !std.mem.endsWith(u8, line, ">")) return error.InvalidPoint;
        const sep = std.mem.indexOf(u8, line, "> velocity=<") orelse return error.InvalidPoint;
        var p: Point = undefined;
        const chunks = [_][]const u8{ line[10..sep], line[sep + 12 .. line.len - 1] };
        for (chunks, 0..) |chunk, axis| {
            var pair = std.mem.splitScalar(u8, chunk, ',');
            p[axis * 2] = try std.fmt.parseInt(i128, std.mem.trim(u8, pair.next() orelse return error.InvalidPoint, " \t"), 10);
            p[axis * 2 + 1] = try std.fmt.parseInt(i128, std.mem.trim(u8, pair.next() orelse return error.InvalidPoint, " \t"), 10);
            if (pair.next() != null) return error.InvalidPoint;
        }
        // shortcut: positions <=10^12 and velocities <=10^6, use big integers for larger skies.
        for (p, 0..) |n, i| {
            const limit: i128 = if (i < 2) 1_000_000_000_000 else 1_000_000;
            if (n < -limit or n > limit) return error.CoordinateBound;
        }
        try points.append(alloc, p);
    }
    if (points.items.len == 0) return error.NoPoints;
    return points.toOwnedSlice(alloc);
}
fn bounds(points: []const Point, t: i128) [4]i128 {
    const first = points[0];
    var b = [4]i128{ first[0] + first[2] * t, first[0] + first[2] * t, first[1] + first[3] * t, first[1] + first[3] * t };
    for (points) |p| {
        const x = p[0] + p[2] * t;
        const y = p[1] + p[3] * t;
        b = .{ @min(b[0], x), @max(b[1], x), @min(b[2], y), @max(b[3], y) };
    }
    return b;
}
fn area(points: []const Point, t: i128) i128 {
    const b = bounds(points, t);
    return (b[1] - b[0] + 1) * (b[3] - b[2] + 1);
}
fn less(_: void, a: i128, b: i128) bool {
    return a < b;
}
fn consider(points: []const Point, t: i128, best: *i128) void {
    const a = area(points, t);
    const previous = area(points, best.*);
    if (a < previous or (a == previous and t < best.*)) best.* = t;
}
fn alignment(alloc: std.mem.Allocator, points: []const Point) !i128 {
    var cuts: std.ArrayList(i128) = .empty;
    defer cuts.deinit(alloc);
    try cuts.append(alloc, 0);
    for (points) |p| {
        for (points) |q| {
            for (0..2) |axis| {
                const dv = p[axis + 2] - q[axis + 2];
                if (dv != 0) {
                    const t = floorDiv(q[axis] - p[axis], dv);
                    if (t >= 0) {
                        try cuts.append(alloc, t);
                        try cuts.append(alloc, t + 1);
                    }
                }
            }
        }
    }
    std.mem.sort(i128, cuts.items, {}, less);
    var best: i128 = 0;
    for (cuts.items) |t| consider(points, t, &best);
    for (cuts.items[1..], cuts.items[0 .. cuts.items.len - 1]) |hi, lo| {
        if (hi - lo <= 2) continue;
        const a0 = area(points, lo);
        const a1 = area(points, lo + 1);
        const a2 = area(points, lo + 2);
        const a = @divExact(a2 - 2 * a1 + a0, 2);
        const b = a1 - a0 - a;
        if (a > 0) {
            const v = floorDiv(-b, 2 * a);
            consider(points, @max(lo, @min(hi, lo + v)), &best);
            consider(points, @max(lo, @min(hi, lo + v + 1)), &best);
        }
    }
    return best;
}
fn render(alloc: std.mem.Allocator, points: []const Point, t: i128) ![]u8 {
    const b = bounds(points, t);
    var out: std.ArrayList(u8) = .empty;
    var occupied: std.AutoHashMap([2]i128, void) = .init(alloc);
    defer occupied.deinit();
    for (points) |p| try occupied.put(.{ p[0] + p[2] * t, p[1] + p[3] * t }, {});
    var y = b[2];
    while (y <= b[3]) : (y += 1) {
        if (y > b[2]) try out.append(alloc, '\n');
        var x = b[0];
        while (x <= b[1]) : (x += 1) try out.append(alloc, if (occupied.contains(.{ x, y })) '#' else '.');
    }
    return out.toOwnedSlice(alloc);
}
pub fn main(init: std.process.Init) !void {
    const alloc = init.gpa;
    const late = [_]Point{ .{ 0, 0, 1, 0 }, .{ 2_000_000_000, 0, -1, 0 } };
    std.debug.assert(try alignment(alloc, &late) == 1_000_000_000);
    const local = [_]Point{ .{ 0, 0, 0, 0 }, .{ 4, 40, -1, -2 } };
    std.debug.assert(try alignment(alloc, &local) == 20);
    const picture = try render(alloc, &local, 20);
    defer alloc.free(picture);
    std.debug.assert(std.mem.eql(u8, picture, "#...............#"));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", alloc, .unlimited);
    defer alloc.free(input);
    const points = try parse(alloc, input);
    defer alloc.free(points);
    const time = try alignment(alloc, points);
    const answer = try render(alloc, points, time);
    defer alloc.free(answer);
    var buffer: [4096]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    try stdout.interface.print("Zig: {s}\n", .{answer});
    try stdout.interface.flush();
}
