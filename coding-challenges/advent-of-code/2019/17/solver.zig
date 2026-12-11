const std = @import("std");
const ic = @import("../intcode.zig");
const Point = struct { x: i64, y: i64 };
const Set = std.AutoHashMap(Point, void);
const directions = [_]Point{ .{ .x = 0, .y = -1 }, .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = -1, .y = 0 } };
fn add(p: Point, d: Point) Point {
    return .{ .x = p.x + d.x, .y = p.y + d.y };
}
fn same(a: Point, b: Point) bool {
    return a.x == b.x and a.y == b.y;
}
const Map = struct { scaffold: Set, start: Point, direction: usize };
fn parseMap(a: std.mem.Allocator, text: []const u8) !Map {
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, text, "\n"), '\n');
    var s = Set.init(a);
    var y: i64 = 0;
    var width: ?usize = null;
    var robots: usize = 0;
    var start: Point = undefined;
    var direction: usize = 0;
    while (lines.next()) |line| {
        if (line.len == 0 or (width != null and line.len != width.?)) return error.InvalidMapShape;
        width = line.len;
        for (line, 0..) |c, x| {
            if (std.mem.indexOfScalar(u8, ".#^>v<", c) == null) return error.InvalidMapTile;
            const p = Point{ .x = @intCast(x), .y = y };
            if (c != '.') try s.put(p, {});
            if (std.mem.indexOfScalar(u8, "^>v<", c)) |d| {
                start = p;
                direction = d;
                robots += 1;
            }
        }
        y += 1;
    }
    if (robots != 1) return error.ExpectedOneRobot;
    return .{ .scaffold = s, .start = start, .direction = direction };
}
fn camera(a: std.mem.Allocator, program: []const i64) !Map {
    const output = try ic.execute(a, program, &.{});
    const text = try a.alloc(u8, output.len);
    for (output, text) |v, *c| {
        if (v < 0 or v > 127) return error.InvalidCameraOutput;
        c.* = @intCast(v);
    }
    return parseMap(a, text);
}
fn alignment(s: Set) i64 {
    var total: i64 = 0;
    var it = s.keyIterator();
    while (it.next()) |p| {
        var cross = true;
        for (directions) |d| {
            if (!s.contains(add(p.*, d))) {
                cross = false;
                break;
            }
        }
        if (cross) total += p.x * p.y;
    }
    return total;
}
const Candidate = struct { text: []const u8, p: Point, d: usize, visited: Set };
const Movement = struct { main: [10]u8, length: usize, routines: [3][]const u8 };
fn apply(s: Set, p0: Point, d0: usize, visited: Set, text: []const u8) !?Candidate {
    var p = p0;
    var d = d0;
    var covered = try visited.clone();
    var tokens = std.mem.splitScalar(u8, text, ',');
    while (tokens.next()) |token| {
        if (std.mem.eql(u8, token, "L") or std.mem.eql(u8, token, "R")) {
            d = (d + @as(usize, if (std.mem.eql(u8, token, "R")) 1 else 3)) % 4;
            continue;
        }
        const count = std.fmt.parseInt(usize, token, 10) catch return null;
        if (count == 0) return null;
        for (0..count) |_| {
            p = add(p, directions[d]);
            if (!s.contains(p)) return null;
            try covered.put(p, {});
        }
    }
    return .{ .text = text, .p = p, .d = d, .visited = covered };
}
fn candidates(a: std.mem.Allocator, s: Set, p: Point, d: usize, visited: Set, text: []const u8) anyerror![]Candidate {
    var result: std.ArrayList(Candidate) = .empty;
    for ([_]usize{ 3, 1 }, 0..) |change, k| {
        const direction = (d + change) % 4;
        const delta = directions[direction];
        var q = p;
        var covered = try visited.clone();
        var count: usize = 0;
        while (s.contains(add(q, delta))) {
            q = add(q, delta);
            count += 1;
            try covered.put(q, {});
            const following = try std.fmt.allocPrint(a, "{s}{s}{s},{d}", .{ text, if (text.len == 0) "" else ",", if (k == 0) "L" else "R", count });
            if (following.len > 20) break;
            const turnable = s.contains(add(q, directions[(direction + 1) % 4])) or s.contains(add(q, directions[(direction + 3) % 4]));
            if (turnable or covered.count() == s.count()) {
                try result.append(a, .{ .text = following, .p = q, .d = direction, .visited = try covered.clone() });
                try result.appendSlice(a, try candidates(a, s, q, direction, covered, following));
            }
        }
    }
    return result.toOwnedSlice(a);
}
fn genericCandidates(a: std.mem.Allocator, s: Set, p: Point, d: usize, visited: Set, text: []const u8) anyerror![]Candidate {
    var tokens = std.mem.splitScalar(u8, text, ',');
    var last: []const u8 = "";
    var previous: []const u8 = "";
    while (tokens.next()) |token| {
        previous = last;
        last = token;
    }
    var actions: std.ArrayList(Candidate) = .empty;
    if (!std.mem.eql(u8, last, "R") and !(std.mem.eql(u8, last, "L") and std.mem.eql(u8, previous, "L")))
        try actions.append(a, .{ .text = "L", .p = p, .d = (d + 3) % 4, .visited = visited });
    if (!std.mem.eql(u8, last, "L") and !std.mem.eql(u8, last, "R"))
        try actions.append(a, .{ .text = "R", .p = p, .d = (d + 1) % 4, .visited = visited });
    if (text.len == 0 or std.mem.eql(u8, last, "L") or std.mem.eql(u8, last, "R")) {
        var q = p;
        var covered = try visited.clone();
        var count: usize = 0;
        while (s.contains(add(q, directions[d]))) {
            q = add(q, directions[d]);
            count += 1;
            try covered.put(q, {});
            try actions.append(a, .{ .text = try std.fmt.allocPrint(a, "{d}", .{count}), .p = q, .d = d, .visited = try covered.clone() });
        }
    }
    var result: std.ArrayList(Candidate) = .empty;
    for (actions.items) |action| {
        const following = try std.fmt.allocPrint(a, "{s}{s}{s}", .{ text, if (text.len == 0) "" else ",", action.text });
        if (following.len > 20) continue;
        var c = action;
        c.text = following;
        if (c.visited.count() == s.count()) return a.dupe(Candidate, &.{c});
        try result.append(a, c);
        const children = try genericCandidates(a, s, c.p, c.d, c.visited, following);
        for (children) |child| {
            if (child.visited.count() == s.count()) return a.dupe(Candidate, &.{child});
        }
        try result.appendSlice(a, children);
    }
    return result.toOwnedSlice(a);
}
fn less(_: void, a: Candidate, b: Candidate) bool {
    if (a.visited.count() != b.visited.count()) return a.visited.count() > b.visited.count();
    if (a.text.len != b.text.len) return a.text.len > b.text.len;
    return std.mem.order(u8, a.text, b.text) == .lt;
}
fn search(a: std.mem.Allocator, s: Set, p: Point, d: usize, visited: Set, routines: [3]?[]const u8, defined: usize, main: [10]u8, length: usize, generic: bool) anyerror!?Movement {
    if (visited.count() == s.count() and defined > 0) {
        var completed: [3][]const u8 = undefined;
        for (0..3) |i| completed[i] = (if (i < defined) routines[i] else routines[0]).?;
        return .{ .main = main, .length = length, .routines = completed };
    }
    if (length >= 10) return null;
    for (0..defined) |i| {
        if (try apply(s, p, d, visited, routines[i].?)) |c| {
            if (!same(c.p, p) or c.d != d or c.visited.count() != visited.count()) {
                var next = main;
                next[length] = @intCast(i);
                if (try search(a, s, c.p, c.d, c.visited, routines, defined, next, length + 1, generic)) |answer| return answer;
            }
        }
    }
    if (defined < 3) {
        const options = if (generic) try genericCandidates(a, s, p, d, visited, "") else try candidates(a, s, p, d, visited, "");
        std.mem.sort(Candidate, options, {}, less);
        for (options) |c| {
            var duplicate = false;
            for (0..defined) |i| {
                if (std.mem.eql(u8, c.text, routines[i].?)) {
                    duplicate = true;
                    break;
                }
            }
            if (duplicate or (same(c.p, p) and c.d == d and c.visited.count() == visited.count())) continue;
            var next_r = routines;
            next_r[defined] = c.text;
            var next_m = main;
            next_m[length] = @intCast(defined);
            if (try search(a, s, c.p, c.d, c.visited, next_r, defined + 1, next_m, length + 1, generic)) |answer| return answer;
        }
    }
    return null;
}
fn validate(a: std.mem.Allocator, s: Set, start: Point, d: usize, m: Movement) !void {
    if (m.length == 0 or m.length > 10) return error.InvalidMainRoutine;
    for (m.routines) |r| {
        if (r.len == 0 or r.len > 20) return error.InvalidMovementRoutine;
    }
    var visited = Set.init(a);
    try visited.put(start, {});
    var p = start;
    var direction = d;
    for (m.main[0..m.length]) |i| {
        if (i > 2) return error.InvalidMainRoutine;
        const c = (try apply(s, p, direction, visited, m.routines[i])) orelse return error.RouteLeftScaffold;
        p = c.p;
        direction = c.d;
        visited = c.visited;
    }
    if (visited.count() != s.count()) return error.RouteDoesNotCoverScaffold;
}
fn plan(a: std.mem.Allocator, s: Set, start: Point, d: usize) !Movement {
    var visited = Set.init(a);
    try visited.put(start, {});
    var possible = try search(a, s, start, d, visited, .{ null, null, null }, 0, [_]u8{0} ** 10, 0, false);
    if (possible == null) possible = try search(a, s, start, d, visited, .{ null, null, null }, 0, [_]u8{0} ** 10, 0, true);
    const result = possible orelse return error.NoCoveringRouteFitsMovementLimits;
    try validate(a, s, start, d, result);
    return result;
}
pub fn solve(allocator: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const program = try ic.parse(a, text);
    const map = try camera(a, program);
    if (part == 1) return std.fmt.allocPrint(allocator, "{d}", .{alignment(map.scaffold)});
    const m = try plan(a, map.scaffold, map.start, map.direction);
    var commands: std.ArrayList(u8) = .empty;
    for (m.main[0..m.length], 0..) |i, k| {
        if (k > 0) try commands.append(a, ',');
        try commands.append(a, 'A' + i);
    }
    try commands.append(a, '\n');
    for (m.routines) |r| {
        try commands.appendSlice(a, r);
        try commands.append(a, '\n');
    }
    try commands.appendSlice(a, "n\n");
    const inputs = try a.alloc(i64, commands.items.len);
    for (commands.items, inputs) |c, *n| n.* = c;
    program[0] = 2;
    const output = try ic.execute(a, program, inputs);
    if (output.len == 0 or output[output.len - 1] <= 255) return error.NoDustOutput;
    return std.fmt.allocPrint(allocator, "{d}", .{output[output.len - 1]});
}
pub fn selfTest(allocator: std.mem.Allocator) !void {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const sample = try parseMap(a, "..#..........\n..#..........\n#######...###\n#.#...#...#.#\n#############\n..#...#...#..\n..#####...^..\n");
    std.debug.assert(alignment(sample.scaffold) == 76);
    for ([_][]const u8{ "..#\n..#\n^##\n", "##^##\n#.#.#\n#####\n", "#\n#\n^\n", ".#.\n#^#\n" }) |text| {
        const map = try parseMap(a, text);
        try validate(a, map.scaffold, map.start, map.direction, try plan(a, map.scaffold, map.start, map.direction));
    }
    const straight = try parseMap(a, "#\n#\n^\n");
    try validate(a, straight.scaffold, straight.start, straight.direction, .{ .main = [_]u8{0} ** 10, .length = 1, .routines = .{ "2,L", "2,L", "2,L" } });
    var visited = Set.init(a);
    try visited.put(straight.start, {});
    const back = (try apply(straight.scaffold, straight.start, straight.direction, visited, "2,L,L,2")).?;
    std.debug.assert(same(back.p, straight.start));
}
