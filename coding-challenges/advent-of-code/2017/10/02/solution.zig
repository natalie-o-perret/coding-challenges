const std = @import("std");
const knot = @import("year").knot;

fn solve(allocator: std.mem.Allocator, source: []const u8) ![32]u8 {
    const bytes = try knot.hash(allocator, std.mem.trimEnd(u8, source, "\r\n"));
    var result: [32]u8 = undefined;
    const digits = "0123456789abcdef";
    for (bytes, 0..) |b, i| {
        result[i * 2] = digits[b >> 4];
        result[i * 2 + 1] = digits[b & 15];
    }
    return result;
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(std.mem.eql(u8, &(try solve(init.gpa, "")), "a2582a3a0e66e6e86e3812dcb672a272"));
    std.debug.assert(std.mem.eql(u8, &(try solve(init.gpa, "1,2,3\n")), "3efbe78a8d82f29979031a4aa0b16a9d"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {s}\n", .{try solve(init.gpa, source)});
}
