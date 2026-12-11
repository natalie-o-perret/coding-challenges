const std = @import("std");
fn walk(grid: []const u8, width: usize, p: usize, ends: []bool) u64 {
    if (grid[p] == '9') {
        ends[p] = true;
        return 1;
    }
    var total: u64 = 0;
    const x = p % width;
    if (x > 0 and grid[p - 1] == grid[p] + 1) total += walk(grid, width, p - 1, ends);
    if (x + 1 < width and grid[p + 1] == grid[p] + 1) total += walk(grid, width, p + 1, ends);
    if (p >= width and grid[p - width] == grid[p] + 1) total += walk(grid, width, p - width, ends);
    if (p + width < grid.len and grid[p + width] == grid[p] + 1) total += walk(grid, width, p + width, ends);
    return total;
}
pub fn solve(a: std.mem.Allocator, source: []const u8, ratings: bool) !u64 {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    var grid: std.ArrayList(u8) = .empty;
    defer grid.deinit(a);
    var width: usize = 0;
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        if (width == 0) width = row.len;
        if (width == 0 or row.len != width) return error.InvalidMap;
        for (row) |c| {
            if (c < '0' or c > '9') return error.InvalidMap;
        }
        try grid.appendSlice(a, row);
    }
    const ends = try a.alloc(bool, grid.items.len);
    defer a.free(ends);
    var total: u64 = 0;
    for (grid.items, 0..) |c, p| {
        if (c != '0') continue;
        @memset(ends, false);
        const paths = walk(grid.items, width, p, ends);
        if (ratings) {
            total += paths;
        } else {
            for (ends) |v| {
                if (v) {
                    total += 1;
                }
            }
        }
    }
    return total;
}
pub fn run(init: std.process.Init, ratings: bool) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "0123456789", false) == 1);
    std.debug.assert(try solve(a, "0123456789", true) == 1);
    std.debug.assert(try solve(a, "000", false) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, ratings)});
}
