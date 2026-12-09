const std = @import("std");
const Node = struct { x: u32, y: u32, size: u64, used: u64 };
const State = struct { used: []const u64, hole: usize, goal: usize, d: usize };
fn number(s: []const u8, suffix: u8) !u64 {
    if (s.len < 2 or s[s.len - 1] != suffix) return error.InvalidNode;
    return std.fmt.parseInt(u64, s[0 .. s.len - 1], 10);
}
fn key(a: std.mem.Allocator, used: []const u64, goal: usize) ![]const u8 {
    const words = try a.alloc(u64, used.len + 1);
    words[0] = @intCast(goal);
    @memcpy(words[1..], used);
    return std.mem.sliceAsBytes(words);
}
fn solve(parent: std.mem.Allocator, source: []const u8, transfer: bool) !usize {
    var arena = std.heap.ArenaAllocator.init(parent);
    defer arena.deinit();
    const a = arena.allocator();
    var nodes: std.ArrayList(Node) = .empty;
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len == 0 or std.mem.startsWith(u8, line, "root@") or std.mem.startsWith(u8, line, "Filesystem")) continue;
        var t = std.mem.tokenizeAny(u8, line, " \t");
        const name = t.next() orelse return error.InvalidNode;
        const prefix = "/dev/grid/node-x";
        if (!std.mem.startsWith(u8, name, prefix)) return error.InvalidNode;
        var xy = std.mem.splitSequence(u8, name[prefix.len..], "-y");
        const x = try std.fmt.parseInt(u32, xy.next() orelse return error.InvalidNode, 10);
        const y = try std.fmt.parseInt(u32, xy.next() orelse return error.InvalidNode, 10);
        if (xy.next() != null) return error.InvalidNode;
        const size = try number(t.next() orelse return error.InvalidNode, 'T');
        const used = try number(t.next() orelse return error.InvalidNode, 'T');
        const avail = try number(t.next() orelse return error.InvalidNode, 'T');
        const percent = try number(t.next() orelse return error.InvalidNode, '%');
        if (t.next() != null or size == 0 or used > size or avail != size - used or percent > 100) return error.InvalidCapacity;
        for (nodes.items) |v| if (v.x == x and v.y == y) return error.DuplicateNode;
        try nodes.append(a, .{ .x = x, .y = y, .size = size, .used = used });
    }
    const n = nodes.items.len;
    var target: ?usize = null;
    var goal: ?usize = null;
    var floor: u64 = std.math.maxInt(u64);
    const initial = try a.alloc(u64, n);
    for (nodes.items, 0..) |v, i| {
        initial[i] = v.used;
        floor = @min(floor, v.size);
        if (v.x == 0 and v.y == 0) target = i;
        if (v.y == 0 and (goal == null or v.x > nodes.items[goal.?].x)) goal = i;
    }
    const origin = target orelse return error.MissingOrigin;
    const g = goal.?;
    if (!transfer) {
        var count: usize = 0;
        for (nodes.items, 0..) |v, i| {
            for (nodes.items, 0..) |w, j| {
                if (i != j and v.used > 0 and v.used <= w.size - w.used) count += 1;
            }
        }
        return count;
    }
    if (initial[g] == 0) return error.EmptyGoal;
    const adj = try a.alloc([]const usize, n);
    for (nodes.items, 0..) |v, i| {
        var neighbours: std.ArrayList(usize) = .empty;
        for (nodes.items, 0..) |w, j| {
            const dx = @as(u64, @max(v.x, w.x)) - @min(v.x, w.x);
            const dy = @as(u64, @max(v.y, w.y)) - @min(v.y, w.y);
            if (dx + dy == 1) try neighbours.append(a, j);
        }
        adj[i] = neighbours.items;
    }
    const open = try a.alloc(bool, n);
    var positive: std.ArrayList(u64) = .empty;
    var empty: std.ArrayList(usize) = .empty;
    var max_size: u64 = 0;
    for (nodes.items, 0..) |v, i| {
        open[i] = v.used <= floor;
        if (v.used == 0) try empty.append(a, i);
        if (open[i]) {
            max_size = @max(max_size, v.size);
            if (v.used > 0) try positive.append(a, v.used);
        }
    }
    std.mem.sort(u64, positive.items, {}, std.sort.asc(u64));
    var fast = empty.items.len == 1 and open[g] and open[origin] and positive.items.len > 0;
    if (fast and positive.items.len >= 2 and positive.items[0] <= max_size - positive.items[1]) fast = false;
    if (fast) {
        for (nodes.items, 0..) |w, i| {
            if (!open[i]) {
                if (w.used <= max_size or w.size - w.used >= positive.items[0]) fast = false;
                for (adj[i]) |j| {
                    if (!open[j] and w.used <= nodes.items[j].size - nodes.items[j].used) fast = false;
                }
            }
        }
    }
    var q: std.ArrayList(State) = .empty;
    var seen_slide = std.AutoHashMap([2]usize, void).init(a);
    var seen_full = std.StringHashMap(void).init(a);
    const hole = if (fast) empty.items[0] else 0;
    try q.append(a, .{ .used = initial, .hole = hole, .goal = g, .d = 0 });
    if (fast) {
        try seen_slide.put(.{ hole, g }, {});
    } else {
        try seen_full.put(try key(a, initial, g), {});
    }
    var head: usize = 0;
    while (head < q.items.len) : (head += 1) {
        const s = q.items[head];
        if (s.goal == origin) return s.d;
        if (fast) {
            for (adj[s.hole]) |i| {
                if (open[i]) {
                    const gg = if (i == s.goal) s.hole else s.goal;
                    const entry = try seen_slide.getOrPut(.{ i, gg });
                    if (!entry.found_existing) try q.append(a, .{ .used = &.{}, .hole = i, .goal = gg, .d = s.d + 1 });
                }
            }
        } else {
            for (s.used, 0..) |u, i| {
                if (u == 0) continue;
                for (adj[i]) |j| {
                    if (u > nodes.items[j].size - s.used[j]) continue;
                    const moved = try a.dupe(u64, s.used);
                    moved[j] += u;
                    moved[i] = 0;
                    const gg = if (i == s.goal) j else s.goal;
                    const entry = try seen_full.getOrPut(try key(a, moved, gg));
                    if (!entry.found_existing) try q.append(a, .{ .used = moved, .hole = 0, .goal = gg, .d = s.d + 1 });
                }
            }
        }
    }
    return error.GoalCannotReachOrigin;
}
pub fn main(init: std.process.Init) !void {
    const sample = "/dev/grid/node-x0-y0 10T 0T 10T 0%\n/dev/grid/node-x1-y0 10T 6T 4T 60%";
    std.debug.assert(try solve(init.gpa, sample, false) == 1);
    std.debug.assert(try solve(init.gpa, sample, true) == 1);
    std.debug.assert(try solve(init.gpa, "/dev/grid/node-x0-y0 10T 3T 7T 30%\n/dev/grid/node-x1-y0 10T 6T 4T 60%", true) == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input, false)});
}
