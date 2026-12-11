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
    const fields = try words(a, source);
    try ensure(fields.len > 0);
    const banks = try a.alloc(i64, fields.len);
    for (fields, 0..) |f, i| {
        banks[i] = try number(f);
        try ensure(banks[i] >= 0);
    }
    var seen = std.StringHashMap(i64).init(a);
    var steps: i64 = 0;
    while (true) {
        const key = try std.fmt.allocPrint(a, "{any}", .{banks});
        if (seen.get(key)) |first| return answer(a, if (part == 1) steps else steps - first);
        try seen.put(key, steps);
        var index: usize = 0;
        for (banks, 0..) |v, i| {
            if (v > banks[index]) index = i;
        }
        const blocks = banks[index];
        banks[index] = 0;
        const len: i64 = @intCast(banks.len);
        for (banks) |*v| v.* += @divTrunc(blocks, len);
        const extra: usize = @intCast(@mod(blocks, len));
        for (0..extra) |k| banks[(index + k + 1) % banks.len] += 1;
        steps += 1;
    }
}
pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(std.mem.eql(u8, try solve(a, "0", 2), "1"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "1 1", 2), "2"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "0 2 7 0", 2), "4"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, source, 2)});
}
