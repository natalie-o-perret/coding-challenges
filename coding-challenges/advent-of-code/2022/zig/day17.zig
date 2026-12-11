const std = @import("std");
const c = @import("common.zig");
const Cell = struct { x: i64, y: i64 };
const shapes = [_][]const Cell{
    &.{ .{ .x = 0, .y = 0 }, .{ .x = 1, .y = 0 }, .{ .x = 2, .y = 0 }, .{ .x = 3, .y = 0 } },
    &.{ .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = 1, .y = 1 }, .{ .x = 2, .y = 1 }, .{ .x = 1, .y = 2 } },
    &.{ .{ .x = 0, .y = 0 }, .{ .x = 1, .y = 0 }, .{ .x = 2, .y = 0 }, .{ .x = 2, .y = 1 }, .{ .x = 2, .y = 2 } },
    &.{ .{ .x = 0, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = 0, .y = 2 }, .{ .x = 0, .y = 3 } },
    &.{ .{ .x = 0, .y = 0 }, .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = 1, .y = 1 } },
};
fn fits(rows: []const u8, shape: []const Cell, x: i64, y: i64, minimum: *i64) bool {
    for (shape) |p| {
        const xx = x + p.x;
        const yy = y + p.y;
        minimum.* = @min(minimum.*, yy);
        if (xx < 0 or xx >= 7 or yy < 0) return false;
        if (yy < rows.len and rows[@intCast(yy)] & (@as(u8, 1) << @as(u3, @intCast(xx))) != 0) return false;
    }
    return true;
}
const Previous = struct { rocks: u64, height: u64 };
fn simulate(a: c.Allocator, source: []const u8, target: u64, cycles: bool, initial_window: usize) !u64 {
    const jets = std.mem.trim(u8, source, "\r\n");
    if (jets.len == 0 or initial_window == 0) return error.InvalidSimulation;
    for (jets) |ch| if (ch != '<' and ch != '>') return error.InvalidJet;
    var rows: std.ArrayList(u8) = .empty;
    try rows.append(a, 127);
    var seen = std.StringHashMap(Previous).init(a);
    defer seen.deinit();
    var queries: std.ArrayList(i64) = .empty;
    var window = initial_window;
    var jet: usize = 0;
    var rock: u64 = 0;
    var skipped: u64 = 0;
    var jumped = false;
    while (rock < target) {
        const shape = shapes[@intCast(rock % shapes.len)];
        var x: i64 = 2;
        var y: i64 = @intCast(rows.items.len + 3);
        var minimum: i64 = std.math.maxInt(i64);
        while (true) {
            const dx: i64 = if (jets[jet] == '<') -1 else 1;
            jet = (jet + 1) % jets.len;
            if (fits(rows.items, shape, x + dx, y, &minimum)) x += dx;
            if (!fits(rows.items, shape, x, y - 1, &minimum)) break;
            y -= 1;
        }
        for (shape) |p| {
            const yy: usize = @intCast(y + p.y);
            while (rows.items.len <= yy) try rows.append(a, 0);
            rows.items[yy] |= @as(u8, 1) << @as(u3, @intCast(x + p.x));
        }
        rock += 1;
        try queries.append(a, minimum);
        if (!cycles or jumped) continue;
        const height: u64 = rows.items.len - 1;
        if (height < window) continue;
        const prefix = try std.fmt.allocPrint(a, "{d}:{d}:", .{ rock % 5, jet });
        const key = try std.mem.concat(a, u8, &.{ prefix, rows.items[rows.items.len - window ..] });
        if (seen.get(key)) |previous| {
            const cutoff = @as(i64, @intCast(previous.height)) - @as(i64, @intCast(window));
            var certified = true;
            for (queries.items[@intCast(previous.rocks)..]) |queried| {
                if (queried <= cutoff) certified = false;
            }
            if (!certified) {
                window = try std.math.mul(usize, window, 2);
                seen.clearRetainingCapacity();
                continue;
            }
            // Matching windows and queries above the old cutoff prove translated repetition.
            const period = rock - previous.rocks;
            const repeats = (target - rock) / period;
            rock += repeats * period;
            skipped = repeats * (height - previous.height);
            jumped = true;
        } else try seen.put(key, .{ .rocks = rock, .height = height });
    }
    return rows.items.len - 1 + skipped;
}
pub fn tower(a: c.Allocator, source: []const u8, target: u64, cycles: bool) !u64 {
    return simulate(a, source, target, cycles, 32);
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    return c.answer(a, try tower(a, source, if (part == 1) 2022 else 1000000000000, true));
}
pub fn tests(a: c.Allocator) !void {
    const sample = ">>><<><>><<<>><>>><<<>>><<<><<<>><>><<>>";
    std.debug.assert(try tower(a, sample, 2022, true) == 3068);
    std.debug.assert(try tower(a, sample, 1000000000000, true) == 1514285714288);
    std.debug.assert(try tower(a, "<", 1000000000000, true) == 2200000000000);
    std.debug.assert(try tower(a, ">", 1000000000000, true) == 2600000000000);
    for ([_][]const u8{ "<", ">", "<><>>", sample }) |jets| {
        for ([_]u64{ 1, 150, 500 }) |count| {
            std.debug.assert(try tower(a, jets, count, true) == try tower(a, jets, count, false));
            std.debug.assert(try simulate(a, jets, count, true, 1) == try tower(a, jets, count, false));
        }
    }
}
