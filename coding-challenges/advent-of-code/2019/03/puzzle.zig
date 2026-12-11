const std = @import("std");
const Allocator = std.mem.Allocator;
const Point = struct { x: i64, y: i64 };
fn trace(a: Allocator, line: []const u8) !std.AutoHashMap(Point, i64) {
    var visited = std.AutoHashMap(Point, i64).init(a);
    errdefer visited.deinit();
    var p = Point{ .x = 0, .y = 0 };
    var steps: i64 = 0;
    var tokens = std.mem.splitScalar(u8, line, ',');
    while (tokens.next()) |token| {
        if (token.len < 2) return error.InvalidSegment;
        const count = try std.fmt.parseInt(u64, token[1..], 10);
        const d: Point = switch (token[0]) {
            'U' => .{ .x = 0, .y = 1 },
            'D' => .{ .x = 0, .y = -1 },
            'L' => .{ .x = -1, .y = 0 },
            'R' => .{ .x = 1, .y = 0 },
            else => return error.InvalidDirection,
        };
        for (0..count) |_| {
            p.x += d.x;
            p.y += d.y;
            steps += 1;
            if (p.x != 0 or p.y != 0) {
                const entry = try visited.getOrPut(p);
                if (!entry.found_existing) entry.value_ptr.* = steps;
            }
        }
    }
    return visited;
}
fn distance(a: Allocator, text: []const u8, part: u8) !i64 {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, text, " \r\n\t"), '\n');
    const first = lines.next() orelse return error.MissingWire;
    const second = lines.next() orelse return error.MissingWire;
    if (lines.next() != null) return error.ExtraWire;
    var left = try trace(a, std.mem.trim(u8, first, "\r"));
    defer left.deinit();
    var right = try trace(a, std.mem.trim(u8, second, "\r"));
    defer right.deinit();
    var best: i64 = std.math.maxInt(i64);
    var it = left.iterator();
    while (it.next()) |entry| {
        if (right.get(entry.key_ptr.*)) |n| {
            const p = entry.key_ptr.*;
            const value: i64 = if (part == 1) @as(i64, @intCast(@abs(p.x) + @abs(p.y))) else entry.value_ptr.* + n;
            best = @min(best, value);
        }
    }
    if (best == std.math.maxInt(i64)) return error.NoIntersection;
    return best;
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try distance(a, text, part)});
}
pub fn check(a: Allocator) !void {
    std.debug.assert(try distance(a, "R8,U5,L5,D3\nU7,R6,D4,L4", 1) == 6);
    std.debug.assert(try distance(a, "R8,U5,L5,D3\nU7,R6,D4,L4", 2) == 30);
    var visited = try trace(a, "R2,L2,R2");
    defer visited.deinit();
    std.debug.assert(visited.get(.{ .x = 1, .y = 0 }).? == 1);
}
