const std = @import("std");
const solver = @import("year").day24;
pub fn main(init: std.process.Init) !void {
    const duplicate = try solver.bridges(init.gpa, "0/1\n0/1\n1/1");
    std.debug.assert(duplicate.strongest == 4 and duplicate.longest == 4);
    const longest = try solver.bridges(init.gpa, "0/9\n0/1\n1/1");
    std.debug.assert(longest.strongest == 9 and longest.longest == 3);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{(try solver.bridges(init.gpa, source)).strongest});
}
