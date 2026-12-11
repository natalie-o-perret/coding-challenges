const std = @import("std");
const solver = @import("year").day18;
pub fn main(init: std.process.Init) !void {
    try solver.check(init.gpa);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    const answer = try solver.solve(init.gpa, source, 1);
    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    try stdout.interface.print("Zig: {s}\n", .{answer});
    try stdout.interface.flush();
}
