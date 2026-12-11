const std = @import("std");
const device = @import("year");
fn solve(a: std.mem.Allocator, source: []const u8) !i64 {
    return device.solve(a, source, 19, 1);
}
pub fn main(init: std.process.Init) !void {
    try device.selfTest(init.gpa);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input)});
}
