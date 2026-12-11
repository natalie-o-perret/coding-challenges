const std = @import("std");
const c = @import("common.zig");
const Key = struct { pos: usize, time: i64, mask: u64 };
const Search = struct {
    a: c.Allocator,
    rates: []i64,
    distances: []i64,
    n: usize,
    states: std.AutoHashMap(Key, i64),
    scores: std.AutoHashMap(u64, i64),
    fn visit(self: *Search, pos: usize, time: i64, mask: u64, score: i64) anyerror!void {
        const key = Key{ .pos = pos, .time = time, .mask = mask };
        if (self.states.get(key)) |old| if (old >= score) return;
        try self.states.put(key, score);
        const best = try self.scores.getOrPut(mask);
        if (!best.found_existing) best.value_ptr.* = score else best.value_ptr.* = @max(best.value_ptr.*, score);
        for (0..self.n) |next| {
            const bit = @as(u64, 1) << @as(u6, @intCast(next));
            if (mask & bit != 0) continue;
            const remaining = time - self.distances[pos * self.n + next] - 1;
            if (remaining > 0) try self.visit(next, remaining, mask | bit, score + remaining * self.rates[next]);
        }
    }
};
fn code(s: []const u8) usize {
    return @as(usize, s[0] - 'A') * 26 + s[1] - 'A';
}
fn names(a: c.Allocator, s: []const u8) ![]usize {
    var result: std.ArrayList(usize) = .empty;
    var i: usize = 0;
    while (i + 1 < s.len) : (i += 1) if (std.ascii.isUpper(s[i]) and std.ascii.isUpper(s[i + 1])) {
        try result.append(a, code(s[i .. i + 2]));
        i += 1;
    };
    return result.toOwnedSlice(a);
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    const ls = try c.lines(a, source);
    var ids = [_]i64{-1} ** 676;
    for (ls, 0..) |line, i| {
        const ns = try names(a, line);
        if (ns.len < 2 or ids[ns[0]] != -1) return error.InvalidValve;
        ids[ns[0]] = @intCast(i);
    }
    const n = ls.len;
    const all_rates = try a.alloc(i64, n);
    const distance = try a.alloc(i64, n * n);
    @memset(distance, 1000000);
    for (ls, 0..) |line, i| {
        const ns = try names(a, line);
        const numbers = try c.ints(a, line);
        if (numbers.len != 1 or numbers[0] < 0) return error.InvalidFlow;
        all_rates[i] = numbers[0];
        distance[i * n + i] = 0;
        for (ns[1..]) |neighbour| {
            if (ids[neighbour] < 0) return error.UnknownValve;
            distance[i * n + @as(usize, @intCast(ids[neighbour]))] = 1;
        }
    }
    for (0..n) |k| for (0..n) |i| for (0..n) |j| {
        distance[i * n + j] = @min(distance[i * n + j], distance[i * n + k] + distance[k * n + j]);
    };
    var useful: std.ArrayList(usize) = .empty;
    for (all_rates, 0..) |rate, i| if (rate > 0) try useful.append(a, i);
    const m = useful.items.len;
    if (m > 63 or ids[0] < 0) return error.InvalidValveCount;
    const rates = try a.alloc(i64, m);
    const distances = try a.alloc(i64, (m + 1) * m);
    for (useful.items, 0..) |v, j| {
        rates[j] = all_rates[v];
        for (useful.items, 0..) |u, i| distances[i * m + j] = distance[u * n + v];
        distances[m * m + j] = distance[@as(usize, @intCast(ids[0])) * n + v];
    }
    var search = Search{ .a = a, .rates = rates, .distances = distances, .n = m, .states = std.AutoHashMap(Key, i64).init(a), .scores = std.AutoHashMap(u64, i64).init(a) };
    defer search.states.deinit();
    defer search.scores.deinit();
    try search.visit(m, if (part == 1) 30 else 26, 0, 0);
    var best: i64 = 0;
    if (part == 1) {
        var it = search.scores.valueIterator();
        while (it.next()) |v| best = @max(best, v.*);
    } else if (m <= 24) {
        const count = @as(usize, 1) << @as(u6, @intCast(m));
        const scores = try a.alloc(i64, count);
        @memset(scores, 0);
        var it = search.scores.iterator();
        while (it.next()) |entry| scores[@intCast(entry.key_ptr.*)] = entry.value_ptr.*;
        for (0..m) |i| for (0..count) |mask| {
            const bit = @as(usize, 1) << @as(u6, @intCast(i));
            if (mask & bit != 0) scores[mask] = @max(scores[mask], scores[mask ^ bit]);
        };
        for (0..count) |mask| best = @max(best, scores[mask] + scores[(count - 1) ^ mask]);
    } else {
        var left = search.scores.iterator();
        while (left.next()) |x| {
            var right = search.scores.iterator();
            while (right.next()) |y| if (x.key_ptr.* & y.key_ptr.* == 0) {
                best = @max(best, x.value_ptr.* + y.value_ptr.*);
            };
        }
    }
    return c.answer(a, best);
}
pub fn tests(a: c.Allocator) !void {
    const sample = "Valve AA has flow rate=0; tunnels lead to valves DD, II, BB\nValve BB has flow rate=13; tunnels lead to valves CC, AA\nValve CC has flow rate=2; tunnels lead to valves DD, BB\nValve DD has flow rate=20; tunnels lead to valves CC, AA, EE\nValve EE has flow rate=3; tunnels lead to valves FF, DD\nValve FF has flow rate=0; tunnels lead to valves EE, GG\nValve GG has flow rate=0; tunnels lead to valves FF, HH\nValve HH has flow rate=22; tunnel leads to valve GG\nValve II has flow rate=0; tunnels lead to valves AA, JJ\nValve JJ has flow rate=21; tunnel leads to valve II\n";
    try c.expect(a, @This(), sample, 1, "1651");
    try c.expect(a, @This(), sample, 2, "1707");
}
