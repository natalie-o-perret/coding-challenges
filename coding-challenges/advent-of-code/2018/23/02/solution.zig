const std = @import("std");
const Cube = struct { count: usize, distance: i128, size: i128, corner: [3]i128 };
fn order(_: void, a: Cube, b: Cube) std.math.Order {
    if (a.count != b.count) return std.math.order(b.count, a.count);
    if (a.distance != b.distance) return std.math.order(a.distance, b.distance);
    return std.math.order(a.size, b.size);
}
fn distance(p: [3]i128, c: [3]i128, size: i128) i128 {
    var d: i128 = 0;
    for (0..3) |k| d += @max(0, @max(c[k] - p[k], p[k] - (c[k] + size - 1)));
    return d;
}
fn cube(bots: []const [4]i128, c: [3]i128, size: i128) Cube {
    var count: usize = 0;
    for (bots) |b| {
        if (distance(.{ b[0], b[1], b[2] }, c, size) <= b[3]) count += 1;
    }
    return .{ .count = count, .distance = distance(.{ 0, 0, 0 }, c, size), .size = size, .corner = c };
}
fn solve(a: std.mem.Allocator, source: []const u8) !i128 {
    var bots: std.ArrayList([4]i128) = .empty;
    defer bots.deinit(a);
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        if (!std.mem.startsWith(u8, line, "pos=<")) return error.InvalidBot;
        const split = std.mem.indexOf(u8, line, ">, r=") orelse return error.InvalidBot;
        var fields = std.mem.splitScalar(u8, line[5..split], ',');
        var b: [4]i128 = undefined;
        for (0..3) |k| b[k] = try std.fmt.parseInt(i128, fields.next() orelse return error.InvalidBot, 10);
        if (fields.next() != null) return error.InvalidBot;
        b[3] = try std.fmt.parseInt(i128, line[split + 5 ..], 10);
        if (b[3] < 0) return error.InvalidRadius;
        try bots.append(a, b);
    }
    if (bots.items.len == 0) return error.NoBots;
    var low: [3]i128 = undefined;
    var span: i128 = 0;
    for (0..3) |k| {
        low[k] = bots.items[0][k] - bots.items[0][3];
        var high = bots.items[0][k] + bots.items[0][3];
        for (bots.items) |b| {
            low[k] = @min(low[k], b[k] - b[3]);
            high = @max(high, b[k] + b[3]);
        }
        span = @max(span, high - low[k]);
    }
    var size: i128 = 1;
    while (size <= span) size *= 2;
    var queue = std.PriorityQueue(Cube, void, order).initContext({});
    defer queue.deinit(a);
    try queue.push(a, cube(bots.items, low, size));
    while (queue.pop()) |c| {
        if (c.size == 1) return c.distance;
        const half = @divTrunc(c.size, 2);
        for ([_]i128{ 0, half }) |x| {
            for ([_]i128{ 0, half }) |y| {
                for ([_]i128{ 0, half }) |z| {
                    try queue.push(a, cube(bots.items, .{ c.corner[0] + x, c.corner[1] + y, c.corner[2] + z }, half));
                }
            }
        }
    }
    unreachable;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0") == 10);
    std.debug.assert(try solve(a, "pos=<5,0,0>, r=0\npos=<2,0,0>, r=0") == 2);
    std.debug.assert(try solve(a, "pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0") == 14);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
