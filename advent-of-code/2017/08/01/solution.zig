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
    var registers = std.StringHashMap(i64).init(a);
    var highest: i64 = 0;
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |line| {
        const f = try words(a, line);
        try ensure(f.len == 7 and std.mem.eql(u8, f[3], "if"));
        const inc = std.mem.eql(u8, f[1], "inc");
        try ensure(inc or std.mem.eql(u8, f[1], "dec"));
        if (!registers.contains(f[0])) try registers.put(f[0], 0);
        if (!registers.contains(f[4])) try registers.put(f[4], 0);
        const x = registers.get(f[4]).?;
        const y = try number(f[6]);
        const op = f[5];
        const yes = if (std.mem.eql(u8, op, ">")) x > y else if (std.mem.eql(u8, op, "<")) x < y else if (std.mem.eql(u8, op, ">=")) x >= y else if (std.mem.eql(u8, op, "<=")) x <= y else if (std.mem.eql(u8, op, "==")) x == y else if (std.mem.eql(u8, op, "!=")) x != y else return error.InvalidInput;
        const amount = try number(f[2]);
        if (yes) {
            const value = registers.get(f[0]).? + (if (inc) amount else -amount);
            try registers.put(f[0], value);
            highest = @max(highest, value);
        }
    }
    if (part == 1) {
        var values = registers.valueIterator();
        if (values.next()) |v| {
            highest = v.*;
            while (values.next()) |w| highest = @max(highest, w.*);
        } else {
            highest = 0;
        }
    }
    return answer(a, highest);
}
pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(std.mem.eql(u8, try solve(a, "a dec 1 if b == 0", 1), "0"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "a inc 5 if a == 0\na dec 10 if a == 5", 1), "-5"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "b inc 5 if a > 1\na inc 1 if b < 5\nc dec -10 if a >= 1\nc inc -20 if c == 10", 1), "1"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, source, 1)});
}
