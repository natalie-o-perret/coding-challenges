const std = @import("std");
const ic = @import("../intcode.zig");
const Result = struct { blocks: usize, score: i64 };
fn play(a: std.mem.Allocator, program: []const i64, free: bool) !Result {
    var vm = try ic.Vm.init(a, program);
    defer vm.deinit();
    if (free) try vm.write(0, 2);
    var tiles = std.AutoHashMap([2]i64, i64).init(a);
    defer tiles.deinit();
    var pending: [3]i64 = undefined;
    var count: usize = 0;
    var score: i64 = 0;
    var ball: i64 = 0;
    var paddle: i64 = 0;
    while (true) switch (try vm.run()) {
        .halted => {
            if (count != 0) return error.IncompleteTile;
            var blocks: usize = 0;
            var it = tiles.valueIterator();
            while (it.next()) |tile| {
                if (tile.* == 2) blocks += 1;
            }
            return .{ .blocks = blocks, .score = score };
        },
        .blocked => {
            if (!free or count != 0) return error.UnexpectedJoystickInput;
            try vm.push(if (ball > paddle) 1 else if (ball < paddle) -1 else 0);
        },
        .output => |value| {
            pending[count] = value;
            count += 1;
            if (count == 3) {
                const x = pending[0];
                const y = pending[1];
                const tile = pending[2];
                if (x == -1 and y == 0) {
                    score = tile;
                } else {
                    if (x < 0 or y < 0 or tile < 0 or tile > 4) return error.InvalidTile;
                    try tiles.put(.{ x, y }, tile);
                    if (tile == 3) paddle = x;
                    if (tile == 4) ball = x;
                }
                count = 0;
            }
        },
        .running => {},
    };
}
pub fn solve(a: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    const program = try ic.parse(a, text);
    defer a.free(program);
    const result = try play(a, program, part == 2);
    return if (part == 1) std.fmt.allocPrint(a, "{d}", .{result.blocks}) else std.fmt.allocPrint(a, "{d}", .{result.score});
}
pub fn selfTest(a: std.mem.Allocator) !void {
    const x = try play(a, &.{ 104, 0, 104, 0, 104, 2, 104, 0, 104, 0, 104, 0, 99 }, false);
    const y = try play(a, &.{ 2, 50, 51, 52, 104, 2, 104, 0, 104, 4, 3, 53, 104, -1, 104, 0, 4, 53, 99 }, true);
    std.debug.assert(x.blocks == 0 and x.score == 0 and y.blocks == 0 and y.score == 1);
}
