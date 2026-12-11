const std = @import("std");
fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}
fn triangle(r: [3]u64) bool {
    var v = r;
    std.mem.sort(u64, &v, {}, std.sort.asc(u64));
    return v[0] > v[2] - v[1];
}
fn solve(a: std.mem.Allocator, s: []const u8, part: u8) ![]const u8 {
    var rows: std.ArrayList([3]u64) = .empty;
    defer rows.deinit(a);
    var lines = std.mem.splitScalar(u8, trim(s), '\n');
    while (lines.next()) |line| {
        var nums = std.mem.tokenizeAny(u8, line, " \t\r");
        var row: [3]u64 = undefined;
        for (&row) |*n| {
            n.* = try number(nums.next() orelse return error.InvalidRow);
            if (n.* == 0) return error.InvalidSide;
        }
        if (nums.next() != null) return error.InvalidRow;
        try rows.append(a, row);
    }
    var count: usize = 0;
    if (part == 1) {
        for (rows.items) |r| {
            if (triangle(r)) count += 1;
        }
    } else {
        if (rows.items.len % 3 != 0) return error.IncompleteGroup;
        var i: usize = 0;
        while (i < rows.items.len) : (i += 3) {
            for (0..3) |j| {
                if (triangle(.{ rows.items[i][j], rows.items[i + 1][j], rows.items[i + 2][j] })) count += 1;
            }
        }
    }
    return std.fmt.allocPrint(a, "{d}", .{count});
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "101 301 501\n102 302 502\n103 303 503\n201 401 601\n202 402 602\n203 403 603", 2);
    defer a.free(sample);
    const expected = [_][]const u8{ "3", "6" };
    std.debug.assert(std.mem.eql(u8, sample, expected[2 - 1]));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input, 2);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
