const std = @import("std");
const Edge = struct { distance: u128, i: usize, j: usize };

fn less(_: void, a: Edge, b: Edge) bool {
    if (a.distance != b.distance) return a.distance < b.distance;
    return if (a.i == b.i) a.j < b.j else a.i < b.i;
}

fn root(parent: []usize, index: usize) usize {
    var i = index;
    while (parent[i] != i) {
        parent[i] = parent[parent[i]];
        i = parent[i];
    }
    return i;
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !i64 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var points: std.ArrayList([3]i64) = .empty;
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        var fields = std.mem.splitScalar(u8, line, ',');
        var point: [3]i64 = undefined;
        for (&point) |*x| {
            const s = fields.next() orelse return error.InvalidCoordinates;
            const digits = if (std.mem.startsWith(u8, s, "-")) s[1..] else s;
            if (digits.len == 0) return error.InvalidCoordinates;
            for (digits) |c| if (!std.ascii.isDigit(c)) return error.InvalidCoordinates;
            x.* = try std.fmt.parseInt(i64, s, 10);
            if (x.* < -1000000000 or x.* > 1000000000) return error.CoordinateBound;
        }
        if (fields.next() != null) return error.InvalidCoordinates;
        try points.append(a, point);
        if (points.items.len > 3000) return error.TooManyBoxes;
    }
    const n = points.items.len;
    // shortcut: quadratic edge storage, replace all-pairs sorting above 3000 boxes
    if (n < 2) return error.TooFewBoxes;
    var edges: std.ArrayList(Edge) = .empty;
    for (points.items, 0..) |p, i| for (i + 1..n) |j| {
        var distance: u128 = 0;
        for (0..3) |k| {
            const d = @as(i128, p[k]) - points.items[j][k];
            distance += @intCast(d * d);
        }
        try edges.append(a, .{ .distance = distance, .i = i, .j = j });
    };
    std.mem.sort(Edge, edges.items, {}, less);
    const parent = try a.alloc(usize, n);
    const sizes = try a.alloc(usize, n);
    for (parent, 0..) |*p, i| p.* = i;
    @memset(sizes, 1);
    var remaining = n;
    for (edges.items) |e| {
        var x = root(parent, e.i);
        var y = root(parent, e.j);
        if (x != y) {
            if (sizes[x] < sizes[y]) std.mem.swap(usize, &x, &y);
            parent[y] = x;
            sizes[x] += sizes[y];
            remaining -= 1;
            if (remaining == 1) return points.items[e.i][0] * points.items[e.j][0];
        }
    }
    return error.NoJoiningEdge;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, "1,0,0\n4,100,100\n8,0,0\n12,100,100\n") == 4);
    std.debug.assert(try solve(init.gpa, "1,0,0\n2,0,0\n4,0,0\n8,0,0\n") == 32);
    std.debug.assert(try solve(init.gpa, "1,0,0\n3,0,0\n5,0,0\n7,0,0\n") == 35);
    std.debug.assert(try solve(init.gpa, "-1000000000,0,0\n1000000000,0,0\n") == -1000000000000000000);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(16 * 1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input)});
}
