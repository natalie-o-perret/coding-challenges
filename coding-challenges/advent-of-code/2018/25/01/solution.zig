const std = @import("std");
fn root(parent: []usize, start: usize) usize {
    var i = start;
    while (parent[i] != i) {
        parent[i] = parent[parent[i]];
        i = parent[i];
    }
    return i;
}
fn solve(a: std.mem.Allocator, source: []const u8) !usize {
    var points: std.ArrayList([4]i128) = .empty;
    defer points.deinit(a);
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        var fields = std.mem.splitScalar(u8, line, ',');
        var p: [4]i128 = undefined;
        for (&p) |*v| v.* = try std.fmt.parseInt(i128, std.mem.trim(u8, fields.next() orelse return error.MissingCoordinate, " \t"), 10);
        if (fields.next() != null) return error.ExtraCoordinate;
        try points.append(a, p);
    }
    const parent = try a.alloc(usize, points.items.len);
    defer a.free(parent);
    for (parent, 0..) |*p, i| p.* = i;
    for (points.items, 0..) |p, i| {
        for (points.items[0..i], 0..) |q, j| {
            var distance: u128 = 0;
            for (p, q) |x, y| distance += @abs(x - y);
            if (distance <= 3) parent[root(parent, i)] = root(parent, j);
        }
    }
    var count: usize = 0;
    for (parent, 0..) |_, i| {
        if (root(parent, i) == i) count += 1;
    }
    return count;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "0,0,0,0\n0,0,0,0\n3,0,0,0\n6,0,0,0\n10,0,0,0") == 2);
    std.debug.assert(try solve(a, "") == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
