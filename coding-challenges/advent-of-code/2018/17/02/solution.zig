const std = @import("std");
const Point = struct { x: i32, y: i32 };
const Set = std.AutoHashMap(Point, void);
const Water = struct {
    clay: Set,
    flow: Set,
    settled: Set,
    ymax: i32,
    fn fill(self: *Water, x: i32, y: i32) anyerror!bool {
        if (y > self.ymax) return false;
        const p = Point{ .x = x, .y = y };
        if (self.clay.contains(p) or self.settled.contains(p)) return true;
        try self.flow.put(p, {});
        if (!try self.fill(x, y + 1)) return false;
        const left = try self.scan(x, y, -1);
        const right = try self.scan(x, y, 1);
        if (left.closed and right.closed) {
            var n = left.x;
            while (n <= right.x) : (n += 1) try self.settled.put(.{ .x = n, .y = y }, {});
            return true;
        }
        return false;
    }
    fn scan(self: *Water, x: i32, y: i32, direction: i32) anyerror!struct { x: i32, closed: bool } {
        var n = x;
        while (true) {
            if (self.clay.contains(.{ .x = n + direction, .y = y })) return .{ .x = n, .closed = true };
            n += direction;
            try self.flow.put(.{ .x = n, .y = y }, {});
            if (!try self.fill(n, y + 1)) return .{ .x = n, .closed = false };
        }
    }
};
fn solve(gpa: std.mem.Allocator, source: []const u8) ![2]usize {
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    const a = arena.allocator();
    var water = Water{ .clay = Set.init(a), .flow = Set.init(a), .settled = Set.init(a), .ymax = 0 };
    var ymin: i32 = std.math.maxInt(i32);
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        var halves = std.mem.splitSequence(u8, line, ", ");
        const first = halves.next() orelse return error.InvalidVein;
        const second = halves.next() orelse return error.InvalidVein;
        if (halves.next() != null or first.len < 3 or second.len < 6 or first[1] != '=' or second[1] != '=' or !((first[0] == 'x' and second[0] == 'y') or (first[0] == 'y' and second[0] == 'x'))) return error.InvalidVein;
        const fixed = try std.fmt.parseInt(i32, first[2..], 10);
        var range = std.mem.splitSequence(u8, second[2..], "..");
        const lo = try std.fmt.parseInt(i32, range.next() orelse "", 10);
        const hi = try std.fmt.parseInt(i32, range.next() orelse "", 10);
        if (range.next() != null or fixed < 0 or lo < 0 or lo > hi) return error.InvalidVein;
        var n = lo;
        while (n <= hi) : (n += 1) {
            const p = if (first[0] == 'x') Point{ .x = fixed, .y = n } else Point{ .x = n, .y = fixed };
            try water.clay.put(p, {});
            ymin = @min(ymin, p.y);
            water.ymax = @max(water.ymax, p.y);
        }
    }
    if (water.clay.count() == 0) return error.InvalidVein;
    _ = try water.fill(500, 0);
    var answer = [_]usize{ 0, 0 };
    var flow = water.flow.keyIterator();
    while (flow.next()) |p| {
        if (p.y >= ymin and p.y <= water.ymax) answer[0] += 1;
    }
    var settled = water.settled.keyIterator();
    while (settled.next()) |p| {
        if (p.y >= ymin and p.y <= water.ymax) answer[1] += 1;
    }
    return answer;
}
pub fn main(init: std.process.Init) !void {
    const sample = "x=495, y=2..7\ny=7, x=495..501\nx=501, y=3..7\nx=498, y=2..4\nx=506, y=1..2\nx=498, y=10..13\nx=504, y=10..13\ny=13, x=498..504";
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, sample), &.{ 57, 29 }));
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "y=2, x=499..501"), &.{ 2, 0 }));
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "x=499, y=1..3\nx=501, y=1..3\ny=3, x=499..501"), &.{ 8, 2 }));
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "x=498, y=1..2\nx=501, y=1..3\ny=3, x=500..501"), &.{ 4, 0 }));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{(try solve(init.gpa, source))[1]});
}
