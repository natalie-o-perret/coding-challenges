const std = @import("std");

fn coordinate(source: []const u8) ![2]usize {
    var parts = std.mem.splitScalar(u8, source, ',');
    var values: [2]usize = undefined;
    for (&values) |*value| {
        const text = parts.next() orelse return error.InvalidCoordinate;
        if (text.len == 0) return error.InvalidCoordinate;
        for (text) |c| if (!std.ascii.isDigit(c)) return error.InvalidCoordinate;
        value.* = try std.fmt.parseInt(usize, text, 10);
    }
    if (parts.next() != null) return error.InvalidCoordinate;
    return values;
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !u64 {
    const lights = try allocator.alloc(u32, 1000000);
    defer allocator.free(lights);
    @memset(lights, 0);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len == 0) continue;
        const Operation = enum { on, off, toggle };
        var operation: Operation = undefined;
        var rest: []const u8 = undefined;
        if (std.mem.startsWith(u8, line, "turn on ")) {
            operation = .on;
            rest = line[8..];
        } else if (std.mem.startsWith(u8, line, "turn off ")) {
            operation = .off;
            rest = line[9..];
        } else if (std.mem.startsWith(u8, line, "toggle ")) {
            operation = .toggle;
            rest = line[7..];
        } else return error.InvalidInstruction;
        var corners = std.mem.splitSequence(u8, rest, " through ");
        const start = try coordinate(corners.next() orelse return error.InvalidRectangle);
        const end = try coordinate(corners.next() orelse return error.InvalidRectangle);
        if (corners.next() != null or start[0] > end[0] or end[0] >= 1000 or start[1] > end[1] or end[1] >= 1000)
            return error.InvalidRectangle;
        for (start[1]..end[1] + 1) |y| {
            for (start[0]..end[0] + 1) |x| {
                const value = &lights[y * 1000 + x];
                value.* = switch (operation) {
                    .on => value.* + 1,
                    .off => value.* -| 1,
                    .toggle => value.* + 2,
                };
            }
        }
    }
    var total: u64 = 0;
    for (lights) |value| total += value;
    return total;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    std.debug.assert(try solve(allocator, "turn on 0,0 through 0,0") == 1);
    std.debug.assert(try solve(allocator, "toggle 0,0 through 999,999") == 2000000);
    std.debug.assert(try solve(allocator, "turn off 0,0 through 999,999") == 0);
    std.debug.assert(try solve(allocator, "turn on 999,999 through 999,999\nturn off 999,999 through 999,999\nturn off 999,999 through 999,999") == 0);
    std.debug.assert(try solve(allocator, "") == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .limited(1024 * 1024));
    defer allocator.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(allocator, input)});
}
