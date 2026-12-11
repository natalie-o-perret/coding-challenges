const std = @import("std");
const Node = struct { state: usize, score: u64 };
fn order(_: void, a: Node, b: Node) std.math.Order {
    return std.math.order(a.score, b.score);
}
fn distances(a: std.mem.Allocator, grid: []const u8, w: usize, seed: usize, reverse: bool) ![]u64 {
    const dist = try a.alloc(u64, grid.len * 4);
    @memset(dist, std.math.maxInt(u64));
    errdefer a.free(dist);
    var queue = std.PriorityQueue(Node, void, order).initContext({});
    defer queue.deinit(a);
    for (0..if (reverse) @as(usize, 4) else 1) |d| {
        dist[seed * 4 + d] = 0;
        try queue.push(a, .{ .state = seed * 4 + d, .score = 0 });
    }
    while (queue.pop()) |node| {
        if (dist[node.state] != node.score) continue;
        const p = node.state / 4;
        const d = node.state % 4;
        var next = [_]usize{ p * 4 + (d + 1) % 4, p * 4 + (d + 3) % 4, node.state };
        const delta = [_]isize{ 1, @intCast(w), -1, -@as(isize, @intCast(w)) };
        const q = @as(isize, @intCast(p)) + delta[d] * @as(isize, if (reverse) -1 else 1);
        const valid = q >= 0 and q < @as(isize, @intCast(grid.len)) and ((d % 2 == 1) or @divTrunc(q, @as(isize, @intCast(w))) == @as(isize, @intCast(p / w)));
        if (valid) next[2] = @as(usize, @intCast(q)) * 4 + d;
        for (next, 0..) |s, i| {
            if ((i == 2 and !valid) or grid[s / 4] == '#') continue;
            const score = node.score + @as(u64, if (i == 2) 1 else 1000);
            if (score < dist[s]) {
                dist[s] = score;
                try queue.push(a, .{ .state = s, .score = score });
            }
        }
    }
    return dist;
}
pub fn solve(a: std.mem.Allocator, source: []const u8, tiles: bool) !u64 {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    var grid: std.ArrayList(u8) = .empty;
    defer grid.deinit(a);
    var width: usize = 0;
    var start: ?usize = null;
    var end: ?usize = null;
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        if (width == 0) width = row.len;
        if (width == 0 or row.len != width) return error.InvalidMaze;
        for (row, 0..) |c, x| {
            if (std.mem.indexOfScalar(u8, "#.SE", c) == null) return error.InvalidMaze;
            if (c == 'S') {
                if (start != null) return error.InvalidMaze;
                start = grid.items.len + x;
            }
            if (c == 'E') {
                if (end != null) return error.InvalidMaze;
                end = grid.items.len + x;
            }
        }
        try grid.appendSlice(a, row);
    }
    const forward = try distances(a, grid.items, width, start orelse return error.InvalidMaze, false);
    defer a.free(forward);
    const finish = end orelse return error.InvalidMaze;
    const best = std.mem.min(u64, forward[finish * 4 ..][0..4]);
    if (best == std.math.maxInt(u64)) return error.NoRoute;
    if (!tiles) return best;
    const backward = try distances(a, grid.items, width, finish, true);
    defer a.free(backward);
    var total: u64 = 0;
    for (0..grid.items.len) |p| {
        for (0..4) |d| {
            const s = 4 * p + d;
            if (forward[s] <= best and backward[s] <= best and forward[s] + backward[s] == best) {
                total += 1;
                break;
            }
        }
    }
    return total;
}
pub fn run(init: std.process.Init, tiles: bool) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "#####\n#S.E#\n#####", false) == 2);
    std.debug.assert(try solve(a, "#####\n#E.S#\n#####", false) == 2002);
    std.debug.assert(try solve(a, "#######\n#.....#\n#S#.#E#\n#.....#\n#######", true) == 12);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, tiles)});
}
