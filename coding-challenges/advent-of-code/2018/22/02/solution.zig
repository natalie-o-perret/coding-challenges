const std = @import("std");
const Point = struct { x: i32, y: i32 };
const State = struct { x: i32, y: i32, tool: i32 };
const Item = struct { p: State, time: usize };
fn compare(_: void, a: Item, b: Item) std.math.Order {
    return std.math.order(a.time, b.time);
}
const Queue = std.PriorityQueue(Item, void, compare);
const Cave = struct {
    cache: std.AutoHashMap(Point, i64),
    depth: i64,
    target: Point,
    fn erode(self: *Cave, x: i32, y: i32) anyerror!i64 {
        const p = Point{ .x = x, .y = y };
        if (self.cache.get(p)) |v| return v;
        const geo: i64 = if ((x == 0 and y == 0) or (x == self.target.x and y == self.target.y)) 0 else if (y == 0) @as(i64, x) * 16807 else if (x == 0) @as(i64, y) * 48271 else (try self.erode(x - 1, y)) * (try self.erode(x, y - 1));
        const v = @mod(geo + @mod(self.depth, 20183), 20183);
        try self.cache.put(p, v);
        return v;
    }
    fn region(self: *Cave, x: i32, y: i32) !i32 {
        return @intCast(@mod(try self.erode(x, y), 3));
    }
};
fn offer(a: std.mem.Allocator, queue: *Queue, dist: *std.AutoHashMap(State, usize), p: State, time: usize) !void {
    if (time < (dist.get(p) orelse std.math.maxInt(usize))) {
        try dist.put(p, time);
        try queue.push(a, .{ .p = p, .time = time });
    }
}
fn solve(gpa: std.mem.Allocator, source: []const u8, risk_only: bool) ![2]usize {
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    const a = arena.allocator();
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    const d = lines.next() orelse return error.InvalidCave;
    const t = lines.next() orelse return error.InvalidCave;
    if (lines.next() != null or !std.mem.startsWith(u8, d, "depth: ") or !std.mem.startsWith(u8, t, "target: ")) return error.InvalidCave;
    const depth = try std.fmt.parseInt(i64, d[7..], 10);
    var coords = std.mem.splitScalar(u8, t[8..], ',');
    const tx = try std.fmt.parseInt(i32, coords.next() orelse "", 10);
    const ty = try std.fmt.parseInt(i32, coords.next() orelse "", 10);
    if (coords.next() != null or depth < 0 or tx < 0 or ty < 0) return error.InvalidCave;
    var cave = Cave{ .cache = std.AutoHashMap(Point, i64).init(a), .depth = depth, .target = .{ .x = tx, .y = ty } };
    var risk: usize = 0;
    var y: i32 = 0;
    while (y <= ty) : (y += 1) {
        var x: i32 = 0;
        while (x <= tx) : (x += 1) {
            risk += @intCast(try cave.region(x, y));
        }
    }
    if (risk_only) return .{ risk, 0 };
    if (try cave.region(0, 0) == 1) return error.TorchForbidden;
    var dist = std.AutoHashMap(State, usize).init(a);
    var queue: Queue = .empty;
    try offer(a, &queue, &dist, .{ .x = 0, .y = 0, .tool = 1 }, 0);
    while (queue.pop()) |item| {
        const p = item.p;
        const time = item.time;
        if (dist.get(p).? != time) continue;
        if (p.x == tx and p.y == ty and p.tool == 1) return .{ risk, time };
        const other = 3 - (try cave.region(p.x, p.y)) - p.tool;
        try offer(a, &queue, &dist, .{ .x = p.x, .y = p.y, .tool = other }, time + 7);
        for ([_]Point{ .{ .x = p.x - 1, .y = p.y }, .{ .x = p.x + 1, .y = p.y }, .{ .x = p.x, .y = p.y - 1 }, .{ .x = p.x, .y = p.y + 1 } }) |n| {
            if (n.x >= 0 and n.y >= 0 and try cave.region(n.x, n.y) != p.tool) try offer(a, &queue, &dist, .{ .x = n.x, .y = n.y, .tool = p.tool }, time + 1);
        }
    }
    return error.UnreachableTarget;
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "depth: 510\ntarget: 10,10", false), &.{ 114, 45 }));
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "depth: 27\ntarget: 2,5", false), &.{ 11, 9 }));
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "depth: 0\ntarget: 0,0", false), &.{ 0, 0 }));
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "depth: 2\ntarget: 1,1", false), &.{ 6, 2 }));
    std.debug.assert((try solve(init.gpa, "depth: 1\ntarget: 0,0", true))[0] == 1);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{(try solve(init.gpa, source, false))[1]});
}
