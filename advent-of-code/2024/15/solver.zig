const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, wide: bool) !u64 {
    const clean = try std.mem.replaceOwned(u8, a, source, "\r\n", "\n");
    defer a.free(clean);
    const split = std.mem.indexOf(u8, clean, "\n\n") orelse return error.InvalidWarehouse;
    const grid = clean[0..split];
    const moves = clean[split + 2 ..];
    const raw_width = std.mem.indexOfScalar(u8, grid, '\n') orelse return error.InvalidWarehouse;
    const scale: usize = if (wide) 2 else 1;
    const width = raw_width * scale;
    const height = std.mem.count(u8, grid, "\n") + 1;
    const walls = try a.alloc(bool, width * height);
    defer a.free(walls);
    @memset(walls, false);
    const boxes = try a.alloc(bool, width * height);
    defer a.free(boxes);
    @memset(boxes, false);
    var player: usize = 0;
    var players: usize = 0;
    var rows = std.mem.splitScalar(u8, grid, '\n');
    var y: usize = 0;
    while (rows.next()) |row| : (y += 1) {
        if (row.len != raw_width or raw_width == 0) return error.InvalidWarehouse;
        for (row, 0..) |c, x| {
            const p = y * width + x * scale;
            if ((x == 0 or y == 0 or x + 1 == raw_width or y + 1 == height) and c != '#') return error.InvalidWarehouse;
            switch (c) {
                '#' => @memset(walls[p..][0..scale], true),
                'O' => boxes[p] = true,
                '@' => {
                    player = p;
                    players += 1;
                },
                '.' => {},
                else => return error.InvalidWarehouse,
            }
        }
    }
    if (players != 1) return error.InvalidWarehouse;
    const moving = try a.alloc(bool, boxes.len);
    defer a.free(moving);
    var todo: std.ArrayList(usize) = .empty;
    defer todo.deinit(a);
    var selected: std.ArrayList(usize) = .empty;
    defer selected.deinit(a);
    for (moves) |c| {
        if (std.ascii.isWhitespace(c)) continue;
        const delta: isize = switch (c) {
            '<' => -1,
            '>' => 1,
            '^' => -@as(isize, @intCast(width)),
            'v' => @intCast(width),
            else => return error.InvalidMove,
        };
        const target: usize = @intCast(@as(isize, @intCast(player)) + delta);
        @memset(moving, false);
        todo.clearRetainingCapacity();
        selected.clearRetainingCapacity();
        try todo.append(a, target);
        var blocked = false;
        while (todo.pop()) |p| {
            if (walls[p]) {
                blocked = true;
                break;
            }
            const b = if (boxes[p]) p else if (wide and p % width > 0 and boxes[p - 1]) p - 1 else continue;
            if (moving[b]) continue;
            moving[b] = true;
            try selected.append(a, b);
            for (0..scale) |i| {
                const dest: usize = @intCast(@as(isize, @intCast(b + i)) + delta);
                if (dest < b or dest >= b + scale) try todo.append(a, dest);
            }
        }
        if (!blocked) {
            for (selected.items) |b| {
                boxes[b] = false;
            }
            for (selected.items) |b| {
                boxes[@intCast(@as(isize, @intCast(b)) + delta)] = true;
            }
            player = target;
        }
    }
    var total: u64 = 0;
    for (boxes, 0..) |v, p| {
        if (v) {
            total += @intCast(100 * (p / width) + p % width);
        }
    }
    return total;
}
pub fn run(init: std.process.Init, wide: bool) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "#####\n#@O.#\n#####\n\n>", false) == 103);
    std.debug.assert(try solve(a, "#####\n#@O.#\n#####\n\n>>", true) == 105);
    std.debug.assert(try solve(a, "#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^", true) == 204);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, wide)});
}
