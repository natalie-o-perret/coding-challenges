const std = @import("std");
const day = @import("year").day15;
pub fn main(init: std.process.Init) !void {
    try day.check(init.gpa);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const answer = try day.solve(init.gpa, input, 30000000);
    var buffer: [128]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{answer});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
