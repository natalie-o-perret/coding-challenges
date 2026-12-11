const std = @import("std");
const solver = @import("year").day12;
pub fn main(init: std.process.Init) !void {
    try solver.selfTest(init.gpa);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    const answer = try solver.solve(init.gpa, text, 2);
    defer init.gpa.free(answer);
    const out = try std.fmt.allocPrint(init.gpa, "Zig: {s}\n", .{answer});
    defer init.gpa.free(out);
    try std.Io.File.stdout().writeStreamingAll(init.io, out);
}
