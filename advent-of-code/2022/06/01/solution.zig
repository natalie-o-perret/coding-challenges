pub fn main(init: @import("std").process.Init) !void {
    try @import("year").main(init, 6, 1);
}
