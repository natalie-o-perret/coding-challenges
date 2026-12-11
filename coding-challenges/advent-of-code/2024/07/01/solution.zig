const std = @import("std");

fn possible(target: u128, ns: []const u128, concat: bool) bool {
    if (ns.len == 1) return target == ns[0];
    const n = ns[ns.len - 1];
    const rest = ns[0 .. ns.len - 1];
    if (target >= n and possible(target - n, rest, concat)) return true;
    if (n == 0) {
        if (target == 0) return true;
    } else if (target % n == 0 and possible(target / n, rest, concat)) return true;
    var scale: u128 = 10;
    while (scale <= n) scale *= 10;
    return concat and target % scale == n and possible(target / scale, rest, concat);
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part2: bool) !i128 {
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    var total: i128 = 0;
    while (lines.next()) |line| {
        var fields = std.mem.splitScalar(u8, line, ':');
        const t = fields.next().?;
        const values = fields.next() orelse return error.InvalidEquation;
        if (fields.next() != null) return error.InvalidEquation;
        const target: u128 = try std.fmt.parseInt(u64, std.mem.trim(u8, t, " \t"), 10);
        var ns: std.ArrayList(u128) = .empty;
        defer ns.deinit(a);
        var tokens = std.mem.tokenizeAny(u8, values, " \t");
        while (tokens.next()) |n| try ns.append(a, try std.fmt.parseInt(u64, n, 10));
        if (ns.items.len == 0) return error.EmptyEquation;
        if (possible(target, ns.items, part2)) total += @intCast(target);
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", false) == 30);
    std.debug.assert(try solve(a, "10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", true) == 168);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
