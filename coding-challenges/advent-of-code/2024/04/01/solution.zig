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
fn at(g: []const []const u8, x: i64, y: i64) u8 {
    if (x < 0 or y < 0 or x >= g[0].len or y >= g.len) return '.';
    return g[@intCast(y)][@intCast(x)];
}
fn pair(x: u8, y: u8) bool {
    return x == 'M' and y == 'S' or x == 'S' and y == 'M';
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part2: bool) !i128 {
    const g = try grid(a, source);
    defer a.free(g);
    var total: i128 = 0;
    for (g, 0..) |row, yi| {
        for (row, 0..) |_, xi| {
            const x: i64 = @intCast(xi);
            const y: i64 = @intCast(yi);
            if (part2) {
                if (at(g, x, y) == 'A' and pair(at(g, x - 1, y - 1), at(g, x + 1, y + 1)) and pair(at(g, x + 1, y - 1), at(g, x - 1, y + 1))) total += 1;
            } else {
                for ([_]i64{ -1, 0, 1 }) |dy| {
                    for ([_]i64{ -1, 0, 1 }) |dx| {
                        if (dx == 0 and dy == 0) continue;
                        var ok = true;
                        for ("XMAS", 0..) |c, i| {
                            const k: i64 = @intCast(i);
                            if (at(g, x + k * dx, y + k * dy) != c) {
                                ok = false;
                                break;
                            }
                        }
                        if (ok) total += 1;
                    }
                }
            }
        }
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n", false) == 3);
    std.debug.assert(try solve(a, "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n", true) == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
