const std = @import("std");
fn solve(n: u64) ![2]u64 {
    if (n == 0 or n > std.math.maxInt(i64)) return error.InvalidCount;
    var p: u64 = 1;
    var q: u64 = 1;
    while (p <= n / 2) p *= 2;
    while (q <= n / 3) q *= 3;
    return .{ 2 * (n - p) + 1, if (n == q) n else if (n - q <= q) n - q else (n - q) * 2 - q };
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(std.mem.eql(u64, &(try solve(5)), &.{ 3, 2 }));
    std.debug.assert(std.mem.eql(u64, &(try solve(1)), &.{ 1, 1 }));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    const n = try std.fmt.parseInt(u64, std.mem.trim(u8, source, &std.ascii.whitespace), 10);
    std.debug.print("Zig: {d}\n", .{(try solve(n))[0]});
}
