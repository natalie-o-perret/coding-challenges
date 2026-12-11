const std = @import("std");
pub fn main(init: std.process.Init) !void {
    try @import("year").day14.run(init, false);
}
