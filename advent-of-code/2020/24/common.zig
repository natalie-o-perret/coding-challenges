const std = @import("std");
const Tile = struct { x: i32, y: i32 };
const directions = [_]Tile{ .{ .x = 1, .y = 0 }, .{ .x = -1, .y = 0 }, .{ .x = 1, .y = -1 }, .{ .x = 0, .y = -1 }, .{ .x = 0, .y = 1 }, .{ .x = -1, .y = 1 } };
fn tiles(outer: std.mem.Allocator, source: []const u8, days: usize) !usize {
    var arena = std.heap.ArenaAllocator.init(outer);
    defer arena.deinit();
    const a = arena.allocator();
    const text = std.mem.trimEnd(u8, source, "\r\n");
    if (text.len == 0) return error.ExpectedPaths;
    var black = std.AutoHashMap(Tile, void).init(a);
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len == 0) return error.EmptyPath;
        var p = Tile{ .x = 0, .y = 0 };
        var i: usize = 0;
        while (i < line.len) {
            const d: usize = switch (line[i]) {
                'e' => 0,
                'w' => 1,
                'n', 's' => blk: {
                    if (i + 1 == line.len) return error.IncompleteDirection;
                    const north = line[i] == 'n';
                    i += 1;
                    break :blk switch (line[i]) {
                        'e' => if (north) @as(usize, 2) else 4,
                        'w' => if (north) @as(usize, 3) else 5,
                        else => return error.InvalidDirection,
                    };
                },
                else => return error.InvalidDirection,
            };
            p.x = try std.math.add(i32, p.x, directions[d].x);
            p.y = try std.math.add(i32, p.y, directions[d].y);
            i += 1;
        }
        if (!black.remove(p)) try black.put(p, {});
    }
    for (0..days) |_| {
        var counts = std.AutoHashMap(Tile, u8).init(a);
        var keys = black.keyIterator();
        while (keys.next()) |p| for (directions) |d| {
            const tile = Tile{ .x = try std.math.add(i32, p.x, d.x), .y = try std.math.add(i32, p.y, d.y) };
            const entry = try counts.getOrPut(tile);
            if (!entry.found_existing) entry.value_ptr.* = 0;
            entry.value_ptr.* += 1;
        };
        var next = std.AutoHashMap(Tile, void).init(a);
        var entries = counts.iterator();
        while (entries.next()) |entry| if (entry.value_ptr.* == 2 or (entry.value_ptr.* == 1 and black.contains(entry.key_ptr.*))) {
            try next.put(entry.key_ptr.*, {});
        };
        counts.deinit();
        black.deinit();
        black = next;
    }
    return black.count();
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try tiles(a, source, if (part == 2) 100 else 0)});
}
pub fn check(a: std.mem.Allocator) !void {
    std.debug.assert(try tiles(a, "esew\nnwwswee", 0) == 2);
    std.debug.assert(try tiles(a, "e\ne", 0) == 0);
    std.debug.assert(try tiles(a, "e\nw", 1) == 1);
    std.debug.assert(try tiles(a, "e", 1) == 0);
}
