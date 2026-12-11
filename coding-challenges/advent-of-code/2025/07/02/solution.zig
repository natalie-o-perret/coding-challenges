const std = @import("std");

fn solve(allocator: std.mem.Allocator, source: []const u8) !u128 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const text = try std.mem.replaceOwned(u8, a, std.mem.trimEnd(u8, source, "\r\n"), "\r\n", "\n");
    var rows: std.ArrayList([]const u8) = .empty;
    var lines = std.mem.splitScalar(u8, text, '\n');
    var starts: usize = 0;
    var sx: usize = 0;
    var sy: usize = 0;
    while (lines.next()) |line| {
        if (line.len == 0 or (rows.items.len > 0 and line.len != rows.items[0].len)) return error.InvalidManifold;
        for (line, 0..) |c, x| {
            if (c == 'S') {
                starts += 1;
                sx = x;
                sy = rows.items.len;
            } else if (c != '.' and c != '^') return error.InvalidManifold;
        }
        try rows.append(a, line);
    }
    if (starts != 1) return error.InvalidStart;
    const width = rows.items[0].len;
    var beams = try a.alloc(u128, width);
    @memset(beams, 0);
    beams[sx] = 1;
    var following = try a.alloc(u128, width);
    var escaped: u128 = 0;
    for (rows.items[sy + 1 ..]) |row| {
        @memset(following, 0);
        for (beams, 0..) |count, col| {
            if (row[col] == '^') {
                if (col > 0) following[col - 1] += count else escaped += count;
                if (col + 1 < width) following[col + 1] += count else escaped += count;
            } else following[col] += count;
        }
        std.mem.swap([]u128, &beams, &following);
    }
    for (beams) |count| escaped += count;
    return escaped;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, "..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n") == 6);
    std.debug.assert(try solve(init.gpa, "S\n^\n^\n") == 2);
    std.debug.assert(try solve(init.gpa, "S.\n^.\n") == 2);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(16 * 1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input)});
}
