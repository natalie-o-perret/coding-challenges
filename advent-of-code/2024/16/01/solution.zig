const std = @import("std");
pub fn main(init: std.process.Init) !void {
    try @import("year").day16.run(init, false);
}
