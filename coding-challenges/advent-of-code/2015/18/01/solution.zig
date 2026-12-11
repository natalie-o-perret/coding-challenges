const std = @import("std");

fn corner(x: usize, y: usize, width: usize, height: usize) bool {
    return (x == 0 or x == width - 1) and (y == 0 or y == height - 1);
}

fn solve(allocator: std.mem.Allocator, source: []const u8, steps: usize, stuck: bool) !usize {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(allocator);
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| try rows.append(allocator, std.mem.trimEnd(u8, raw, "\r"));
    const height = rows.items.len;
    const width = rows.items[0].len;
    if (width == 0) return error.InvalidGrid;
    var lights = try allocator.alloc(bool, width * height);
    defer allocator.free(lights);
    var next = try allocator.alloc(bool, width * height);
    defer allocator.free(next);
    for (rows.items, 0..) |row, y| {
        if (row.len != width) return error.InvalidGrid;
        for (row, 0..) |cell, x| {
            if (cell != '#' and cell != '.') return error.InvalidGrid;
            lights[y * width + x] = cell == '#' or (stuck and corner(x, y, width, height));
        }
    }
    for (0..steps) |_| {
        for (0..height) |y| {
            for (0..width) |x| {
                var neighbours: usize = 0;
                for (y - @intFromBool(y > 0)..@min(y + 2, height)) |ny| {
                    for (x - @intFromBool(x > 0)..@min(x + 2, width)) |nx| {
                        if ((nx != x or ny != y) and lights[ny * width + nx]) neighbours += 1;
                    }
                }
                next[y * width + x] = (stuck and corner(x, y, width, height)) or neighbours == 3 or (neighbours == 2 and lights[y * width + x]);
            }
        }
        std.mem.swap([]bool, &lights, &next);
    }
    var count: usize = 0;
    for (lights) |on| count += @intFromBool(on);
    return count;
}

pub fn main(init: std.process.Init) !void {
    const sample = ".#.#.#\n...##.\n#....#\n..#...\n#.#..#\n####..";
    std.debug.assert(try solve(init.gpa, sample, 4, false) == 4);
    std.debug.assert(try solve(init.gpa, sample, 5, true) == 17);
    std.debug.assert(try solve(init.gpa, "...\n...\n...", 100, false) == 0);
    std.debug.assert(try solve(init.gpa, "...\n...\n...", 100, true) == 4);
    std.debug.assert(try solve(init.gpa, "...\n...\n...", 0, true) == 4);
    std.debug.assert(try solve(init.gpa, "###\n...", 1, false) == 2);
    std.debug.assert(try solve(init.gpa, "###", 1, false) == 1);
    std.debug.assert(try solve(init.gpa, ".", 100, true) == 1);
    std.debug.assert(try solve(init.gpa, "...", 100, true) == 2);
    std.debug.assert(try solve(init.gpa, ".\n.\n.", 100, true) == 2);
    std.debug.assert(try solve(init.gpa, "#", 1, false) == 0);
    for ([_][]const u8{ "", "..\n.", ".x", " ." }) |invalid| {
        try std.testing.expectError(error.InvalidGrid, solve(init.gpa, invalid, 1, false));
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input, 100, false)});
}
