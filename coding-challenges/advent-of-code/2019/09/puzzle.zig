const std = @import("std");
const intcode = @import("year").intcode;
const Allocator = std.mem.Allocator;
fn boost(a: Allocator, text: []const u8, part: u8) !i64 {
    const program = try intcode.parse(a, text);
    defer a.free(program);
    const out = try intcode.execute(a, program, &.{part});
    defer a.free(out);
    if (out.len == 0) return error.NoBoostOutput;
    return out[out.len - 1];
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try boost(a, text, part)});
}
pub fn check(a: Allocator) !void {
    try intcode.selfTest(a);
    std.debug.assert(try boost(a, "109,1,203,2,204,2,99", 2) == 2);
}
