const std = @import("std");
const jigsaw = @import("year").jigsaw;

fn waterRoughness(allocator: std.mem.Allocator, source: []const u8) !u128 {
    return jigsaw.solve(allocator, source, 2);
}

pub fn main(init: std.process.Init) !void {
    try jigsaw.check(init.gpa);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try waterRoughness(init.gpa, input)});
}
