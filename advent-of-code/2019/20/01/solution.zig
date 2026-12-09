const std = @import("std");
const solver = @import("year").day20;

pub fn main(init: std.process.Init) !void {
    try solver.checks(init.gpa);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solver.answer(init.gpa, input, false)});
}
