const std = @import("std");
const Allocator = std.mem.Allocator;
fn ensure(condition: bool) !void {
    if (!condition) return error.InvalidInput;
}
fn number(s: []const u8) !i64 {
    return std.fmt.parseInt(i64, s, 10);
}
fn answer(a: Allocator, n: i64) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{n});
}
fn words(a: Allocator, s: []const u8) ![][]const u8 {
    var result: std.ArrayList([]const u8) = .empty;
    var it = std.mem.tokenizeAny(u8, s, " \t\r\n");
    while (it.next()) |w| try result.append(a, w);
    return result.toOwnedSlice(a);
}
fn solve(a: Allocator, source: []const u8, part: u8) ![]const u8 {
    const n = try number(std.mem.trim(u8, source, " \t\r\n"));
    try ensure(n > 0);
    if (part == 1) {
        var r: i64 = 0;
        while ((2 * r + 1) * (2 * r + 1) < n) : (r += 1) {}
        if (r == 0) return answer(a, 0);
        const d = @mod((2 * r + 1) * (2 * r + 1) - n, 2 * r) - r;
        return answer(a, r + @as(i64, @intCast(@abs(d))));
    }
    var cells = std.AutoHashMap([2]i64, i64).init(a);
    try cells.put(.{ 0, 0 }, 1);
    var x: i64 = 0;
    var y: i64 = 0;
    var length: usize = 1;
    const directions = [_][2]i64{ .{ 1, 0 }, .{ 0, 1 }, .{ -1, 0 }, .{ 0, -1 } };
    while (true) {
        for (directions, 0..) |v, d| {
            for (0..length) |_| {
                x += v[0];
                y += v[1];
                var sum: i64 = 0;
                var ox: i64 = -1;
                while (ox <= 1) : (ox += 1) {
                    var oy: i64 = -1;
                    while (oy <= 1) : (oy += 1) {
                        sum += cells.get(.{ x + ox, y + oy }) orelse 0;
                    }
                }
                if (sum > n) return answer(a, sum);
                try cells.put(.{ x, y }, sum);
            }
            if (d % 2 == 1) length += 1;
        }
    }
}
pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(std.mem.eql(u8, try solve(a, "1", 2), "2"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "12", 2), "23"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "23", 2), "25"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, source, 2)});
}
