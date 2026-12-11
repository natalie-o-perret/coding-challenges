const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var sizes = std.StringHashMap(i64).init(a);
    var files = std.StringHashMap(i64).init(a);
    var path: std.ArrayList([]const u8) = .empty;
    try path.append(a, "");
    try sizes.put("", 0);
    for (try c.lines(a, source)) |line| {
        if (std.mem.startsWith(u8, line, "$ cd ")) {
            const name = line[5..];
            if (std.mem.eql(u8, name, "/")) {
                path.shrinkRetainingCapacity(1);
            } else if (std.mem.eql(u8, name, "..")) {
                if (path.items.len == 1) return error.AboveRoot;
                _ = path.pop();
            } else {
                const next = try std.fmt.allocPrint(a, "{s}/{s}", .{ path.items[path.items.len - 1], name });
                try path.append(a, next);
                if (!sizes.contains(next)) try sizes.put(next, 0);
            }
        } else if (line.len > 0 and std.ascii.isDigit(line[0])) {
            const space = std.mem.indexOfScalar(u8, line, ' ') orelse return error.InvalidFile;
            const n = try std.fmt.parseInt(i64, line[0..space], 10);
            const name = try std.fmt.allocPrint(a, "{s}/{s}", .{ path.items[path.items.len - 1], line[space + 1 ..] });
            if (files.get(name)) |previous| {
                if (previous != n) return error.ConflictingFile;
            } else {
                try files.put(name, n);
                for (path.items) |dir| sizes.getPtr(dir).?.* += n;
            }
        } else if (!std.mem.eql(u8, line, "$ ls") and !std.mem.startsWith(u8, line, "dir ")) return error.InvalidCommand;
    }
    const needed = sizes.get("").? - 40000000;
    var result: i64 = if (part == 1 or needed <= 0) 0 else std.math.maxInt(i64);
    var it = sizes.valueIterator();
    while (it.next()) |size| {
        if (part == 1 and size.* <= 100000) result += size.*;
        if (part == 2 and needed > 0 and size.* >= needed) result = @min(result, size.*);
    }
    return c.answer(a, result);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "$ cd /\n$ ls\ndir a\n10 f\n$ cd a\n20 g\n$ ls\n20 g\n", 1, "50");
    try c.expect(a, @This(), "$ cd /\n50000000 f\n", 2, "50000000");
}
