const std = @import("std");
const assembunny = @import("year").assembunny;
fn solve(allocator: std.mem.Allocator, text: []const u8) !i64 {
    return assembunny.clockSeed(allocator, text);
}
pub fn main(init: std.process.Init) !void {
    try assembunny.selfTest(init.gpa);
    std.debug.assert(try solve(init.gpa, "dec a\nout a\ninc a\nout a\njnz 1 -4") == 1);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, text)});
}
