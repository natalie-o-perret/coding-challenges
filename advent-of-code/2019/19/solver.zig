const std = @import("std");
const intcode = @import("year").intcode;
fn beam(a: std.mem.Allocator, program: []const i64, x: usize, y: usize) !bool {
    const r = try intcode.execute(a, program, &.{ @intCast(x), @intCast(y) });
    defer a.free(r);
    if (r.len != 1 or r[0] < 0 or r[0] > 1) return error.InvalidBeamOutput;
    return r[0] == 1;
}
fn square(a: std.mem.Allocator, context: anytype, comptime probe: anytype, size: usize) !usize {
    if (size == 0) return error.InvalidSquareSize;
    var previous = try a.alloc(usize, 0);
    defer a.free(previous);
    var older = try a.alloc(usize, 0);
    defer a.free(older);
    var diagonal: usize = 0;
    while (true) : (diagonal += 1) {
        const current = try a.alloc(usize, diagonal + 1);
        @memset(current, 0);
        for (current, 0..) |*edge, x| {
            const y = diagonal - x;
            if (try probe(a, context, x, y)) edge.* = 1 + @min(if (x > 0) previous[x - 1] else 0, if (y > 0) previous[x] else 0, if (x > 0 and y > 0) older[x - 1] else 0);
            if (edge.* >= size) {
                a.free(current);
                return (x + 1 - size) * 10000 + y + 1 - size;
            }
        }
        a.free(older);
        older = previous;
        previous = current;
    }
}
fn solve(a: std.mem.Allocator, text: []const u8, part2: bool) !usize {
    const program = try intcode.parse(a, text);
    defer a.free(program);
    if (part2) return square(a, program, beam, 100);
    var count: usize = 0;
    for (0..50) |y| {
        for (0..50) |x| {
            count += @intFromBool(try beam(a, program, x, y));
        }
    }
    return count;
}
pub fn answer(a: std.mem.Allocator, text: []const u8, part2: bool) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try solve(a, text, part2)});
}
fn testProbe(_: std.mem.Allocator, hole: bool, x: usize, y: usize) !bool {
    return if (hole) x >= 2 and y >= 1 and !(x == 3 and y == 2) else x >= y;
}
pub fn checks(a: std.mem.Allocator) !void {
    try intcode.selfTest(a);
    std.debug.assert(try square(a, false, testProbe, 3) == 20000);
    std.debug.assert(try square(a, true, testProbe, 2) == 20003);
    const p = try intcode.parse(a, "3,100,3,101,7,100,101,102,1008,102,0,102,4,102,99");
    defer a.free(p);
    std.debug.assert(try beam(a, p, 4, 3));
}
