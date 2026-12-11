const std = @import("std");
const solver = @import("year").day22;
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solver.infect(init.gpa, "..#\n#..\n...", 7, false) == 5);
    std.debug.assert(try solver.infect(init.gpa, "..#\n#..\n...", 100, true) == 26);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solver.infect(init.gpa, source, 10000000, true)});
}
