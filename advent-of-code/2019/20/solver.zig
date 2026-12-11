const std = @import("std");
const Allocator = std.mem.Allocator;
const Entry = struct { position: usize, outer: bool };
const Maze = struct { grid: []u8, width: usize, positions: []usize, mates: []usize, inner: []bool };

fn neighbours(p: usize, w: usize, length: usize) [4]?usize {
    return .{ if (p % w > 0) p - 1 else null, if (p % w + 1 < w) p + 1 else null, if (p >= w) p - w else null, if (p + w < length) p + w else null };
}

fn parse(a: Allocator, text: []const u8) !Maze {
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, text, "\r\n"), '\n');
    var rows: std.ArrayList([]const u8) = .empty;
    var width: usize = 0;
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        for (row) |c| if (c != ' ' and c != '#' and c != '.' and !std.ascii.isUpper(c)) return error.InvalidMaze;
        width = @max(width, row.len);
        try rows.append(a, row);
    }
    width += 2;
    const height = rows.items.len + 2;
    const grid = try a.alloc(u8, width * height);
    @memset(grid, ' ');
    for (rows.items, 0..) |row, y| @memcpy(grid[(y + 1) * width + 1 ..][0..row.len], row);
    const exterior = try a.alloc(bool, grid.len);
    @memset(exterior, false);
    exterior[0] = true;
    var queue: std.ArrayList(usize) = .empty;
    try queue.append(a, 0);
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        for (neighbours(queue.items[head], width, grid.len)) |maybe| if (maybe) |p| {
            if (grid[p] == ' ' and !exterior[p]) {
                exterior[p] = true;
                try queue.append(a, p);
            }
        };
    }
    var groups = std.AutoHashMap([2]u8, std.ArrayList(Entry)).init(a);
    const used = try a.alloc(bool, grid.len);
    @memset(used, false);
    for (grid, 0..) |c, p| {
        if (c != '.') continue;
        const x: isize = @intCast(p % width);
        const y: isize = @intCast(p / width);
        for ([_][2]isize{ .{ 1, 0 }, .{ -1, 0 }, .{ 0, 1 }, .{ 0, -1 } }) |delta| {
            const dx = delta[0];
            const dy = delta[1];
            const ax = x + dx;
            const ay = y + dy;
            const bx = x + 2 * dx;
            const by = y + 2 * dy;
            if (ax < 0 or bx < 0 or ay < 0 or by < 0 or ax >= width or bx >= width or ay >= height or by >= height) continue;
            const first = @as(usize, @intCast(ay)) * width + @as(usize, @intCast(ax));
            const second = @as(usize, @intCast(by)) * width + @as(usize, @intCast(bx));
            if (!std.ascii.isUpper(grid[first]) or !std.ascii.isUpper(grid[second])) continue;
            const label: [2]u8 = if (dx + dy > 0) .{ grid[first], grid[second] } else .{ grid[second], grid[first] };
            const nx = x + 3 * dx;
            const ny = y + 3 * dy;
            const outer = nx < 0 or ny < 0 or nx >= width or ny >= height or exterior[@as(usize, @intCast(ny)) * width + @as(usize, @intCast(nx))];
            const group = try groups.getOrPut(label);
            if (!group.found_existing) group.value_ptr.* = .empty;
            try group.value_ptr.append(a, .{ .position = p, .outer = outer });
            used[first] = true;
            used[second] = true;
        }
    }
    for (grid, 0..) |c, p| if (std.ascii.isUpper(c) and !used[p]) return error.UnattachedPortalLabel;
    const aa = groups.get(.{ 'A', 'A' }) orelse return error.MissingEntrance;
    const zz = groups.get(.{ 'Z', 'Z' }) orelse return error.MissingExit;
    if (aa.items.len != 1 or zz.items.len != 1 or !aa.items[0].outer or !zz.items[0].outer) return error.InvalidTerminalPortal;
    var positions: std.ArrayList(usize) = .empty;
    var mates: std.ArrayList(usize) = .empty;
    var inner: std.ArrayList(bool) = .empty;
    try positions.appendSlice(a, &.{ aa.items[0].position, zz.items[0].position });
    try mates.appendSlice(a, &.{ 0, 1 });
    try inner.appendSlice(a, &.{ false, false });
    var iterator = groups.iterator();
    while (iterator.next()) |group| {
        const label = group.key_ptr.*;
        if (std.mem.eql(u8, &label, "AA") or std.mem.eql(u8, &label, "ZZ")) continue;
        const entries = group.value_ptr.items;
        if (entries.len != 2 or entries[0].outer == entries[1].outer) return error.InvalidPortalPair;
        const index = positions.items.len;
        for (entries) |entry| {
            try positions.append(a, entry.position);
            try inner.append(a, !entry.outer);
        }
        try mates.appendSlice(a, &.{ index + 1, index });
    }
    var seen = std.AutoHashMap(usize, void).init(a);
    for (positions.items) |p| {
        const entry = try seen.getOrPut(p);
        if (entry.found_existing) return error.OverlappingPortalEntrances;
    }
    return .{ .grid = grid, .width = width, .positions = try positions.toOwnedSlice(a), .mates = try mates.toOwnedSlice(a), .inner = try inner.toOwnedSlice(a) };
}

