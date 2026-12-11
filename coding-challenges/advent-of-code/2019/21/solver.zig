const std = @import("std");
const intcode = @import("year").intcode;
const Instruction = struct { op: enum { not_op, and_op, or_op }, s: u8, t: u8 };
fn instructions(run: bool, buffer: *[15]Instruction) []const Instruction {
    var len: usize = 0;
    for ("ABC", 0..) |c, i| {
        buffer[len] = .{ .op = .not_op, .s = c, .t = if (i == 0) 'J' else 'T' };
        len += 1;
        if (i > 0) {
            buffer[len] = .{ .op = .or_op, .s = 'T', .t = 'J' };
            len += 1;
        }
    }
    buffer[len] = .{ .op = .and_op, .s = 'D', .t = 'J' };
    len += 1;
    if (run) {
        for ([_]Instruction{ .{ .op = .not_op, .s = 'E', .t = 'T' }, .{ .op = .not_op, .s = 'T', .t = 'T' }, .{ .op = .or_op, .s = 'H', .t = 'T' }, .{ .op = .and_op, .s = 'T', .t = 'J' } }) |c| {
            buffer[len] = c;
            len += 1;
        }
    }
    return buffer[0..len];
}
fn validate(code: []const Instruction, run: bool) void {
    std.debug.assert(code.len <= 15);
    for (0..512) |mask| {
        var r = [_]bool{false} ** 26;
        for (0..9) |i| {
            r[i] = mask & (@as(usize, 1) << @as(u6, @intCast(i))) != 0;
        }
        const expected = r[3] and !(r[0] and r[1] and r[2]) and (!run or r[4] or r[7]);
        for (code) |c| {
            const x = r[c.s - 'A'];
            const y = r[c.t - 'A'];
            r[c.t - 'A'] = switch (c.op) {
                .not_op => !x,
                .and_op => x and y,
                .or_op => x or y,
            };
        }
        std.debug.assert(r['J' - 'A'] == expected);
    }
}
fn script(a: std.mem.Allocator, run: bool) ![]u8 {
    var buffer: [15]Instruction = undefined;
    const code = instructions(run, &buffer);
    validate(code, run);
    var text: std.ArrayList(u8) = .empty;
    errdefer text.deinit(a);
    for (code) |c| {
        try text.appendSlice(a, switch (c.op) {
            .not_op => "NOT",
            .and_op => "AND",
            .or_op => "OR",
        });
        try text.appendSlice(a, &.{ ' ', c.s, ' ', c.t, '\n' });
    }
    try text.appendSlice(a, if (run) "RUN\n" else "WALK\n");
    return text.toOwnedSlice(a);
}
fn solve(a: std.mem.Allocator, text: []const u8, part2: bool) !i64 {
    const p = try intcode.parse(a, text);
    defer a.free(p);
    const code = try script(a, part2);
    defer a.free(code);
    const inputs = try a.alloc(i64, code.len);
    defer a.free(inputs);
    for (code, inputs) |c, *v| {
        v.* = c;
    }
    const output = try intcode.execute(a, p, inputs);
    defer a.free(output);
    if (output.len == 0 or output[output.len - 1] <= 255) return error.NoHullDamage;
    return output[output.len - 1];
}
pub fn answer(a: std.mem.Allocator, text: []const u8, part2: bool) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try solve(a, text, part2)});
}
pub fn checks(a: std.mem.Allocator) !void {
    try intcode.selfTest(a);
    var buffer: [15]Instruction = undefined;
    validate(instructions(false, &buffer), false);
    validate(instructions(true, &buffer), true);
    std.debug.assert(try solve(a, "3,0,1001,0,256,0,4,0,99", false) == 334);
    std.debug.assert(try solve(a, "3,0,1001,0,256,0,4,0,99", true) == 334);
}
