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
    const s = std.mem.trim(u8, source, " \t\r\n");
    try ensure(s.len > 0 and (part == 1 or s.len % 2 == 0));
    const step: usize = if (part == 1) 1 else s.len / 2;
    var sum: i64 = 0;
    for (s, 0..) |c, i| {
        try ensure(c >= '0' and c <= '9');
        if (c == s[(i + step) % s.len]) sum += c - '0';
    }
    return answer(a, sum);
}
pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(std.mem.eql(u8, try solve(a, "1212", 2), "6"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "1111", 2), "4"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "1122", 2), "0"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, source, 2)});
}
