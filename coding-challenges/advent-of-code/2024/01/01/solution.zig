const std = @import("std");

fn numbers(a: std.mem.Allocator, s: []const u8, delims: []const u8) ![]i128 {
    var out: std.ArrayList(i128) = .empty;
    errdefer out.deinit(a);
    var it = std.mem.tokenizeAny(u8, s, delims);
    while (it.next()) |n| try out.append(a, try std.fmt.parseInt(i64, n, 10));
    return out.toOwnedSlice(a);
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part2: bool) !i128 {
    var left: std.ArrayList(i128) = .empty;
    defer left.deinit(a);
    var right: std.ArrayList(i128) = .empty;
    defer right.deinit(a);
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        const ns = try numbers(a, line, " \t");
        defer a.free(ns);
        if (ns.len != 2) return error.InvalidColumns;
        try left.append(a, ns[0]);
        try right.append(a, ns[1]);
    }
    std.mem.sort(i128, left.items, {}, std.sort.asc(i128));
    std.mem.sort(i128, right.items, {}, std.sort.asc(i128));
    var total: i128 = 0;
    for (left.items, 0..) |n, i| {
        if (part2) {
            for (right.items) |m| {
                if (m == n) total += n;
            }
        } else total += @intCast(@abs(n - right.items[i]));
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "1 3\n2 2\n3 3\n", false) == 2);
    std.debug.assert(try solve(a, "1 3\n2 2\n3 3\n", true) == 8);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
