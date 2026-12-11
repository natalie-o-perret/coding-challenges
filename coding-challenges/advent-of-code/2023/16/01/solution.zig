const std = @import("std");
const year = @import("year");

fn solve(a: std.mem.Allocator, source: []const u8) !i128 {
    return year.solve(a, 16, 1, source);
}

pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    try year.check(init, a, 16, 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
