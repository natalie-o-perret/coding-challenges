const std = @import("std");
pub const Allocator = std.mem.Allocator;
pub const Point = struct { x: i64, y: i64 };

pub fn lines(a: Allocator, source: []const u8) ![]const []const u8 {
    var result: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (it.next()) |line| try result.append(a, std.mem.trimEnd(u8, line, "\r"));
    return result.toOwnedSlice(a);
}

pub fn ints(a: Allocator, source: []const u8) ![]i64 {
    var result: std.ArrayList(i64) = .empty;
    var i: usize = 0;
    while (i < source.len) {
        if (std.ascii.isDigit(source[i]) or (source[i] == '-' and i + 1 < source.len and std.ascii.isDigit(source[i + 1]))) {
            const start = i;
            i += 1;
            while (i < source.len and std.ascii.isDigit(source[i])) : (i += 1) {}
            try result.append(a, try std.fmt.parseInt(i64, source[start..i], 10));
        } else i += 1;
    }
    return result.toOwnedSlice(a);
}

pub fn answer(a: Allocator, value: anytype) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{value});
}

pub fn expect(a: Allocator, comptime day: type, source: []const u8, part: u8, wanted: []const u8) !void {
    const got = try day.solve(a, source, part);
    if (!std.mem.eql(u8, got, wanted)) {
        std.debug.print("Expected {s}, got {s}\n", .{ wanted, got });
        return error.AssertionFailed;
    }
}

pub fn main(init: std.process.Init, comptime day: type, comptime part: u8) !void {
    {
        var tests = std.heap.ArenaAllocator.init(init.gpa);
        defer tests.deinit();
        try day.tests(tests.allocator());
    }
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try day.solve(a, source, part)});
}
