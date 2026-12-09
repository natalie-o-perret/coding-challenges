const std = @import("std");

fn solve(a: std.mem.Allocator, source: []const u8) !usize {
    var locks: std.ArrayList([5]usize) = .empty;
    var keys: std.ArrayList([5]usize) = .empty;
    const normalized = try std.mem.replaceOwned(u8, a, source, "\r", "");
    var blocks = std.mem.splitSequence(u8, std.mem.trim(u8, normalized, "\n "), "\n\n");
    while (blocks.next()) |block| {
        var lines = std.mem.splitScalar(u8, block, '\n');
        var rows: [7][]const u8 = undefined;
        for (&rows) |*row| {
            row.* = lines.next() orelse return error.InvalidHeight;
            if (row.len != 5) return error.InvalidWidth;
            for (row.*) |cell| if (cell != '#' and cell != '.') return error.InvalidCell;
        }
        if (lines.next() != null) return error.InvalidHeight;
        const lock = std.mem.eql(u8, rows[0], "#####") and std.mem.eql(u8, rows[6], ".....");
        const key = std.mem.eql(u8, rows[0], ".....") and std.mem.eql(u8, rows[6], "#####");
        if (!lock and !key) return error.InvalidBoundary;
        var profile = [_]usize{0} ** 5;
        for (0..5) |x| {
            var gap = false;
            for (0..7) |y| {
                if (rows[if (lock) y else 6 - y][x] == '.') {
                    gap = true;
                } else {
                    if (gap) return error.NonContiguousColumn;
                    profile[x] += 1;
                }
            }
            profile[x] -= 1;
        }
        if (lock) try locks.append(a, profile) else try keys.append(a, profile);
    }
    var count: usize = 0;
    for (locks.items) |lock| {
        for (keys.items) |key| {
            var fits = true;
            for (lock, key) |x, y| if (x + y > 5) {
                fits = false;
            };
            if (fits) count += 1;
        }
    }
    return count;
}

pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(try solve(a, "#####\n.....\n.....\n.....\n.....\n.....\n.....\n\n.....\n.....\n.....\n.....\n.....\n.....\n#####") == 1);
    std.debug.assert(try solve(a, "#####\n#####\n#####\n#####\n#####\n#####\n.....\n\n.....\n.....\n.....\n.....\n.....\n#####\n#####") == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
