const std = @import("std");
const day = @import("year").day01;
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try day.solve(a, "1010\n1010\n1000\n500\n520", 1) == 1020100);
    std.debug.assert(try day.solve(a, "1010\n1010\n1000\n500\n520", 2) == 260000000);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try day.solve(a, input, 2)});
}
