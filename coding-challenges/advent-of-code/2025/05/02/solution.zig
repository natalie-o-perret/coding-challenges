const std = @import("std");
const Range = struct { low: u64, high: u64 };

fn number(s: []const u8) !u64 {
    if (s.len == 0) return error.InvalidId;
    for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidId;
    return std.fmt.parseInt(u64, s, 10);
}

fn less(_: void, x: Range, y: Range) bool {
    return if (x.low == y.low) x.high < y.high else x.low < y.low;
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !u128 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const text = try std.mem.replaceOwned(u8, a, std.mem.trim(u8, source, "\r\n "), "\r\n", "\n");
    var sections = std.mem.splitSequence(u8, text, "\n\n");
    const first = sections.next() orelse return error.InvalidDatabase;
    const second = sections.next() orelse return error.InvalidDatabase;
    if (sections.next() != null) return error.InvalidDatabase;
    var ids = std.mem.splitScalar(u8, second, '\n');
    while (ids.next()) |id| _ = try number(id);
    var ranges: std.ArrayList(Range) = .empty;
    var lines = std.mem.splitScalar(u8, first, '\n');
    while (lines.next()) |line| {
        var parts = std.mem.splitScalar(u8, line, '-');
        const low = try number(parts.next() orelse return error.InvalidRange);
        const high = try number(parts.next() orelse return error.InvalidRange);
        if (parts.next() != null or low > high) return error.InvalidRange;
        try ranges.append(a, .{ .low = low, .high = high });
    }
    std.mem.sort(Range, ranges.items, {}, less);
    var total: u128 = 0;
    var next: u128 = 0;
    for (ranges.items) |r| {
        const start = @max(@as(u128, r.low), next);
        if (start <= r.high) total += @as(u128, r.high) - start + 1;
        next = @max(next, @as(u128, r.high) + 1);
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, "2-4\n4-6\n9-9\n\n1\n2\n6\n9\n") == 6);
    std.debug.assert(try solve(init.gpa, "0-0\n1-1\n0-1\n\n9\n") == 2);
    std.debug.assert(try solve(init.gpa, "18446744073709551615-18446744073709551615\n\n0\n") == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(16 * 1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input)});
}
