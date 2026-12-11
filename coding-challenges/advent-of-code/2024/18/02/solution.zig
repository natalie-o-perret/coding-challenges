const std = @import("std");
const Point = struct { x: i32, y: i32 };
fn distance(a: std.mem.Allocator, points: []const Point, n: usize, prefix: usize) !i32 {
    const blocked = try a.alloc(bool, n * n);
    defer a.free(blocked);
    @memset(blocked, false);
    for (points[0..prefix]) |p| {
        blocked[@as(usize, @intCast(p.y)) * n + @as(usize, @intCast(p.x))] = true;
    }
    if (blocked[0] or blocked[n * n - 1]) return -1;
    const d = try a.alloc(i32, n * n);
    defer a.free(d);
    @memset(d, -1);
    d[0] = 0;
    var q: std.ArrayList(usize) = .empty;
    defer q.deinit(a);
    try q.append(a, 0);
    var head: usize = 0;
    while (head < q.items.len) : (head += 1) {
        const p = q.items[head];
        if (p == n * n - 1) return d[p];
        for ([_]Point{ .{ .x = 1, .y = 0 }, .{ .x = -1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = 0, .y = -1 } }) |delta| {
            const x = @as(i32, @intCast(p % n)) + delta.x;
            const y = @as(i32, @intCast(p / n)) + delta.y;
            if (x >= 0 and y >= 0 and x < n and y < n) {
                const v = @as(usize, @intCast(y)) * n + @as(usize, @intCast(x));
                if (!blocked[v] and d[v] < 0) {
                    d[v] = d[p] + 1;
                    try q.append(a, v);
                }
            }
        }
    }
    return -1;
}
fn solve(a: std.mem.Allocator, text: []const u8, part: u8, n: usize, prefix: usize) ![]const u8 {
    var points: std.ArrayList(Point) = .empty;
    defer points.deinit(a);
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |line| {
        var tokens = std.mem.splitScalar(u8, line, ',');
        const x = try std.fmt.parseInt(i32, tokens.next() orelse return error.InvalidInput, 10);
        const y = try std.fmt.parseInt(i32, tokens.next() orelse return error.InvalidInput, 10);
        if (tokens.next() != null or x < 0 or y < 0 or x >= n or y >= n) return error.InvalidInput;
        try points.append(a, .{ .x = x, .y = y });
    }
    if (part == 1) return std.fmt.allocPrint(a, "{d}", .{try distance(a, points.items, n, @min(prefix, points.items.len))});
    if (try distance(a, points.items, n, points.items.len) >= 0) return error.NoBlockingByte;
    var lo: usize = 0;
    var hi = points.items.len;
    while (hi - lo > 1) {
        const mid = (lo + hi) / 2;
        if (try distance(a, points.items, n, mid) < 0) {
            hi = mid;
        } else {
            lo = mid;
        }
    }
    const p = points.items[hi - 1];
    return std.fmt.allocPrint(a, "{d},{d}", .{ p.x, p.y });
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "1,0\n1,1\n1,2", 2, 3, 0);
    defer a.free(sample);
    std.debug.assert(std.mem.eql(u8, sample, "1,2"));
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(text);
    const answer = try solve(a, text, 2, 71, 1024);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