const Matrix = struct {
    n: usize,
    values: []i64,
    fn init(a: Allocator, n: usize) !Matrix {
        const values = try a.alloc(i64, n * n);
        @memset(values, -1);
        for (0..n) |i| values[i * n + i] = 0;
        return .{ .n = n, .values = values };
    }
    fn get(d: Matrix, i: usize, j: usize) i64 {
        return d.values[i * d.n + j];
    }
    fn improve(d: Matrix, i: usize, j: usize, value: i64) bool {
        const target = &d.values[i * d.n + j];
        if (value >= 0 and (target.* < 0 or value < target.*)) {
            target.* = value;
            return true;
        }
        return false;
    }
    fn close(d: Matrix) void {
        for (0..d.n) |k| for (0..d.n) |i| for (0..d.n) |j| {
            if (d.get(i, k) >= 0 and d.get(k, j) >= 0) _ = d.improve(i, j, d.get(i, k) + d.get(k, j));
        };
    }
};

fn corridors(a: Allocator, maze: Maze, positive: bool) !Matrix {
    const result = try Matrix.init(a, maze.positions.len);
    for (maze.positions, 0..) |start, i| {
        if (positive and i < 2) continue;
        const distances = try a.alloc(i64, maze.grid.len);
        @memset(distances, -1);
        distances[start] = 0;
        var queue: std.ArrayList(usize) = .empty;
        try queue.append(a, start);
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) {
            const p = queue.items[head];
            if (p != start and std.mem.indexOfScalar(usize, maze.positions, p) != null) continue;
            for (neighbours(p, maze.width, maze.grid.len)) |maybe| if (maybe) |q| {
                if (maze.grid[q] == '.' and distances[q] < 0 and !(positive and (q == maze.positions[0] or q == maze.positions[1]))) {
                    distances[q] = distances[p] + 1;
                    try queue.append(a, q);
                }
            };
        }
        for (maze.positions, 0..) |p, j| _ = result.improve(i, j, distances[p]);
    }
    return result;
}

fn recursive(root: Matrix, positive: Matrix, mates: []const usize, inner: []const bool) i64 {
    for (2..mates.len) |i| if (!inner[i]) {
        for (0..mates.len) |j| if (i != j) {
            root.values[i * root.n + j] = -1;
            root.values[j * root.n + i] = -1;
        };
    };
    // Balanced excursions reach a fixed point without a nesting-depth bound.
    while (true) {
        positive.close();
        var changed = false;
        for (2..mates.len) |i| if (inner[i]) {
            for (2..mates.len) |j| {
                const distance = positive.get(mates[i], j);
                if (!inner[j] and distance >= 0) changed = positive.improve(i, mates[j], distance + 2) or changed;
            }
        };
        if (!changed) break;
    }
    for (2..mates.len) |i| if (inner[i]) {
        for (2..mates.len) |j| {
            const distance = positive.get(mates[i], j);
            if (!inner[j] and distance >= 0) _ = root.improve(i, mates[j], distance + 2);
        }
    };
    root.close();
    return root.get(0, 1);
}

pub fn answer(allocator: Allocator, text: []const u8, part2: bool) !i64 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const maze = try parse(a, text);
    const root = try corridors(a, maze, false);
    if (part2) return recursive(root, try corridors(a, maze, true), maze.mates, maze.inner);
    for (2..maze.mates.len) |i| _ = root.improve(i, maze.mates[i], 1);
    root.close();
    return root.get(0, 1);
}

pub const sample = "         A\n         A\n  #######.#########\n  #######.........#\n  #######.#######.#\n  #######.#######.#\n  #######.#######.#\n  #####  B    ###.#\nBC...##  C    ###.#\n  ##.##       ###.#\n  ##...DE  F  ###.#\n  #####    G  ###.#\n  #########.#####.#\nDE..#######...###.#\n  #.#########.###.#\nFG..#########.....#\n  ###########.#####\n             Z\n             Z";

pub fn checks(allocator: Allocator) !void {
    std.debug.assert(try answer(allocator, sample, false) == 23);
    std.debug.assert(try answer(allocator, sample, true) == 26);
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const root = try Matrix.init(a, 10);
    for ([_][2]usize{ .{ 0, 2 }, .{ 3, 4 }, .{ 5, 7 }, .{ 6, 9 }, .{ 8, 1 } }) |edge| {
        _ = root.improve(edge[0], edge[1], 1);
        _ = root.improve(edge[1], edge[0], 1);
    }
    const positive = try Matrix.init(a, 10);
    for (2..10) |i| for (2..10) |j| {
        _ = positive.improve(i, j, root.get(i, j));
    };
    std.debug.assert(recursive(root, positive, &.{ 0, 1, 3, 2, 5, 4, 7, 6, 9, 8 }, &.{ false, false, true, false, true, false, true, false, true, false }) == 9);
    const blocked = try Matrix.init(a, 4);
    _ = blocked.improve(0, 2, 1);
    _ = blocked.improve(2, 1, 1);
    std.debug.assert(recursive(blocked, try Matrix.init(a, 4), &.{ 0, 1, 3, 2 }, &.{ false, false, false, true }) == -1);
}
