const std = @import("std");
const day = @import("year").day06;
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try day.solve(a, "ab\nac\n\nb", 2) == 2);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try day.solve(a, input, 2)});
}
