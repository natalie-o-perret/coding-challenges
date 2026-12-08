const std = @import("std");
const State = [6]i32;
const Node = struct { spent: i32, state: State };

fn order(_: void, a: Node, b: Node) std.math.Order {
    return std.math.order(a.spent, b.spent);
}

fn effects(state: State) State {
    var s = state;
    if (s[4] > 0) s[2] -= 3;
    if (s[5] > 0) s[1] += 101;
    for (3..6) |i| s[i] = @max(0, s[i] - 1);
    return s;
}

fn leastMana(allocator: std.mem.Allocator, boss: i32, damage: i32, hard: bool, hp: i32, mana: i32) !i32 {
    var queue = std.PriorityQueue(Node, void, order).initContext({});
    defer queue.deinit(allocator);
    var seen = std.AutoHashMap(State, i32).init(allocator);
    defer seen.deinit();
    try queue.push(allocator, .{ .spent = 0, .state = .{ hp, mana, boss, 0, 0, 0 } });
    while (queue.pop()) |node| {
        if (seen.get(node.state)) |previous| {
            if (previous <= node.spent) continue;
        }
        try seen.put(node.state, node.spent);
        if (node.state[2] <= 0) return node.spent;
        var player = node.state;
        if (hard) player[0] -= 1;
        if (player[0] <= 0) continue;
        const s = effects(player);
        if (s[2] <= 0) return node.spent;
        for ([_]i32{ 53, 73, 113, 173, 229 }, 0..) |cost, spell| {
            if (s[1] < cost or (spell == 2 and s[3] > 0) or (spell == 3 and s[4] > 0) or (spell == 4 and s[5] > 0)) continue;
            var next = s;
            next[1] -= cost;
            switch (spell) {
                0 => next[2] -= 4,
                1 => {
                    next[2] -= 2;
                    next[0] += 2;
                },
                2 => next[3] = 6,
                3 => next[4] = 6,
                4 => next[5] = 5,
                else => unreachable,
            }
            if (next[2] > 0) {
                next = effects(next);
                if (next[2] > 0) next[0] -= @max(1, damage - @as(i32, if (next[3] > 0) 7 else 0));
            }
            // Generated wins must compete with cheaper queued paths.
            if (next[0] > 0) try queue.push(allocator, .{ .spent = node.spent + cost, .state = next });
        }
    }
    return -1;
}

fn solve(allocator: std.mem.Allocator, source: []const u8, hard: bool) !i32 {
    var hp: i32 = -1;
    var damage: i32 = -1;
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        const colon = std.mem.indexOfScalar(u8, line, ':') orelse return error.InvalidStat;
        const key = std.mem.trim(u8, line[0..colon], &std.ascii.whitespace);
        const value = try std.fmt.parseInt(i32, std.mem.trim(u8, line[colon + 1 ..], &std.ascii.whitespace), 10);
        if (std.mem.eql(u8, key, "Hit Points")) {
            hp = value;
        } else if (std.mem.eql(u8, key, "Damage")) {
            damage = value;
        } else return error.InvalidStat;
    }
    if (hp <= 0 or damage < 0) return error.InvalidBoss;
    return leastMana(allocator, hp, damage, hard, 50, 500);
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(std.mem.eql(i32, &effects(.{ 10, 0, 9, 1, 1, 1 }), &.{ 10, 101, 6, 0, 0, 0 }));
    std.debug.assert(try leastMana(a, 13, 8, false, 10, 250) == 226);
    std.debug.assert(try leastMana(a, 14, 8, false, 10, 250) == 641);
    std.debug.assert(try leastMana(a, 4, 100, false, 1, 53) == 53);
    std.debug.assert(try leastMana(a, 1, 8, true, 1, 500) == -1);
    std.debug.assert(try solve(a, "Hit Points: 55\nDamage: 8\n", false) == 953);
    std.debug.assert(try solve(a, "Hit Points: 55\nDamage: 8\n", true) == 1289);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
