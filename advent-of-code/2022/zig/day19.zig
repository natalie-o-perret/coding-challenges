const std = @import("std");
const c = @import("common.zig");
const Key = struct { time: i64, bots: [3]i64, stock: [3]i64 };
const Factory = struct {
    costs: [4][3]i64,
    cap: [3]i64,
    memo: std.AutoHashMap(Key, i64),
    fn search(self: *Factory, time: i64, bots: [3]i64, resources: [3]i64) anyerror!i64 {
        if (time <= 1) return 0;
        var stock = resources;
        for (0..3) |i| stock[i] = @min(stock[i], @max(0, self.cap[i] * time - bots[i] * (time - 1)));
        const key = Key{ .time = time, .bots = bots, .stock = stock };
        if (self.memo.get(key)) |value| return value;
        var best: i64 = 0;
        var reverse: usize = 4;
        while (reverse > 0) {
            reverse -= 1;
            const robot = reverse;
            if (robot < 3 and bots[robot] >= self.cap[robot]) continue;
            var wait: i64 = 0;
            var possible = true;
            for (0..3) |i| if (self.costs[robot][i] > stock[i]) {
                if (bots[i] == 0) {
                    possible = false;
                    break;
                }
                wait = @max(wait, @divTrunc(self.costs[robot][i] - stock[i] + bots[i] - 1, bots[i]));
            };
            const remaining = time - wait - 1;
            if (!possible or remaining <= 0) continue;
            const produced = if (robot == 3) remaining else 0;
            if (produced + @divTrunc(remaining * (remaining - 1), 2) <= best) continue;
            var next_bots = bots;
            if (robot < 3) next_bots[robot] += 1;
            var next_stock = stock;
            for (0..3) |i| next_stock[i] += bots[i] * (wait + 1) - self.costs[robot][i];
            best = @max(best, produced + try self.search(remaining, next_bots, next_stock));
        }
        try self.memo.put(key, best);
        return best;
    }
};
pub fn geodes(a: c.Allocator, ns: []const i64, time: i64) !i64 {
    _ = a;
    if (ns.len != 7 or time < 0) return error.InvalidBlueprint;
    for (ns) |n| if (n < 0) return error.InvalidBlueprint;
    var factory = Factory{ .costs = .{ .{ ns[1], 0, 0 }, .{ ns[2], 0, 0 }, .{ ns[3], ns[4], 0 }, .{ ns[5], 0, ns[6] } }, .cap = .{ 0, 0, 0 }, .memo = std.AutoHashMap(Key, i64).init(std.heap.page_allocator) };
    defer factory.memo.deinit();
    for (factory.costs) |cost| for (0..3) |i| {
        factory.cap[i] = @max(factory.cap[i], cost[i]);
    };
    return factory.search(time, .{ 1, 0, 0 }, .{ 0, 0, 0 });
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var total: i64 = if (part == 1) 0 else 1;
    const ls = try c.lines(a, source);
    for (ls[0..if (part == 1) ls.len else @min(ls.len, 3)]) |line| {
        const ns = try c.ints(a, line);
        const value = try geodes(a, ns, if (part == 1) 24 else 32);
        if (part == 1) total += ns[0] * value else total *= value;
    }
    return c.answer(a, total);
}
pub fn tests(a: c.Allocator) !void {
    const first = [_]i64{ 1, 4, 2, 3, 14, 2, 7 };
    std.debug.assert(try geodes(a, &first, 24) == 9);
    std.debug.assert(try geodes(a, &.{ 1, 1, 1, 1, 1, 1, 1 }, 7) == 1);
    std.debug.assert(try geodes(a, &.{ 1, 0, 0, 0, 0, 0, 0 }, 5) == 10);
}
