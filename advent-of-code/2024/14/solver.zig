const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, tree: bool, w: i64, h: i64) !i64 {
    var robots: std.ArrayList([4]i64) = .empty;
    defer robots.deinit(a);
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        if (!std.mem.startsWith(u8, line, "p=") or std.mem.indexOf(u8, line, " v=") == null) return error.InvalidRobot;
        var nums = std.mem.tokenizeAny(u8, line, "pv= ,");
        var r: [4]i64 = undefined;
        for (&r) |*v| {
            v.* = try std.fmt.parseInt(i64, nums.next() orelse return error.InvalidRobot, 10);
        }
        if (nums.next() != null) return error.InvalidRobot;
        r[0] = @mod(r[0], w);
        r[1] = @mod(r[1], h);
        r[2] = @mod(r[2], w);
        r[3] = @mod(r[3], h);
        try robots.append(a, r);
    }
    if (robots.items.len == 0) return error.InvalidRobot;
    if (tree) {
        // Maximise picture adjacency over the complete period, penalising overlapping robots.
        var g = w;
        var b = h;
        while (b != 0) {
            const rem = @mod(g, b);
            g = b;
            b = rem;
        }
        var best: i64 = 0;
        var best_score: i64 = std.math.minInt(i64);
        var best_unique: usize = 0;
        var t: i64 = 0;
        var occupied = std.AutoHashMap([2]i64, void).init(a);
        defer occupied.deinit();
        while (t < @divTrunc(w, g) * h) : (t += 1) {
            occupied.clearRetainingCapacity();
            for (robots.items) |r| try occupied.put(.{ @mod(r[0] + t * r[2], w), @mod(r[1] + t * r[3], h) }, {});
            var score: i64 = -4 * @as(i64, @intCast(robots.items.len - occupied.count()));
            var points = occupied.keyIterator();
            while (points.next()) |p| {
                if (occupied.contains(.{ p[0] + 1, p[1] })) score += 1;
                if (occupied.contains(.{ p[0], p[1] + 1 })) score += 1;
            }
            if (score > best_score or (score == best_score and occupied.count() > best_unique)) {
                best_score = score;
                best_unique = occupied.count();
                best = t;
            }
        }
        return best;
    }
    var q = [_]i64{ 0, 0, 0, 0 };
    for (robots.items) |r| {
        const x = @mod(r[0] + 100 * r[2], w);
        const y = @mod(r[1] + 100 * r[3], h);
        if (x != @divTrunc(w, 2) and y != @divTrunc(h, 2)) q[@as(usize, @intFromBool(x > @divTrunc(w, 2))) + 2 * @as(usize, @intFromBool(y > @divTrunc(h, 2)))] += 1;
    }
    return q[0] * q[1] * q[2] * q[3];
}
pub fn run(init: std.process.Init, tree: bool) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "p=0,0 v=1,0\np=15,0 v=-1,0", true, 101, 103) == 7);
    std.debug.assert(try solve(a, "p=0,0 v=0,0", false, 101, 103) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, tree, 101, 103)});
}
