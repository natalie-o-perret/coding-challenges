const std = @import("std");

fn total(value: std.json.Value) anyerror!i64 {
    var sum: i64 = 0;
    switch (value) {
        .integer => |number| return number,
        .float, .number_string => return error.ExpectedInteger,
        .array => |children| {
            for (children.items) |child| sum = try std.math.add(i64, sum, try total(child));
        },
        .object => |properties| {
            for (properties.values()) |child| {
                if (child == .string and std.mem.eql(u8, child.string, "red")) return 0;
            }
            for (properties.values()) |child| sum = try std.math.add(i64, sum, try total(child));
        },
        else => {},
    }
    return sum;
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !i64 {
    const parsed = try std.json.parseFromSlice(std.json.Value, allocator, source, .{});
    defer parsed.deinit();
    return total(parsed.value);
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    std.debug.assert(try solve(allocator, "{\"a\":[1,{\"b\":\"red\",\"c\":2},3],\"d\":4}") == 8);
    std.debug.assert(try solve(allocator, "[-1,{\"2\":\"3\",\"x\":4},true,null]") == 3);
    std.debug.assert(try solve(allocator, "[\"red\",1,5]") == 6);
    std.debug.assert(try solve(allocator, "{\"red\":5,\"a\":\"6\"}") == 5);
    std.debug.assert(try solve(allocator, "{\"x\":\"r\\u0065d\",\"n\":9}") == 0);
    std.debug.assert(try solve(allocator, "{\"a\":{\"x\":\"red\",\"n\":2},\"n\":3}") == 3);
    std.debug.assert(try solve(allocator, "-7") == -7);
    std.debug.assert(try solve(allocator, "[]") == 0);
    if (solve(allocator, "[1.5]")) |_| {
        return error.FractionAccepted;
    } else |err| std.debug.assert(err == error.ExpectedInteger);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .limited(16 * 1024 * 1024));
    defer allocator.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(allocator, input)});
}
