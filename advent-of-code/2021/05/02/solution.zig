const std = @import("std");
const year = @import("year");
fn solve(a: std.mem.Allocator, input: []const u8) ![]const u8 {
    return year.solve(a, 5, 2, input);
}
pub fn main(init: std.process.Init) !void {
    try year.check(init.gpa, 5);
    try year.run(init, solve);
}
