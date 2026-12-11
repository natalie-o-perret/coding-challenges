const std = @import("std");
fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}

fn solve(a: std.mem.Allocator, s: []const u8, part: u8) ![]const u8 {
    const simple = [_][]const u8{ "123", "456", "789" };
    const diamond = [_][]const u8{ "  1  ", " 234 ", "56789", " ABC ", "  D  " };
    const board: []const []const u8 = if (part == 1) &simple else &diamond;
    var x: i32 = if (part == 1) 1 else 0;
    var y: i32 = if (part == 1) 1 else 2;
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    var lines = std.mem.splitScalar(u8, trim(s), '\n');
    while (lines.next()) |raw| {
        for (trim(raw)) |c| {
            var nx = x;
            var ny = y;
            switch (c) {
                'U' => ny -= 1,
                'D' => ny += 1,
                'L' => nx -= 1,
                'R' => nx += 1,
                else => return error.InvalidDirection,
            }
            if (ny >= 0 and ny < board.len and nx >= 0 and nx < board[@intCast(ny)].len and board[@intCast(ny)][@intCast(nx)] != ' ') {
                x = nx;
                y = ny;
            }
        }
        try out.writer.writeByte(board[@intCast(y)][@intCast(x)]);
    }
    return a.dupe(u8, out.written());
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "ULL\nRRDDD\nLURDL\nUUUUD", 1);
    defer a.free(sample);
    const expected = [_][]const u8{ "1985", "5DB3" };
    std.debug.assert(std.mem.eql(u8, sample, expected[1 - 1]));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input, 1);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
