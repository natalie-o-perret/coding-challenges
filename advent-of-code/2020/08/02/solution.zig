const std = @import("std");
const day = @import("year").day08;
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try day.solve(a, "jmp +0\nacc +4", 2) == 4);
    std.debug.assert(try day.solve(a, "nop +0\nacc +3\njmp -1\nacc +7", 2) == 10);
    std.debug.assert(try day.solve(a, "nop +0\nnop +9223372036854775807\njmp -1", 2) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try day.solve(a, input, 2)});
}
