const std = @import("std");
pub fn main(init: std.process.Init, comptime day: u8, comptime part: u8) !void {
    const solver = switch (day) {
        1 => @import("zig/day01.zig"),
        2 => @import("zig/day02.zig"),
        3 => @import("zig/day03.zig"),
        4 => @import("zig/day04.zig"),
        5 => @import("zig/day05.zig"),
        6 => @import("zig/day06.zig"),
        7 => @import("zig/day07.zig"),
        8 => @import("zig/day08.zig"),
        9 => @import("zig/day09.zig"),
        10 => @import("zig/day10.zig"),
        11 => @import("zig/day11.zig"),
        12 => @import("zig/day12.zig"),
        13 => @import("zig/day13.zig"),
        14 => @import("zig/day14.zig"),
        15 => @import("zig/day15.zig"),
        16 => @import("zig/day16.zig"),
        17 => @import("zig/day17.zig"),
        18 => @import("zig/day18.zig"),
        19 => @import("zig/day19.zig"),
        20 => @import("zig/day20.zig"),
        21 => @import("zig/day21.zig"),
        22 => @import("zig/day22.zig"),
        23 => @import("zig/day23.zig"),
        24 => @import("zig/day24.zig"),
        25 => @import("zig/day25.zig"),
        else => @compileError("Invalid day"),
    };
    try @import("zig/common.zig").main(init, solver, part);
}
