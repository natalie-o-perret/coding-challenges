const std = @import("std");

fn shortestRoute(allocator: std.mem.Allocator, text: []const u8, return_home: bool) !usize {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var rows: std.ArrayList([]const u8) = .empty;
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, text, "\r\n"), '\n');
    var points: [10]?usize = @splat(null);
    var width: usize = 0;
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        if (rows.items.len == 0) width = row.len;
        if (width == 0 or row.len != width) return error.InvalidRectangle;
        const y = rows.items.len;
        for (row, 0..) |cell, x| {
            if (cell >= '0' and cell <= '9') {
                const index = cell - '0';
                if (points[index] != null) return error.DuplicateLocation;
                points[index] = y * width + x;
            } else if (cell != '#' and cell != '.') return error.InvalidCell;
        }
        try rows.append(a, row);
    }
    if (points[0] == null) return error.MissingStart;
    var locations: std.ArrayList(usize) = .empty;
    for (points) |point| {
        if (point) |p| try locations.append(a, p);
    }
    const n = locations.items.len;
    const height = rows.items.len;
    const infinity: usize = std.math.maxInt(usize);
    const distances = try a.alloc(usize, n * n);
    for (locations.items, 0..) |start, i| {
        const visited = try a.alloc(usize, width * height);
        @memset(visited, infinity);
        visited[start] = 0;
        var queue: std.ArrayList(usize) = .empty;
        try queue.append(a, start);
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) {
            const p = queue.items[head];
            const x: isize = @intCast(p % width);
            const y: isize = @intCast(p / width);
            for ([_][2]isize{ .{ -1, 0 }, .{ 1, 0 }, .{ 0, -1 }, .{ 0, 1 } }) |direction| {
                const nx = x + direction[0];
                const ny = y + direction[1];
                if (nx < 0 or ny < 0 or nx >= @as(isize, @intCast(width)) or ny >= @as(isize, @intCast(height))) continue;
                const ux: usize = @intCast(nx);
                const uy: usize = @intCast(ny);
                const next = uy * width + ux;
                if (rows.items[uy][ux] != '#' and visited[next] == infinity) {
                    visited[next] = visited[p] + 1;
                    try queue.append(a, next);
                }
            }
        }
        for (locations.items, 0..) |target, j| {
            if (visited[target] == infinity) return error.UnreachableLocation;
            distances[i * n + j] = visited[target];
        }
    }
    const full = @as(usize, 1) << @intCast(n);
    const dp = try a.alloc(usize, full * n);
    @memset(dp, infinity);
    dp[n] = 0;
    for (1..full) |mask| {
        for (0..n) |last| {
            if (dp[mask * n + last] == infinity) continue;
            for (0..n) |target| {
                const bit = @as(usize, 1) << @intCast(target);
                if (mask & bit == 0) {
                    const next = (mask | bit) * n + target;
                    dp[next] = @min(dp[next], dp[mask * n + last] + distances[last * n + target]);
                }
            }
        }
    }
    var best = infinity;
    for (0..n) |last| {
        if (dp[(full - 1) * n + last] == infinity) continue;
        best = @min(best, dp[(full - 1) * n + last] + if (return_home) distances[last * n] else 0);
    }
    return best;
}

pub fn main(init: std.process.Init) !void {
    const sample = "###########\n#0.1.....2#\n#.#######.#\n#4.......3#\n###########";
    std.debug.assert(try shortestRoute(init.gpa, sample, false) == 14);
    std.debug.assert(try shortestRoute(init.gpa, sample, true) == 20);
    std.debug.assert(try shortestRoute(init.gpa, "0.2", false) == 2);
    std.debug.assert(try shortestRoute(init.gpa, "0", true) == 0);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    std.debug.print("Zig: {d}\n", .{try shortestRoute(init.gpa, text, false)});
}
