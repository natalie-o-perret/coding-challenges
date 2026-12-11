const std = @import("std");
const wires = @import("year").wires;

fn solve(a: std.mem.Allocator, source: []const u8) ![]const u8 {
    return wires.repair(a, try wires.parse(a, source), 4);
}

pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    try wires.selfTest(a);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, input)});
}
