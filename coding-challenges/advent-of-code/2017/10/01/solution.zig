const std = @import("std");
const knot = @import("year").knot;

fn solve(allocator: std.mem.Allocator, source: []const u8) !usize {
    var lengths: std.ArrayList(usize) = .empty;
    defer lengths.deinit(allocator);
    var fields = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), ',');
    while (fields.next()) |s| {
        const n = try std.fmt.parseInt(usize, s, 10);
        if (n > 256) return error.InvalidLength;
        try lengths.append(allocator, n);
    }
    const ring = try knot.sparse(allocator, lengths.items, 256, 1);
    defer allocator.free(ring);
    return ring[0] * ring[1];
}
pub fn main(init: std.process.Init) !void {
    const ring = try knot.sparse(init.gpa, &.{ 3, 4, 1, 5 }, 5, 1);
    defer init.gpa.free(ring);
    std.debug.assert(ring[0] == 3 and ring[1] == 4);
    std.debug.assert(try solve(init.gpa, "1,2,3") == 0);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, source)});
}
