const std = @import("std");
const Particle = [9]i128;
fn parse(a: std.mem.Allocator, source: []const u8) ![]Particle {
    var particles: std.ArrayList(Particle) = .empty;
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        var fields = std.mem.splitSequence(u8, std.mem.trim(u8, line, " \t"), ", ");
        var particle: Particle = undefined;
        for ([3][]const u8{ "p=<", "v=<", "a=<" }, 0..) |label, i| {
            const field = std.mem.trim(u8, fields.next() orelse return error.InvalidParticle, " \t");
            if (!std.mem.startsWith(u8, field, label) or !std.mem.endsWith(u8, field, ">")) return error.InvalidParticle;
            var values = std.mem.splitScalar(u8, field[label.len .. field.len - 1], ',');
            for (0..3) |axis| {
                const n = try std.fmt.parseInt(i64, std.mem.trim(u8, values.next() orelse return error.InvalidVector, " \t"), 10);
                particle[3 * i + axis] = n;
            }
            if (values.next() != null) return error.InvalidVector;
        }
        if (fields.next() != null) return error.InvalidParticle;
        try particles.append(a, particle);
    }
    if (particles.items.len == 0) return error.NoParticles;
    return particles.toOwnedSlice(a);
}
fn key(p: Particle) [3]i128 {
    var result = [3]i128{ 0, 0, 0 };
    for (0..3) |axis| {
        const x = p[axis];
        const v = p[axis + 3];
        const a = p[axis + 6];
        const n = if (a != 0) a else if (v != 0) v else x;
        const s: i128 = if (n < 0) -1 else if (n > 0) 1 else 0;
        result[0] += s * a;
        result[1] += s * (a + 2 * v);
        result[2] += s * 2 * x;
    }
    return result;
}
fn less(left: [3]i128, right: [3]i128) bool {
    for (left, right) |l, r| if (l != r) return l < r;
    return false;
}
pub fn closest(allocator: std.mem.Allocator, source: []const u8) !usize {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const particles = try parse(arena.allocator(), source);
    var best: usize = 0;
    for (particles, 0..) |p, i| if (less(key(p), key(particles[best]))) {
        best = i;
    };
    return best;
}
const Times = struct { all: bool = false, count: usize = 0, values: [2]i128 = .{ 0, 0 } };
fn multiply(a: i128, b: i128) !i128 {
    const result = @mulWithOverflow(a, b);
    if (result[1] != 0) return error.DiscriminantOverflow;
    return result[0];
}
fn roots(a: i128, b: i128, c: i128) !Times {
    var result: Times = .{};
    if (a == 0) {
        if (b == 0) {
            result.all = c == 0;
        } else if (@rem(-c, b) == 0 and @divTrunc(-c, b) >= 0) {
            result.count = 1;
            result.values[0] = @divTrunc(-c, b);
        }
        return result;
    }
    const difference = @subWithOverflow(try multiply(b, b), try multiply(4, try multiply(a, c)));
    if (difference[1] != 0) return error.DiscriminantOverflow;
    const d = difference[0];
    if (d < 0) return result;
    var low: i128 = 0;
    var high: i128 = @as(i128, 1) << 64;
    while (high - low > 1) {
        const mid = @divTrunc(low + high, 2);
        if (mid <= @divTrunc(d, mid)) {
            low = mid;
        } else {
            high = mid;
        }
    }
    if (low * low != d) return result;
    for ([2]i128{ -b - low, -b + low }) |n| if (@rem(n, 2 * a) == 0 and @divTrunc(n, 2 * a) >= 0) {
        const t = @divTrunc(n, 2 * a);
        if (result.count == 0 or result.values[0] != t) {
            result.values[result.count] = t;
            result.count += 1;
        }
    };
    return result;
}
pub fn survivors(allocator: std.mem.Allocator, source: []const u8) !usize {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const particles = try parse(a, source);
    const Event = struct { time: i128, i: usize, j: usize };
    var events: std.ArrayList(Event) = .empty;
    for (particles, 0..) |left, i| for (particles[0..i], 0..) |right, j| {
        var times: Times = .{ .all = true };
        for (0..3) |axis| {
            const p = left[axis] - right[axis];
            const v = left[axis + 3] - right[axis + 3];
            const acc = left[axis + 6] - right[axis + 6];
            const t = try roots(acc, acc + 2 * v, 2 * p);
            if (t.all) continue;
            if (times.all) {
                times = t;
                continue;
            }
            var intersection: Times = .{};
            for (times.values[0..times.count]) |value| for (t.values[0..t.count]) |other| if (value == other) {
                intersection.values[intersection.count] = value;
                intersection.count += 1;
            };
            times = intersection;
        }
        if (times.all) {
            times.count = 1;
            times.values[0] = 0;
        }
        for (times.values[0..times.count]) |time| try events.append(a, .{ .time = time, .i = i, .j = j });
    };
    std.mem.sort(Event, events.items, {}, struct {
        fn order(_: void, l: Event, r: Event) bool {
            return l.time < r.time;
        }
    }.order);
    const alive = try a.alloc(bool, particles.len);
    @memset(alive, true);
    var removed: std.ArrayList(usize) = .empty;
    var index: usize = 0;
    while (index < events.items.len) {
        removed.clearRetainingCapacity();
        const time = events.items[index].time;
        while (index < events.items.len and events.items[index].time == time) : (index += 1) {
            const e = events.items[index];
            if (alive[e.i] and alive[e.j]) {
                try removed.append(a, e.i);
                try removed.append(a, e.j);
            }
        }
        for (removed.items) |i| alive[i] = false;
    }
    var answer: usize = 0;
    for (alive) |value| if (value) {
        answer += 1;
    };
    return answer;
}
