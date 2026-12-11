const std = @import("std");

const Edge = struct { start: usize, finish: usize, distance: u64 };

fn walk(distances: []const ?u64, size: usize, current: usize, visited: []bool, remaining: usize) ?u64 {
    if (remaining == 0) return 0;
    var best: ?u64 = null;
    for (0..size) |next| {
        if (visited[next]) continue;
        const distance = distances[current * size + next] orelse continue;
        visited[next] = true;
        const rest = walk(distances, size, next, visited, remaining - 1);
        visited[next] = false;
        if (rest) |value| {
            const total = distance + value;
            best = if (best) |previous| @min(previous, total) else total;
        }
    }
    return best;
}

fn shortestRoute(allocator: std.mem.Allocator, source: []const u8) !u64 {
    var cities = std.StringHashMap(usize).init(allocator);
    defer cities.deinit();
    var edges: std.ArrayList(Edge) = .empty;
    defer edges.deinit(allocator);
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |line| {
        var fields = std.mem.tokenizeAny(u8, line, " \t\r");
        const start = fields.next() orelse return error.InvalidRoute;
        if (!std.mem.eql(u8, fields.next() orelse return error.InvalidRoute, "to")) return error.InvalidRoute;
        const finish = fields.next() orelse return error.InvalidRoute;
        if (!std.mem.eql(u8, fields.next() orelse return error.InvalidRoute, "=")) return error.InvalidRoute;
        const distance = try std.fmt.parseInt(u64, fields.next() orelse return error.InvalidRoute, 10);
        if (fields.next() != null) return error.InvalidRoute;
        const start_entry = try cities.getOrPut(start);
        if (!start_entry.found_existing) start_entry.value_ptr.* = cities.count() - 1;
        const start_id = start_entry.value_ptr.*;
        const finish_entry = try cities.getOrPut(finish);
        if (!finish_entry.found_existing) finish_entry.value_ptr.* = cities.count() - 1;
        try edges.append(allocator, .{ .start = start_id, .finish = finish_entry.value_ptr.*, .distance = distance });
    }
    const size = cities.count();
    if (size == 0) return error.NoRoute;
    const distances = try allocator.alloc(?u64, size * size);
    defer allocator.free(distances);
    @memset(distances, null);
    for (edges.items) |edge| {
        distances[edge.start * size + edge.finish] = edge.distance;
        distances[edge.finish * size + edge.start] = edge.distance;
    }
    const visited = try allocator.alloc(bool, size);
    defer allocator.free(visited);
    @memset(visited, false);
    var best: ?u64 = null;
    for (0..size) |start| {
        visited[start] = true;
        const distance = walk(distances, size, start, visited, size - 1);
        visited[start] = false;
        if (distance) |value| best = if (best) |previous| @min(previous, value) else value;
    }
    return best orelse error.NoRoute;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    std.debug.assert(try shortestRoute(allocator, "London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141") == 605);
    std.debug.assert(try shortestRoute(allocator, "A to B = 1\nA to C = 1\nB to C = 9") == 2);
    std.debug.assert(try shortestRoute(allocator, "A to B = 0\nB to C = 5") == 5);
    std.debug.assert(try shortestRoute(allocator, "A to B = 0") == 0);
    for ([_][]const u8{ "", "A to B = 1\nC to D = 2", "A to B = -1", "A B 1" }) |invalid| {
        std.debug.assert(if (shortestRoute(allocator, invalid)) |_| false else |_| true);
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .limited(1024 * 1024));
    defer allocator.free(input);
    const answer = try shortestRoute(allocator, input);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{answer});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
