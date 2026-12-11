const std = @import("std");
const wires = @import("year").wires;

fn solve(a: std.mem.Allocator, source: []const u8) !u128 {
    return wires.evaluate(a, try wires.parse(a, source));
}

pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    try wires.selfTest(a);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
