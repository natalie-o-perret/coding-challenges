const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var rope = [_]c.Point{.{ .x = 0, .y = 0 }} ** 10;
    const n: usize = if (part == 1) 2 else 10;
    var seen = std.AutoHashMap(c.Point, void).init(a);
    try seen.put(rope[n - 1], {});
    for (try c.lines(a, source)) |line| {
        if (line.len < 3 or line[1] != ' ') return error.InvalidMove;
        const count = try std.fmt.parseInt(usize, line[2..], 10);
        const d: c.Point = switch (line[0]) {
            'R' => .{ .x = 1, .y = 0 },
            'L' => .{ .x = -1, .y = 0 },
            'U' => .{ .x = 0, .y = 1 },
            'D' => .{ .x = 0, .y = -1 },
            else => return error.InvalidDirection,
        };
        for (0..count) |_| {
            rope[0].x += d.x;
            rope[0].y += d.y;
            for (1..n) |i| {
                const dx = rope[i - 1].x - rope[i].x;
                const dy = rope[i - 1].y - rope[i].y;
                if (@abs(dx) > 1 or @abs(dy) > 1) {
                    rope[i].x += std.math.sign(dx);
                    rope[i].y += std.math.sign(dy);
                }
            }
            try seen.put(rope[n - 1], {});
        }
    }
    return c.answer(a, seen.count());
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "R 4\nU 4\nL 3\nD 1\nR 4\nD 1\nL 5\nR 2\n", 1, "13");
    try c.expect(a, @This(), "R 5\nU 8\nL 8\nD 3\nR 17\nD 10\nL 25\nU 20\n", 2, "36");
}
