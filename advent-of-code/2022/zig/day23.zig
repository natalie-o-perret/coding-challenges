const std = @import("std");
const c = @import("common.zig");
const Proposal = struct { from: c.Point, to: c.Point };
const directions = [_]c.Point{ .{ .x = 0, .y = -1 }, .{ .x = 0, .y = 1 }, .{ .x = -1, .y = 0 }, .{ .x = 1, .y = 0 } };
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var elves = std.AutoHashMap(c.Point, void).init(a);
    for (try c.lines(a, source), 0..) |row, y| for (row, 0..) |ch, x| {
        if (ch == '#') try elves.put(.{ .x = @intCast(x), .y = @intCast(y) }, {}) else if (ch != '.') return error.InvalidMap;
    };
    if (elves.count() == 0) return error.NoElves;
    var proposals: std.ArrayList(Proposal) = .empty;
    var counts = std.AutoHashMap(c.Point, usize).init(a);
    var round: usize = 0;
    while (true) : (round += 1) {
        proposals.clearRetainingCapacity();
        counts.clearRetainingCapacity();
        var it = elves.keyIterator();
        while (it.next()) |p| {
            var adjacent = false;
            for ([_]i64{ -1, 0, 1 }) |dx| for ([_]i64{ -1, 0, 1 }) |dy| {
                if ((dx != 0 or dy != 0) and elves.contains(.{ .x = p.x + dx, .y = p.y + dy })) adjacent = true;
            };
            if (!adjacent) continue;
            for (0..4) |offset| {
                const d = directions[(round + offset) % 4];
                var clear = true;
                for ([_]i64{ -1, 0, 1 }) |side| {
                    const q = c.Point{ .x = p.x + d.x + (if (d.x == 0) side else 0), .y = p.y + d.y + (if (d.y == 0) side else 0) };
                    if (elves.contains(q)) clear = false;
                }
                if (!clear) continue;
                const destination = c.Point{ .x = p.x + d.x, .y = p.y + d.y };
                try proposals.append(a, .{ .from = p.*, .to = destination });
                const count = try counts.getOrPut(destination);
                if (!count.found_existing) count.value_ptr.* = 0;
                count.value_ptr.* += 1;
                break;
            }
        }
        var moved: usize = 0;
        for (proposals.items) |proposal| if (counts.get(proposal.to).? == 1) {
            _ = elves.remove(proposal.from);
            try elves.put(proposal.to, {});
            moved += 1;
        };
        if (part == 2 and moved == 0) return c.answer(a, round + 1);
        if (part == 1 and round == 9) break;
    }
    var min_x: i64 = std.math.maxInt(i64);
    var min_y = min_x;
    var max_x: i64 = std.math.minInt(i64);
    var max_y = max_x;
    var it = elves.keyIterator();
    while (it.next()) |p| {
        min_x = @min(min_x, p.x);
        min_y = @min(min_y, p.y);
        max_x = @max(max_x, p.x);
        max_y = @max(max_y, p.y);
    }
    return c.answer(a, (max_x - min_x + 1) * (max_y - min_y + 1) - @as(i64, @intCast(elves.count())));
}
pub fn tests(a: c.Allocator) !void {
    const sample = "....#..\n..###.#\n#...#.#\n.#...##\n#.###..\n##.#.##\n.#..#..\n";
    try c.expect(a, @This(), sample, 1, "110");
    try c.expect(a, @This(), sample, 2, "20");
    try c.expect(a, @This(), "#\n", 1, "0");
    try c.expect(a, @This(), "#\n", 2, "1");
}
