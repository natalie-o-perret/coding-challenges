const std = @import("std");
const Levels = std.AutoHashMap(i32, u32);
fn parse(text: []const u8) !u32 {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, text, "\r\n "), '\n');
    var y: u5 = 0;
    var mask: u32 = 0;
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        if (row.len != 5 or y >= 5) return error.InvalidGrid;
        for (row, 0..) |c, x| {
            if (c != '.' and c != '#') return error.InvalidGrid;
            if (c == '#') {
                mask |= @as(u32, 1) << @as(u5, @intCast(5 * @as(usize, y) + x));
            }
        }
        y += 1;
    }
    if (y != 5) return error.InvalidGrid;
    return mask;
}
fn bit(levels: *const Levels, l: i32, i: i32) u32 {
    return ((levels.get(l) orelse 0) >> @as(u5, @intCast(i))) & 1;
}
fn step(a: std.mem.Allocator, levels: *const Levels, recursive: bool) !Levels {
    var result = Levels.init(a);
    var lo: i32 = 0;
    var hi: i32 = 0;
    var keys = levels.keyIterator();
    while (keys.next()) |l| {
        lo = @min(lo, l.*);
        hi = @max(hi, l.*);
    }
    if (recursive) {
        lo -= 1;
        hi += 1;
    }
    var l = lo;
    while (l <= hi) : (l += 1) {
        var mask: u32 = 0;
        for (0..25) |index| {
            if (recursive and index == 12) continue;
            const i: i32 = @intCast(index);
            const x = @mod(i, 5);
            const y = @divTrunc(i, 5);
            var n: u32 = 0;
            for ([_][2]i32{ .{ 1, 0 }, .{ -1, 0 }, .{ 0, 1 }, .{ 0, -1 } }) |d| {
                const nx = x + d[0];
                const ny = y + d[1];
                if (recursive and nx == 2 and ny == 2) {
                    for (0..5) |kk| {
                        const k: i32 = @intCast(kk);
                        n += bit(levels, l + 1, if (d[0] == 1) k * 5 else if (d[0] == -1) k * 5 + 4 else if (d[1] == 1) k else 20 + k);
                    }
                } else if (recursive and (nx < 0 or nx > 4 or ny < 0 or ny > 4)) {
                    n += bit(levels, l - 1, if (nx < 0) 11 else if (nx > 4) 13 else if (ny < 0) 7 else 17);
                } else if (nx >= 0 and nx < 5 and ny >= 0 and ny < 5) {
                    n += bit(levels, l, ny * 5 + nx);
                }
            }
            if (n == 1 or (n == 2 and bit(levels, l, i) == 0)) mask |= @as(u32, 1) << @as(u5, @intCast(index));
        }
        if (mask != 0) try result.put(l, mask);
    }
    return result;
}
pub fn solve(a: std.mem.Allocator, text: []const u8, recursive: bool, minutes: usize) !u32 {
    var mask = try parse(text);
    var levels = Levels.init(a);
    defer levels.deinit();
    if (recursive) {
        try levels.put(0, mask & ~(@as(u32, 1) << 12));
        for (0..minutes) |_| {
            const next = try step(a, &levels, true);
            levels.deinit();
            levels = next;
        }
        var count: u32 = 0;
        var values = levels.valueIterator();
        while (values.next()) |m| {
            count += @popCount(m.*);
        }
        return count;
    }
    var seen = std.AutoHashMap(u32, void).init(a);
    defer seen.deinit();
    while (!seen.contains(mask)) {
        try seen.put(mask, {});
        levels.clearRetainingCapacity();
        try levels.put(0, mask);
        var next = try step(a, &levels, false);
        mask = next.get(0) orelse 0;
        next.deinit();
    }
    return mask;
}
pub fn checks(a: std.mem.Allocator) !void {
    const s = "....#\n#..#.\n#..##\n..#..\n#....";
    std.debug.assert(try solve(a, s, false, 200) == 2129920);
    std.debug.assert(try solve(a, s, true, 10) == 99);
    std.debug.assert(try solve(a, ".....\n.....\n..#..\n.....\n.....", true, 0) == 0);
}
pub fn answer(a: std.mem.Allocator, text: []const u8, part2: bool) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try solve(a, text, part2, 200)});
}
