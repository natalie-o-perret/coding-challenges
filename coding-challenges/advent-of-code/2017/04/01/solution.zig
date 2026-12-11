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
fn less(_: void, x: u8, y: u8) bool {
    return x < y;
}
fn solve(a: Allocator, source: []const u8, part: u8) ![]const u8 {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    var total: i64 = 0;
    while (lines.next()) |line| {
        const fields = try words(a, line);
        var seen = std.StringHashMap(void).init(a);
        var valid = true;
        for (fields) |word| {
            const key = try a.dupe(u8, word);
            if (part == 2) std.mem.sort(u8, key, {}, less);
            if (seen.contains(key)) valid = false;
            try seen.put(key, {});
        }
        if (valid) total += 1;
    }
    return answer(a, total);
}
pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(std.mem.eql(u8, try solve(a, "abc bca\nfoo bar\nx x\nabc cab bca", 1), "3"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "aa bb cc dd ee\naa bb cc dd aa\naa bb cc dd aaa\nabc bca", 1), "3"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, source, 1)});
}
