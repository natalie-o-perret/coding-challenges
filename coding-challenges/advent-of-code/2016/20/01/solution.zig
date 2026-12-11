const std = @import("std");
const Range = struct { a: u64, b: u64 };
const Answer = struct { first: ?u64, count: u64 };
fn solve(a: std.mem.Allocator, source: []const u8, maximum: u64) !Answer {
    var ranges: std.ArrayList(Range) = .empty;
    defer ranges.deinit(a);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len == 0) continue;
        var t = std.mem.splitScalar(u8, line, '-');
        const lo = try std.fmt.parseInt(u64, t.next() orelse return error.InvalidRange, 10);
        const hi = try std.fmt.parseInt(u64, t.next() orelse return error.InvalidRange, 10);
        if (t.next() != null or lo > hi or hi > maximum) return error.InvalidRange;
        try ranges.append(a, .{ .a = lo, .b = hi });
    }
    try ranges.append(a, .{ .a = maximum + 1, .b = maximum + 1 });
    std.mem.sort(Range, ranges.items, {}, struct {
        fn less(_: void, x: Range, y: Range) bool {
            return x.a < y.a;
        }
    }.less);
    var cursor: u64 = 0;
    var result: Answer = .{ .first = null, .count = 0 };
    for (ranges.items) |r| {
        if (r.a > cursor) {
            if (result.first == null) result.first = cursor;
            result.count += r.a - cursor;
        }
        cursor = @max(cursor, r.b + 1);
    }
    return result;
}
pub fn main(init: std.process.Init) !void {
    const sample = try solve(init.gpa, "5-8\n0-2\n4-7", 9);
    std.debug.assert(sample.first.? == 3 and sample.count == 2);
    const full = try solve(init.gpa, "0-4294967295", 4294967295);
    std.debug.assert(full.first == null and full.count == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{(try solve(init.gpa, input, 4294967295)).first orelse return error.NoAllowedAddress});
}
