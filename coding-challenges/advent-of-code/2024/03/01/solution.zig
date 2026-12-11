const std = @import("std");

fn operand(source: []const u8, pos: *usize) ?i128 {
    const start = pos.*;
    while (pos.* < source.len and std.ascii.isDigit(source[pos.*])) {
        pos.* += 1;
        if (pos.* - start > 3) return null;
    }
    if (pos.* == start) return null;
    return std.fmt.parseInt(i128, source[start..pos.*], 10) catch null;
}
pub fn solve(_: std.mem.Allocator, source: []const u8, part2: bool) !i128 {
    var i: usize = 0;
    var enabled = true;
    var total: i128 = 0;
    while (i < source.len) : (i += 1) {
        if (std.mem.startsWith(u8, source[i..], "do()")) {
            enabled = true;
            i += 3;
            continue;
        }
        if (std.mem.startsWith(u8, source[i..], "don't()")) {
            enabled = false;
            i += 6;
            continue;
        }
        if (!std.mem.startsWith(u8, source[i..], "mul(")) continue;
        var j = i + 4;
        const x = operand(source, &j) orelse continue;
        if (j >= source.len or source[j] != ',') continue;
        j += 1;
        const y = operand(source, &j) orelse continue;
        if (j >= source.len or source[j] != ')') continue;
        if (enabled or !part2) total += x * y;
        i = j;
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", false) == 47);
    std.debug.assert(try solve(a, "mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", true) == 27);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
