const std = @import("std");
const solver = @import("year").day19;
pub fn main(init: std.process.Init) !void {
    const test_result = try solver.trace(init.gpa, " |\n A\n");
    defer init.gpa.free(test_result.letters);
    std.debug.assert(std.mem.eql(u8, test_result.letters, "A") and test_result.steps == 2);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const result = try solver.trace(init.gpa, input);
    defer init.gpa.free(result.letters);
    std.debug.print("Zig: {s}\n", .{result.letters});
}
