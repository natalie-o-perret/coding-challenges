const std = @import("std");
const c = @import("common.zig");
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    const ls = try c.lines(a, source);
    const blank = for (ls, 0..) |line, i| {
        if (line.len == 0) break i;
    } else return error.NoMoves;
    if (blank < 2) return error.NoStacks;
    const labels = try c.ints(a, ls[blank - 1]);
    const stacks = try a.alloc(std.ArrayList(u8), labels.len);
    @memset(stacks, .empty);
    var row = blank - 1;
    while (row > 0) {
        row -= 1;
        for (stacks, 0..) |*stack, i| {
            const col = i * 4 + 1;
            if (col < ls[row].len and ls[row][col] != ' ') {
                if (!std.ascii.isAlphabetic(ls[row][col])) return error.InvalidCrate;
                try stack.append(a, ls[row][col]);
            }
        }
    }
    for (ls[blank + 1 ..]) |line| {
        const ns = try c.ints(a, line);
        if (ns.len != 3 or ns[0] < 0 or ns[1] < 1 or ns[2] < 1 or ns[1] > stacks.len or ns[2] > stacks.len) return error.InvalidMove;
        const n: usize = @intCast(ns[0]);
        const from: usize = @intCast(ns[1] - 1);
        const to: usize = @intCast(ns[2] - 1);
        if (n > stacks[from].items.len) return error.NotEnoughCrates;
        if (from == to) continue;
        const start = stacks[from].items.len - n;
        if (part == 1) std.mem.reverse(u8, stacks[from].items[start..]);
        try stacks[to].appendSlice(a, stacks[from].items[start..]);
        stacks[from].shrinkRetainingCapacity(start);
    }
    const result = try a.alloc(u8, stacks.len);
    for (stacks, result) |stack, *ch| ch.* = if (stack.items.len > 0) stack.items[stack.items.len - 1] else return error.EmptyStack;
    return result;
}
pub fn tests(a: c.Allocator) !void {
    const sample = "    [D]    \n[N] [C]    \n[Z] [M] [P]\n 1   2   3 \n\nmove 1 from 2 to 1\nmove 3 from 1 to 3\nmove 2 from 2 to 1\nmove 1 from 1 to 2\n";
    try c.expect(a, @This(), sample, 1, "CMZ");
    try c.expect(a, @This(), sample, 2, "MCD");
}
