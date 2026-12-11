const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, sides: bool) !u64 {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    var grid: std.ArrayList(u8) = .empty;
    defer grid.deinit(a);
    var width: usize = 0;
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        if (width == 0) width = row.len;
        if (width == 0 or row.len != width) return error.InvalidGarden;
        try grid.appendSlice(a, row);
    }
    const seen = try a.alloc(bool, grid.items.len);
    defer a.free(seen);
    @memset(seen, false);
    const region = try a.alloc(bool, grid.items.len);
    defer a.free(region);
    var cells: std.ArrayList(usize) = .empty;
    defer cells.deinit(a);
    var total: u64 = 0;
    const w: isize = @intCast(width);
    const h: isize = @intCast(grid.items.len / width);
    for (grid.items, 0..) |value, seed| {
        if (seen[seed]) continue;
        @memset(region, false);
        cells.clearRetainingCapacity();
        try cells.append(a, seed);
        seen[seed] = true;
        region[seed] = true;
        var head: usize = 0;
        while (head < cells.items.len) : (head += 1) {
            const p = cells.items[head];
            const x: isize = @intCast(p % width);
            const y: isize = @intCast(p / width);
            for ([_][2]isize{ .{ 1, 0 }, .{ -1, 0 }, .{ 0, 1 }, .{ 0, -1 } }) |d| {
                const nx = x + d[0];
                const ny = y + d[1];
                if (nx < 0 or ny < 0 or nx >= w or ny >= h) continue;
                const q: usize = @intCast(ny * w + nx);
                if (!seen[q] and grid.items[q] == value) {
                    seen[q] = true;
                    region[q] = true;
                    try cells.append(a, q);
                }
            }
        }
        var edges: u64 = 0;
        var corners: u64 = 0;
        for (cells.items) |p| {
            const x: isize = @intCast(p % width);
            const y: isize = @intCast(p / width);
            for ([_][2]isize{ .{ 1, 0 }, .{ -1, 0 }, .{ 0, 1 }, .{ 0, -1 } }) |d| {
                if (!contains(region, w, h, x + d[0], y + d[1])) edges += 1;
            }
            for ([_]isize{ -1, 1 }) |dx| {
                for ([_]isize{ -1, 1 }) |dy| {
                    const aa = contains(region, w, h, x + dx, y);
                    const b = contains(region, w, h, x, y + dy);
                    if ((!aa and !b) or (aa and b and !contains(region, w, h, x + dx, y + dy))) corners += 1;
                }
            }
        }
        total += @as(u64, @intCast(cells.items.len)) * if (sides) corners else edges;
    }
    return total;
}
fn contains(region: []bool, w: isize, h: isize, x: isize, y: isize) bool {
    return x >= 0 and y >= 0 and x < w and y < h and region[@intCast(y * w + x)];
}
pub fn run(init: std.process.Init, sides: bool) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "AAAA\nBBCD\nBBCC\nEEEC", false) == 140);
    std.debug.assert(try solve(a, "AAAA\nBBCD\nBBCC\nEEEC", true) == 80);
    std.debug.assert(try solve(a, "AAA\nABA\nAAA", true) == 68);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, sides)});
}
