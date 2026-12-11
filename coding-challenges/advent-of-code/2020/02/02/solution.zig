const std = @import("std");
const day = @import("year").day02;
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try day.solve(a, "1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc", 2) == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try day.solve(a, input, 2)});
}
