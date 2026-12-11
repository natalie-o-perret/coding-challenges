const std = @import("std");
const intcode = @import("year").intcode;
const Allocator = std.mem.Allocator;
fn diagnostic(a: Allocator, text: []const u8, part: u8) !i64 {
    const program = try intcode.parse(a, text);
    defer a.free(program);
    const out = try intcode.execute(a, program, &.{if (part == 1) 1 else 5});
    defer a.free(out);
    if (out.len == 0) return error.NoOutput;
    if (part == 1) for (out[0 .. out.len - 1]) |n| {
        if (n != 0) return error.FailedDiagnostic;
    };
    return out[out.len - 1];
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try diagnostic(a, text, part)});
}
pub fn check(a: Allocator) !void {
    try intcode.selfTest(a);
    std.debug.assert(try diagnostic(a, "3,0,4,0,99", 1) == 1);
    std.debug.assert(try diagnostic(a, "3,0,4,0,99", 2) == 5);
    const out = try intcode.execute(a, &.{ 3, 9, 8, 9, 10, 9, 4, 9, 99, -1, 8 }, &.{8});
    defer a.free(out);
    std.debug.assert(out[0] == 1);
}
