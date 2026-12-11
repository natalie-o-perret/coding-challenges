const std = @import("std");
const assembunny = @import("year").assembunny;
fn solve(allocator: std.mem.Allocator, text: []const u8) !i64 {
    return assembunny.run(allocator, text, 12, 0);
}
pub fn main(init: std.process.Init) !void {
    try assembunny.selfTest(init.gpa);
    std.debug.assert(try solve(init.gpa, "inc a") == 13);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, text)});
}
