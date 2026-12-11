const std = @import("std");
const solver = @import("year").day21;
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solver.countPixels(init.gpa, "../.# => ##./#../...\n.#./..#/### => #..#/..../..../#..#", 2) == 12);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solver.countPixels(init.gpa, source, 18)});
}
