const std = @import("std");
const Point = struct { x: i64, y: i64 };

fn coordinate(s: []const u8) !i64 {
    if (s.len == 0) return error.InvalidCoordinate;
    for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidCoordinate;
    const v = try std.fmt.parseInt(i64, s, 10);
    if (v > 1_000_000_000) return error.CoordinateBound;
    return v;
}

fn solve(backing: std.mem.Allocator, source: []const u8) !i64 {
    var arena = std.heap.ArenaAllocator.init(backing);
    defer arena.deinit();
    const a = arena.allocator();
    var points: std.ArrayList(Point) = .empty;
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, " \t\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        var pair = std.mem.splitScalar(u8, line, ',');
        const x = try coordinate(pair.next() orelse return error.InvalidPoint);
        const y = try coordinate(pair.next() orelse return error.InvalidPoint);
        if (pair.next() != null) return error.InvalidPoint;
        for (points.items) |p| if (p.x == x and p.y == y) return error.DuplicatePoint;
        try points.append(a, .{ .x = x, .y = y });
        if (points.items.len > 2000) return error.PointCountBound;
    }
    if (points.items.len < 2) return error.PointCountBound;
    var best: i64 = 0;
    for (points.items, 0..) |p, i| {
        for (points.items[0..i]) |q| {
            const area = (@as(i64, @intCast(@abs(p.x - q.x))) + 1) * (@as(i64, @intCast(@abs(p.y - q.y))) + 1);
            best = @max(best, area);
        }
    }
    return best;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3") == 50);
    std.debug.assert(try solve(a, "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4") == 25);
    std.debug.assert(try solve(a, "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10") == 121);
    std.debug.assert(try solve(a, "0,0\n1000000000,1000000000") == 1000000002000000001);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .limited(1024 * 1024));
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
