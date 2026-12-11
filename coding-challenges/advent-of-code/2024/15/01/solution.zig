const std = @import("std");
pub fn main(init: std.process.Init) !void {
    try @import("year").day15.run(init, false);
}
