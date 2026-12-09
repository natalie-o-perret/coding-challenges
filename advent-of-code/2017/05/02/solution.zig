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
    const jumps = try a.alloc(i64, fields.len);
    for (fields, 0..) |f, i| jumps[i] = try number(f);
    var position: i64 = 0;
    var steps: i64 = 0;
    while (position >= 0 and position < jumps.len) {
        const i: usize = @intCast(position);
        const offset = jumps[i];
        jumps[i] += if (part == 2 and offset >= 3) @as(i64, -1) else 1;
        position += offset;
        steps += 1;
    }
    return answer(a, steps);
}
pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(std.mem.eql(u8, try solve(a, "-1", 2), "1"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "0\n3\n0\n1\n-3", 2), "10"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, source, 2)});
}
