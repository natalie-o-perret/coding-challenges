const std = @import("std");
const year = @import("year");
fn solve(a: std.mem.Allocator, input: []const u8) ![]const u8 {
    return year.solve(a, 12, 1, input);
}
pub fn main(init: std.process.Init) !void {
    try year.check(init.gpa, 12);
    try year.run(init, solve);
}
