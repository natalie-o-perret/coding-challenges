const std = @import("std");
const year = @import("year");
fn solve(a: std.mem.Allocator, input: []const u8) ![]const u8 {
    return year.solve(a, 23, 2, input);
}
pub fn main(init: std.process.Init) !void {
    try year.check(init.gpa, 23);
    try year.run(init, solve);
}
