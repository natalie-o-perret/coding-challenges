const std = @import("std");
const c = @import("common.zig");
const State = struct { point: c.Point, time: i64 };
const Valley = struct {
    grid: []const []const u8,
    width: i64,
    height: i64,
    period: i64,
    start: c.Point,
    end: c.Point,
    fn free(self: Valley, p: c.Point, time: i64) bool {
        if (std.meta.eql(p, self.start) or std.meta.eql(p, self.end)) return true;
        if (p.x < 0 or p.x >= self.width or p.y < 0 or p.y >= self.height) return false;
        const x: usize = @intCast(p.x + 1);
        const y: usize = @intCast(p.y + 1);
        return self.grid[y][@as(usize, @intCast(@mod(p.x - time, self.width))) + 1] != '>' and
            self.grid[y][@as(usize, @intCast(@mod(p.x + time, self.width))) + 1] != '<' and
            self.grid[@as(usize, @intCast(@mod(p.y - time, self.height))) + 1][x] != 'v' and
            self.grid[@as(usize, @intCast(@mod(p.y + time, self.height))) + 1][x] != '^';
    }
    fn travel(self: Valley, a: c.Allocator, from: c.Point, to: c.Point, start_time: i64) !i64 {
        var seen = std.AutoHashMap(State, void).init(std.heap.page_allocator);
        defer seen.deinit();
        var queue: std.ArrayList(State) = .empty;
        defer queue.deinit(a);
        try queue.append(a, .{ .point = from, .time = start_time });
        try seen.put(.{ .point = from, .time = @mod(start_time, self.period) }, {});
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) {
            const state = queue.items[head];
            if (std.meta.eql(state.point, to)) return state.time;
            const time = state.time + 1;
            for ([_]c.Point{ .{ .x = 0, .y = 0 }, .{ .x = 1, .y = 0 }, .{ .x = -1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = 0, .y = -1 } }) |d| {
                const point = c.Point{ .x = state.point.x + d.x, .y = state.point.y + d.y };
                if (!self.free(point, time)) continue;
                const key = State{ .point = point, .time = @mod(time, self.period) };
                if (seen.contains(key)) continue;
                try seen.put(key, {});
                try queue.append(a, .{ .point = point, .time = time });
            }
        }
        return error.NoPath;
    }
};
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    const grid = try c.lines(a, source);
    if (grid.len < 3 or grid[0].len < 3) return error.SmallValley;
    const w: i64 = @intCast(grid[0].len - 2);
    const h: i64 = @intCast(grid.len - 2);
    var start: ?c.Point = null;
    var end: ?c.Point = null;
    for (grid, 0..) |row, y| {
        if (row.len != w + 2) return error.RaggedValley;
        for (row, 0..) |ch, x| {
            if (y == 0 or y + 1 == grid.len) {
                if (ch == '.') {
                    if (x == 0 or x + 1 == row.len) return error.InvalidOpening;
                    const p = c.Point{ .x = @as(i64, @intCast(x)) - 1, .y = if (y == 0) -1 else h };
                    if (y == 0) {
                        if (start != null) return error.MultipleOpenings;
                        start = p;
                    } else {
                        if (end != null) return error.MultipleOpenings;
                        end = p;
                    }
                } else if (ch != '#') return error.InvalidWall;
            } else if (x == 0 or x + 1 == row.len) {
                if (ch != '#') return error.InvalidWall;
            } else if (std.mem.indexOfScalar(u8, ".<>^v", ch) == null) return error.InvalidBlizzard;
        }
    }
    const gcd = std.math.gcd(@as(u64, @intCast(w)), @as(u64, @intCast(h)));
    const valley = Valley{ .grid = grid, .width = w, .height = h, .period = @divTrunc(w, @as(i64, @intCast(gcd))) * h, .start = start orelse return error.NoStart, .end = end orelse return error.NoEnd };
    var time = try valley.travel(a, valley.start, valley.end, 0);
    if (part == 2) {
        time = try valley.travel(a, valley.end, valley.start, time);
        time = try valley.travel(a, valley.start, valley.end, time);
    }
    return c.answer(a, time);
}
pub fn tests(a: c.Allocator) !void {
    const sample = "#.######\n#>>.<^<#\n#.<..<<#\n#>v.><>#\n#<^v^^>#\n######.#\n";
    try c.expect(a, @This(), sample, 1, "18");
    try c.expect(a, @This(), sample, 2, "54");
    try c.expect(a, @This(), "#.##\n#..#\n##.#\n", 2, "9");
}
