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
const Walk = struct { loop: bool, visited: []bool };
fn walk(a: std.mem.Allocator, g: []const []const u8, start: usize, block: ?usize) !Walk {
    const w = g[0].len;
    const h = g.len;
    const seen = try a.alloc(bool, w * h * 4);
    defer a.free(seen);
    @memset(seen, false);
    const visited = try a.alloc(bool, w * h);
    errdefer a.free(visited);
    @memset(visited, false);
    var x: i64 = @intCast(start % w);
    var y: i64 = @intCast(start / w);
    var d: usize = 0;
    const dirs = [_][2]i64{ .{ 0, -1 }, .{ 1, 0 }, .{ 0, 1 }, .{ -1, 0 } };
    while (x >= 0 and x < w and y >= 0 and y < h) {
        const p = @as(usize, @intCast(y)) * w + @as(usize, @intCast(x));
        if (seen[p * 4 + d]) return .{ .loop = true, .visited = visited };
        seen[p * 4 + d] = true;
        visited[p] = true;
        const nx = x + dirs[d][0];
        const ny = y + dirs[d][1];
        const inside = nx >= 0 and nx < w and ny >= 0 and ny < h;
        if (inside and (g[@intCast(ny)][@intCast(nx)] == '#' or block == @as(usize, @intCast(ny)) * w + @as(usize, @intCast(nx)))) {
            d = (d + 1) % 4;
        } else {
            x = nx;
            y = ny;
        }
    }
    return .{ .loop = false, .visited = visited };
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part2: bool) !i128 {
    const g = try grid(a, source);
    defer a.free(g);
    const w = g[0].len;
    var start: ?usize = null;
    for (g, 0..) |row, y| {
        for (row, 0..) |c, x| {
            if (c == '^') {
                if (start != null) return error.MultipleGuards;
                start = y * w + x;
            } else if (c != '.' and c != '#') return error.InvalidCell;
        }
    }
    const guard = start orelse return error.MissingGuard;
    const baseline = try walk(a, g, guard, null);
    defer a.free(baseline.visited);
    var total: i128 = 0;
    if (!part2) {
        for (baseline.visited) |v| {
            if (v) total += 1;
        }
        return total;
    }
    for (g, 0..) |row, y| {
        for (row, 0..) |c, x| {
            if (c != '.') continue;
            const p = y * w + x;
            if (baseline.visited[p]) {
                const trial = try walk(a, g, guard, p);
                defer a.free(trial.visited);
                if (trial.loop) total += 1;
            } else if (baseline.loop) total += 1;
        }
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", false) == 8);
    std.debug.assert(try solve(a, "......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", true) == 2);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
