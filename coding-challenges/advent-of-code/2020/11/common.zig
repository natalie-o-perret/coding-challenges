const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, part: u8) !usize {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(a);
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len == 0) return error.InvalidGrid;
        for (line) |c| if (c != '.' and c != 'L' and c != '#') return error.InvalidGrid;
        if (rows.items.len > 0 and line.len != rows.items[0].len) return error.RaggedGrid;
        try rows.append(a, line);
    }
    const h = rows.items.len;
    const w = rows.items[0].len;
    const current = try a.alloc(bool, h * w);
    defer a.free(current);
    const next = try a.alloc(bool, h * w);
    defer a.free(next);
    const neighbours = try a.alloc([8]?usize, h * w);
    defer a.free(neighbours);
    for (0..h) |y| for (0..w) |x| {
        const i = y * w + x;
        current[i] = rows.items[y][x] == '#';
        neighbours[i] = @splat(null);
        var d: usize = 0;
        var dy: isize = -1;
        while (dy <= 1) : (dy += 1) {
            var dx: isize = -1;
            while (dx <= 1) : (dx += 1) {
                if (dy == 0 and dx == 0) continue;
                var ny = @as(isize, @intCast(y)) + dy;
                var nx = @as(isize, @intCast(x)) + dx;
                while (ny >= 0 and ny < h and nx >= 0 and nx < w) : ({
                    ny += dy;
                    nx += dx;
                }) {
                    const yy: usize = @intCast(ny);
                    const xx: usize = @intCast(nx);
                    if (rows.items[yy][xx] != '.') {
                        neighbours[i][d] = yy * w + xx;
                        break;
                    }
                    if (part == 1) break;
                }
                d += 1;
            }
        }
    };
    while (true) {
        var changed = false;
        var count: usize = 0;
        for (0..h * w) |i| {
            var n: usize = 0;
            for (neighbours[i]) |maybe| if (maybe) |j| {
                if (current[j]) n += 1;
            };
            next[i] = rows.items[i / w][i % w] != '.' and (if (current[i]) n < (if (part == 1) @as(usize, 4) else 5) else n == 0);
            if (next[i]) count += 1;
            if (next[i] != current[i]) changed = true;
        }
        if (!changed) return count;
        @memcpy(current, next);
    }
}
pub fn check(a: std.mem.Allocator) !void {
    const s = "L.LL.LL.LL\nLLLLLLL.LL\nL.L.L..L..\nLLLL.LL.LL\nL.LL.LL.LL\nL.LLLLL.LL\n..L.L.....\nLLLLLLLLLL\nL.LLLLLL.L\nL.LLLLL.LL";
    std.debug.assert(try solve(a, s, 1) == 37);
    std.debug.assert(try solve(a, s, 2) == 26);
    std.debug.assert(try solve(a, "...", 2) == 0);
}
