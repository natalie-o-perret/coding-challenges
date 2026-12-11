const std = @import("std");
const solver = @import("year").day20;
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solver.closest(init.gpa, "p=<0,0,0>, v=<2,0,0>, a=<0,0,0>\np=<99999,0,0>, v=<1,0,0>, a=<0,0,0>") == 1);
    std.debug.assert(try solver.survivors(init.gpa, "p=<0,0,0>, v=<1,0,0>, a=<0,0,0>\np=<4000,0,0>, v=<-1,0,0>, a=<0,0,0>") == 0);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solver.survivors(init.gpa, source)});
}
