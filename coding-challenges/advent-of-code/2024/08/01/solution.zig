const std = @import("std");

fn grid(a: std.mem.Allocator, s: []const u8) ![]const []const u8 {
    var out: std.ArrayList([]const u8) = .empty;
    errdefer out.deinit(a);
    var it = std.mem.splitScalar(u8, std.mem.trimEnd(u8, s, "\r\n"), '\n');
    while (it.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len == 0) return error.EmptyRow;
        if (out.items.len > 0 and line.len != out.items[0].len) return error.RaggedGrid;
        try out.append(a, line);
    }
    if (out.items.len == 0) return error.EmptyGrid;
    return out.toOwnedSlice(a);
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part2: bool) !i128 {
    const g = try grid(a, source);
    defer a.free(g);
    const w = g[0].len;
    const h = g.len;
    const found = try a.alloc(bool, w * h);
    defer a.free(found);
    @memset(found, false);
    for (g, 0..) |ar, ay| {
        for (ar, 0..) |c, ax| {
            if (c == '.') continue;
            for (g, 0..) |br, by| {
                for (br, 0..) |other, bx| {
                    if (c != other or (ax == bx and ay == by)) continue;
                    var dx = @as(i64, @intCast(bx)) - @as(i64, @intCast(ax));
                    var dy = @as(i64, @intCast(by)) - @as(i64, @intCast(ay));
                    if (part2) {
                        var u = @abs(dx);
                        var v = @abs(dy);
                        while (v != 0) {
                            const r = u % v;
                            u = v;
                            v = r;
                        }
                        const divisor: i64 = @intCast(u);
                        dx = @divExact(dx, divisor);
                        dy = @divExact(dy, divisor);
                    }
                    var x = @as(i64, @intCast(ax));
                    var y = @as(i64, @intCast(ay));
                    if (!part2) {
                        x -= dx;
                        y -= dy;
                    }
                    while (x >= 0 and x < w and y >= 0 and y < h) {
                        found[@as(usize, @intCast(y)) * w + @as(usize, @intCast(x))] = true;
                        if (!part2) break;
                        x -= dx;
                        y -= dy;
                    }
                }
            }
        }
    }
    var total: i128 = 0;
    for (found) |v| {
        if (v) total += 1;
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "A....\n.....\n..A..\n.....\n....A\n", false) == 2);
    std.debug.assert(try solve(a, "A....\n.....\n..A..\n.....\n....A\n", true) == 5);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
