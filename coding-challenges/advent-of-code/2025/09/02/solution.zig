const std = @import("std");
const Point = struct { x: i64, y: i64 };
const Cell = struct { x: usize, y: usize };

fn coordinate(s: []const u8) !i64 {
    if (s.len == 0) return error.InvalidCoordinate;
    for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidCoordinate;
    const v = try std.fmt.parseInt(i64, s, 10);
    if (v > 1_000_000_000) return error.CoordinateBound;
    return v;
}

fn axis(a: std.mem.Allocator, points: []const Point, comptime field: []const u8) ![]i64 {
    const sorted = try a.alloc(i64, points.len);
    for (points, sorted) |p, *v| v.* = @field(p, field);
    std.mem.sort(i64, sorted, {}, std.sort.asc(i64));
    var result: std.ArrayList(i64) = .empty;
    try result.append(a, sorted[0] - 1);
    for (sorted) |v| {
        const last = result.items[result.items.len - 1];
        if (v == last) continue;
        if (v > last + 1) try result.append(a, last + 1);
        try result.append(a, v);
    }
    try result.append(a, sorted[sorted.len - 1] + 1);
    return result.items;
}

fn solve(backing: std.mem.Allocator, source: []const u8) !i64 {
    var arena = std.heap.ArenaAllocator.init(backing);
    defer arena.deinit();
    const a = arena.allocator();
    var points: std.ArrayList(Point) = .empty;
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, " \t\r\n"), '\n');
    while (lines.next()) |raw| {
        var pair = std.mem.splitScalar(u8, std.mem.trimEnd(u8, raw, "\r"), ',');
        const x = try coordinate(pair.next() orelse return error.InvalidPoint);
        const y = try coordinate(pair.next() orelse return error.InvalidPoint);
        if (pair.next() != null) return error.InvalidPoint;
        for (points.items) |p| if (p.x == x and p.y == y) return error.DuplicatePoint;
        try points.append(a, .{ .x = x, .y = y });
        if (points.items.len > 2000) return error.PointCountBound;
    }
    const ps = points.items;
    const n = ps.len;
    if (n < 4) return error.InvalidPolygon;
    for (ps, 0..) |p, i| {
        const q = ps[(i + 1) % n];
        if (p.x != q.x and p.y != q.y) return error.NonorthogonalEdge;
        for (ps[0..i], 0..) |r, j| {
            const s = ps[(j + 1) % n];
            const l = @max(@min(p.x, q.x), @min(r.x, s.x));
            const right = @min(@max(p.x, q.x), @max(r.x, s.x));
            const top = @max(@min(p.y, q.y), @min(r.y, s.y));
            const bottom = @min(@max(p.y, q.y), @max(r.y, s.y));
            const adjacent = i == j + 1 or (j == 0 and i == n - 1);
            if (l <= right and top <= bottom and (!adjacent or l != right or top != bottom)) return error.SelfIntersection;
        }
    }
    const xs = try axis(a, ps, "x");
    const ys = try axis(a, ps, "y");
    const w = xs.len;
    const h = ys.len;
    if (w * h > 4_000_000) return error.GridBound;
    const cells = try a.alloc(Cell, n);
    for (ps, cells) |p, *c| c.* = .{ .x = std.mem.indexOfScalar(i64, xs, p.x).?, .y = std.mem.indexOfScalar(i64, ys, p.y).? };
    const grid = try a.alloc(u8, w * h);
    @memset(grid, 0);
    for (cells, 0..) |p, i| {
        const q = cells[(i + 1) % n];
        for (@min(p.y, q.y)..@max(p.y, q.y) + 1) |y| {
            for (@min(p.x, q.x)..@max(p.x, q.x) + 1) |x| grid[y * w + x] = 1;
        }
    }
    const crossings = try a.alloc(usize, n);
    for (0..h) |row| {
        var count: usize = 0;
        for (cells, 0..) |p, i| {
            const q = cells[(i + 1) % n];
            if (p.x == q.x and @min(p.y, q.y) <= row and row < @max(p.y, q.y)) {
                crossings[count] = p.x;
                count += 1;
            }
        }
        std.mem.sort(usize, crossings[0..count], {}, std.sort.asc(usize));
        if (count % 2 != 0) return error.OddScanlineCrossings;
        var i: usize = 0;
        while (i < count) : (i += 2) {
            for (crossings[i]..crossings[i + 1] + 1) |col| grid[row * w + col] = 1;
        }
    }
    const stride = w + 1;
    const prefix = try a.alloc(i64, (h + 1) * stride);
    @memset(prefix, 0);
    for (0..h) |y| {
        for (0..w) |x| prefix[(y + 1) * stride + x + 1] = @as(i64, @intFromBool(grid[y * w + x] == 0)) + prefix[y * stride + x + 1] + prefix[(y + 1) * stride + x] - prefix[y * stride + x];
    }
    var best: i64 = 0;
    for (ps, 0..) |p, i| {
        for (ps[0..i], 0..) |q, j| {
            const area = (@as(i64, @intCast(@abs(p.x - q.x))) + 1) * (@as(i64, @intCast(@abs(p.y - q.y))) + 1);
            if (area <= best) continue;
            const l = @min(cells[i].x, cells[j].x);
            const r = @max(cells[i].x, cells[j].x);
            const t = @min(cells[i].y, cells[j].y);
            const b = @max(cells[i].y, cells[j].y);
            if (prefix[(b + 1) * stride + r + 1] - prefix[t * stride + r + 1] - prefix[(b + 1) * stride + l] + prefix[t * stride + l] == 0) best = area;
        }
    }
    return best;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3") == 24);
    std.debug.assert(try solve(a, "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4") == 10);
    std.debug.assert(try solve(a, "0,0\n3,0\n3,3\n2,3\n2,1\n1,1\n1,3\n0,3") == 16);
    std.debug.assert(try solve(a, "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10") == 42);
    std.debug.assert(try solve(a, "0,0\n1000000000,0\n1000000000,1000000000\n0,1000000000") == 1000000002000000001);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .limited(1024 * 1024));
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
