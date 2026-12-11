const std = @import("std");
const Point = struct { x: i32, y: i32 };
fn distances(a: std.mem.Allocator, rows: [][]const u8, start: usize) ![]i32 {
    const h = rows.len;
    const w = rows[0].len;
    const d = try a.alloc(i32, h * w);
    @memset(d, -1);
    d[start] = 0;
    var q: std.ArrayList(usize) = .empty;
    defer q.deinit(a);
    try q.append(a, start);
    var head: usize = 0;
    while (head < q.items.len) : (head += 1) {
        const p = q.items[head];
        for ([_]Point{ .{ .x = 1, .y = 0 }, .{ .x = -1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = 0, .y = -1 } }) |delta| {
            const x = @as(i32, @intCast(p % w)) + delta.x;
            const y = @as(i32, @intCast(p / w)) + delta.y;
            if (x >= 0 and y >= 0 and x < w and y < h) {
                const v = @as(usize, @intCast(y)) * w + @as(usize, @intCast(x));
                if (rows[@intCast(y)][@intCast(x)] != '#' and d[v] < 0) {
                    d[v] = d[p] + 1;
                    try q.append(a, v);
                }
            }
        }
    }
    return d;
}
fn solve(a: std.mem.Allocator, text: []const u8, radius: i32, saving: i32) !u64 {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(a);
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |line| try rows.append(a, line);
    if (rows.items.len == 0) return error.InvalidGrid;
    const h = rows.items.len;
    const w = rows.items[0].len;
    var start: ?usize = null;
    var end: ?usize = null;
    for (rows.items, 0..) |row, y| {
        if (row.len != w) return error.InvalidGrid;
        for (row, 0..) |c, x| {
            switch (c) {
                'S' => {
                    if (start != null) return error.InvalidGrid;
                    start = y * w + x;
                },
                'E' => {
                    if (end != null) return error.InvalidGrid;
                    end = y * w + x;
                },
                '.', '#' => {},
                else => return error.InvalidGrid,
            }
        }
    }
    const ds = try distances(a, rows.items, start orelse return error.InvalidGrid);
    defer a.free(ds);
    const finish = end orelse return error.InvalidGrid;
    const de = try distances(a, rows.items, finish);
    defer a.free(de);
    if (ds[finish] < 0) return error.NoRoute;
    var count: u64 = 0;
    for (ds, 0..) |d, p| {
        if (d < 0) continue;
        var dx = -radius;
        while (dx <= radius) : (dx += 1) {
            const ax: @TypeOf(radius) = @intCast(@abs(dx));
            var dy = -radius + ax;
            while (dy <= radius - ax) : (dy += 1) {
                const ay: i32 = @intCast(@abs(dy));
                const x = @as(i32, @intCast(p % w)) + dx;
                const y = @as(i32, @intCast(p / w)) + dy;
                if ((dx == 0 and dy == 0) or x < 0 or y < 0 or x >= w or y >= h) continue;
                const e = de[@as(usize, @intCast(y)) * w + @as(usize, @intCast(x))];
                if (e >= 0 and ds[finish] - d - ax - ay - e >= saving) count += 1;
            }
        }
    }
    return count;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "S#E.\n....\n....", 20, 2) == 1);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(text);
    std.debug.print("Zig: {d}\n", .{try solve(a, text, 20, 100)});
}
