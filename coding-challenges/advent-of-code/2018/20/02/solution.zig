const std = @import("std");
const Point = struct { x: i32, y: i32 };
const Edge = struct { from: Point, to: Point };
const Set = std.AutoHashMap(Point, void);
const Frame = struct { start: Set, ends: Set };
const directions = [_]Point{ .{ .x = 0, .y = -1 }, .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = -1, .y = 0 } };
fn unionInto(dest: *Set, src: Set) !void {
    var it = src.keyIterator();
    while (it.next()) |p| try dest.put(p.*, {});
}
fn solve(gpa: std.mem.Allocator, source: []const u8, threshold: usize) ![2]usize {
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    const a = arena.allocator();
    const text = std.mem.trim(u8, source, " \t\r\n");
    if (text.len < 2 or text[0] != '^' or text[text.len - 1] != '$') return error.MissingAnchors;
    var doors = std.AutoHashMap(Edge, void).init(a);
    var current = Set.init(a);
    try current.put(.{ .x = 0, .y = 0 }, {});
    var stack: std.ArrayList(Frame) = .empty;
    for (text[1 .. text.len - 1]) |c| {
        switch (c) {
            'N', 'E', 'S', 'W' => {
                const d = directions[std.mem.indexOfScalar(u8, "NESW", c).?];
                var next = Set.init(a);
                var it = current.keyIterator();
                while (it.next()) |p| {
                    const q = Point{ .x = p.x + d.x, .y = p.y + d.y };
                    try doors.put(.{ .from = p.*, .to = q }, {});
                    try doors.put(.{ .from = q, .to = p.* }, {});
                    try next.put(q, {});
                }
                current = next;
            },
            '(' => try stack.append(a, .{ .start = try current.clone(), .ends = Set.init(a) }),
            '|' => {
                if (stack.items.len == 0) return error.UnexpectedAlternative;
                const f = &stack.items[stack.items.len - 1];
                try unionInto(&f.ends, current);
                current = try f.start.clone();
            },
            ')' => {
                const f = stack.pop() orelse return error.UnexpectedClose;
                try unionInto(&current, f.ends);
            },
            else => return error.InvalidExpression,
        }
    }
    if (stack.items.len != 0) return error.UnclosedGroup;
    var distances = std.AutoHashMap(Point, usize).init(a);
    var queue: std.ArrayList(Point) = .empty;
    try distances.put(.{ .x = 0, .y = 0 }, 0);
    try queue.append(a, .{ .x = 0, .y = 0 });
    var i: usize = 0;
    var answer = [_]usize{ 0, 0 };
    while (i < queue.items.len) : (i += 1) {
        const p = queue.items[i];
        const dist = distances.get(p).?;
        answer[0] = @max(answer[0], dist);
        if (dist >= threshold) answer[1] += 1;
        for (directions) |d| {
            const q = Point{ .x = p.x + d.x, .y = p.y + d.y };
            if (doors.contains(.{ .from = p, .to = q }) and !distances.contains(q)) {
                try distances.put(q, dist + 1);
                try queue.append(a, q);
            }
        }
    }
    return answer;
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert((try solve(init.gpa, "^WNE$", 1000))[0] == 3);
    std.debug.assert((try solve(init.gpa, "^ENWWW(NEEE|SSE(EE|N))$", 1000))[0] == 10);
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "^N(E|W)N$", 2), &.{ 3, 4 }));
    std.debug.assert((try solve(init.gpa, "^N(E|)N$", 1000))[0] == 3);
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, "^(E|NNNN)SSSS$", 1000), &.{ 5, 0 }));
    var corridor = [_]u8{'E'} ** 1003;
    corridor[0] = '^';
    corridor[1002] = '$';
    std.debug.assert(std.mem.eql(usize, &try solve(init.gpa, &corridor, 1000), &.{ 1001, 2 }));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{(try solve(init.gpa, source, 1000))[1]});
}
