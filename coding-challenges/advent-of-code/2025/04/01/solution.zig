const std = @import("std");

fn neighbours(width: usize, height: usize, index: usize) [8]?usize {
    const x = index % width;
    const y = index / width;
    var result = [_]?usize{null} ** 8;
    var count: usize = 0;
    for (y - @intFromBool(y > 0)..@min(y + 2, height)) |ny| {
        for (x - @intFromBool(x > 0)..@min(x + 2, width)) |nx| {
            if (nx == x and ny == y) continue;
            result[count] = ny * width + nx;
            count += 1;
        }
    }
    return result;
}

fn accessible(grid: []const u8, width: usize, index: usize) bool {
    var count: usize = 0;
    for (neighbours(width, grid.len / width, index)) |near| {
        if (near) |n| {
            if (grid[n] == '@') count += 1;
        }
    }
    return count < 4;
}

fn accessibleRolls(allocator: std.mem.Allocator, source: []const u8, repeat: bool) !usize {
    var grid: std.ArrayList(u8) = .empty;
    defer grid.deinit(allocator);
    var width: usize = 0;
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        if (grid.items.len == 0) width = row.len;
        if (width == 0 or row.len != width) return error.InvalidGrid;
        for (row) |c| if (c != '.' and c != '@') return error.InvalidGrid;
        try grid.appendSlice(allocator, row);
    }
    var pending: std.ArrayList(usize) = .empty;
    defer pending.deinit(allocator);
    for (grid.items, 0..) |cell, index| {
        if (cell == '@' and accessible(grid.items, width, index)) try pending.append(allocator, index);
    }
    if (!repeat) return pending.items.len;
    var removed: usize = 0;
    while (pending.pop()) |index| {
        if (grid.items[index] != '@') continue;
        grid.items[index] = '.';
        removed += 1;
        for (neighbours(width, grid.items.len / width, index)) |near| {
            if (near) |n| {
                if (grid.items[n] == '@' and accessible(grid.items, width, n)) try pending.append(allocator, n);
            }
        }
    }
    return removed;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try accessibleRolls(a, "@@@\n@@@\n@@@", false) == 4);
    std.debug.assert(try accessibleRolls(a, "@@@\n@@@\n@@@", true) == 9);
    std.debug.assert(try accessibleRolls(a, "@@@@\n@@@@\n@@@@\n@@@@", true) == 4);
    std.debug.assert(try accessibleRolls(a, "@..\n.@.\n..@", true) == 3);
    std.debug.assert(try accessibleRolls(a, ".", true) == 0);
    std.debug.assert(try accessibleRolls(a, "@", false) == 1);
    try std.testing.expectError(error.InvalidGrid, accessibleRolls(a, "..\n.", true));
    try std.testing.expectError(error.InvalidGrid, accessibleRolls(a, "", true));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try accessibleRolls(a, input, false)});
}
