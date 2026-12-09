const std = @import("std");
const State = struct { positions: [4]usize, keys: u32 };
const Node = struct { cost: usize, state: State };
const Move = struct { p: usize, key: u32, steps: usize };
const CacheKey = struct { p: usize, keys: u32 };
fn order(_: void, a: Node, b: Node) std.math.Order {
    return std.math.order(a.cost, b.cost);
}
fn reachable(a: std.mem.Allocator, grid: []const u8, w: usize, start: usize, held: u32) ![]Move {
    const seen = try a.alloc(bool, grid.len);
    defer a.free(seen);
    @memset(seen, false);
    seen[start] = true;
    var queue: std.ArrayList([2]usize) = .empty;
    defer queue.deinit(a);
    try queue.append(a, .{ start, 0 });
    var found: std.ArrayList(Move) = .empty;
    errdefer found.deinit(a);
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const node = queue.items[head];
        const x: @TypeOf(@as(isize, 0)) = @intCast(node[0] % w);
        const y: isize = @intCast(node[0] / w);
        for ([_][2]isize{ .{ x - 1, y }, .{ x + 1, y }, .{ x, y - 1 }, .{ x, y + 1 } }) |xy| {
            if (xy[0] < 0 or xy[1] < 0 or xy[0] >= w or xy[1] >= grid.len / w) continue;
            const p = @as(usize, @intCast(xy[1])) * w + @as(usize, @intCast(xy[0]));
            const c = grid[p];
            if (c == '#' or (c >= 'A' and c <= 'Z' and held & (@as(u32, 1) << @as(u5, @intCast(c - 'A'))) == 0) or seen[p]) continue;
            seen[p] = true;
            const key: u32 = if (c >= 'a' and c <= 'z') @as(u32, 1) << @as(u5, @intCast(c - 'a')) else 0;
            if (key != 0 and held & key == 0) {
                try found.append(a, .{ .p = p, .key = key, .steps = node[1] + 1 });
            } else {
                try queue.append(a, .{ p, node[1] + 1 });
            }
        }
    }
    return found.toOwnedSlice(a);
}
fn solve(a: std.mem.Allocator, text: []const u8, part2: bool) !usize {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, text, "\r\n "), '\n');
    var grid: std.ArrayList(u8) = .empty;
    defer grid.deinit(a);
    var w: usize = 0;
    var h: usize = 0;
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        if (h == 0) w = row.len;
        if (w == 0 or row.len != w) return error.InvalidMaze;
        for (row) |c| {
            if (c != '#' and c != '.' and c != '@' and !(c >= 'a' and c <= 'z') and !(c >= 'A' and c <= 'Z')) return error.InvalidCell;
        }
        try grid.appendSlice(a, row);
        h += 1;
    }
    var positions = [_]usize{0} ** 4;
    var robots: usize = 0;
    for (grid.items, 0..) |c, i| {
        if (c == '@') {
            if (robots == 4) return error.InvalidEntrances;
            positions[robots] = i;
            robots += 1;
        }
    }
    if (part2 and robots == 1) {
        const p = positions[0];
        const x = p % w;
        const y = p / w;
        if (x == 0 or x == w - 1 or y == 0 or y == h - 1) return error.CannotSplit;
        for (y - 1..y + 2) |ny| {
            for (x - 1..x + 2) |nx| {
                const c = grid.items[ny * w + nx];
                if (c != '.' and c != '@') return error.CannotSplit;
            }
        }
        for ([_]usize{ p, p - 1, p + 1, p - w, p + w }) |q| {
            grid.items[q] = '#';
        }
        positions = .{ p - w - 1, p - w + 1, p + w - 1, p + w + 1 };
        robots = 4;
    }
    if (robots != @as(usize, if (part2) 4 else 1)) return error.InvalidEntrances;
    var goal: u32 = 0;
    for (grid.items) |c| {
        if (c >= 'a' and c <= 'z') {
            const key = @as(u32, 1) << @as(u5, @intCast(c - 'a'));
            if (goal & key != 0) return error.DuplicateKey;
            goal |= key;
        }
    }
    var cache = std.AutoHashMap(CacheKey, []Move).init(a);
    defer {
        var it = cache.valueIterator();
        while (it.next()) |moves| {
            a.free(moves.*);
        }
        cache.deinit();
    }
    var best = std.AutoHashMap(State, usize).init(a);
    defer best.deinit();
    var queue = std.PriorityQueue(Node, void, order).initContext({});
    defer queue.deinit(a);
    const start = State{ .positions = positions, .keys = 0 };
    try best.put(start, 0);
    try queue.push(a, .{ .cost = 0, .state = start });
    while (queue.pop()) |node| {
        const state = node.state;
        if (best.get(state).? != node.cost) continue;
        if (state.keys == goal) return node.cost;
        for (0..robots) |r| {
            const key = CacheKey{ .p = state.positions[r], .keys = state.keys };
            const moves = cache.get(key) orelse blk: {
                const found = try reachable(a, grid.items, w, key.p, key.keys);
                try cache.put(key, found);
                break :blk found;
            };
            for (moves) |m| {
                var next = state;
                next.positions[r] = m.p;
                next.keys |= m.key;
                const cost = node.cost + m.steps;
                if (cost < (best.get(next) orelse std.math.maxInt(usize))) {
                    try best.put(next, cost);
                    try queue.push(a, .{ .cost = cost, .state = next });
                }
            }
        }
    }
    return error.UnreachableKeys;
}
pub fn answer(a: std.mem.Allocator, text: []const u8, part2: bool) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try solve(a, text, part2)});
}
pub fn checks(a: std.mem.Allocator) !void {
    std.debug.assert(try solve(a, "#########\n#b.A.@.a#\n#########", false) == 8);
    std.debug.assert(try solve(a, "#######\n#@.a.b#\n#######", false) == 4);
    std.debug.assert(try solve(a, "#######\n#a.#Cd#\n##...##\n##.@.##\n##...##\n#cB#Ab#\n#######", true) == 8);
    std.debug.assert(try solve(a, "###############\n#d.ABC.#.....a#\n######@#@######\n###############\n######@#@######\n#b.....#.....c#\n###############", true) == 24);
}
