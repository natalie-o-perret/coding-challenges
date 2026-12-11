const std = @import("std");
pub fn main(init: std.process.Init) !void {
    try @import("year").day10.run(init, false);
}
