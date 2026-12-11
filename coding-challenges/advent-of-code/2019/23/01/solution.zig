const std = @import("std");
const day = @import("solver.zig");
pub fn main(init: std.process.Init) !void {
    try day.checks(init.gpa);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    const result = try day.answer(init.gpa, text, false);
    defer init.gpa.free(result);
    std.debug.print("Zig: {s}\n", .{result});
}
