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
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    var sum: i64 = 0;
    while (lines.next()) |line| {
        const fields = try words(a, line);
        try ensure(fields.len > 0);
        const row = try a.alloc(i64, fields.len);
        for (fields, 0..) |f, i| {
            row[i] = try number(f);
            try ensure(row[i] > 0);
        }
        var low = row[0];
        var high = row[0];
        var count: usize = 0;
        var quotient: i64 = 0;
        for (row, 0..) |v, i| {
            low = @min(low, v);
            high = @max(high, v);
            for (row[i + 1 ..]) |w| {
                const x = @max(v, w);
                const y = @min(v, w);
                if (@mod(x, y) == 0) {
                    count += 1;
                    quotient = @divTrunc(x, y);
                }
            }
        }
        if (part == 1) {
            sum += high - low;
        } else {
            try ensure(count == 1);
            sum += quotient;
        }
    }
    return answer(a, sum);
}
pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(std.mem.eql(u8, try solve(a, "2 4\n3 9", 1), "8"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "5 9 2 8\n9 4 7 3\n3 8 6 5", 1), "18"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, source, 1)});
}
