const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var occupied = std.AutoHashMap(c.Point, void).init(a);
    var bottom: i64 = 0;
    for (try c.lines(a, source)) |line| {
        const ns = try c.ints(a, line);
        if (ns.len < 2 or ns.len % 2 != 0) return error.InvalidRock;
        var p = c.Point{ .x = ns[0], .y = ns[1] };
        if (p.y < 0) return error.InvalidRock;
        try occupied.put(p, {});
        bottom = @max(bottom, p.y);
        var i: usize = 2;
        while (i < ns.len) : (i += 2) {
            const target = c.Point{ .x = ns[i], .y = ns[i + 1] };
            if (target.y < 0 or (p.x != target.x and p.y != target.y)) return error.InvalidRock;
            const dx = std.math.sign(target.x - p.x);
            const dy = std.math.sign(target.y - p.y);
            while (!std.meta.eql(p, target)) {
                p.x += dx;
                p.y += dy;
                bottom = @max(bottom, p.y);
                try occupied.put(p, {});
            }
        }
    }
    var settled: usize = 0;
    const origin = c.Point{ .x = 500, .y = 0 };
    while (!occupied.contains(origin)) {
        var p = origin;
        while (true) {
            if (part == 1 and p.y > bottom) return c.answer(a, settled);
            var moved = false;
            for ([_]i64{ 0, -1, 1 }) |dx| {
                const next = c.Point{ .x = p.x + dx, .y = p.y + 1 };
                if (next.y == bottom + 2 or occupied.contains(next)) continue;
                p = next;
                moved = true;
                break;
            }
            if (!moved) break;
        }
        try occupied.put(p, {});
        settled += 1;
    }
    return c.answer(a, settled);
}
pub fn tests(a: c.Allocator) !void {
    const sample = "498,4 -> 498,6 -> 496,6\n503,4 -> 502,4 -> 502,9 -> 494,9\n";
    try c.expect(a, @This(), sample, 1, "24");
    try c.expect(a, @This(), sample, 2, "93");
}
