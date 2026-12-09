const std = @import("std");
const puzzle = @import("puzzle.zig");
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    try puzzle.check(a);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try puzzle.solve(a, input, 2);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
