const std = @import("std");
const c = @import("common.zig");
const Sensor = struct { x: i64, y: i64, radius: i64 };
const Interval = struct { lo: i64, hi: i64 };
fn less(_: void, x: Interval, y: Interval) bool {
    return x.lo < y.lo;
}
fn intervals(sensors: []const Sensor, out: []Interval, y: i64, bound: ?i64) []Interval {
    var n: usize = 0;
    for (sensors) |s| {
        const dy: i64 = @intCast(@abs(s.y - y));
        if (dy > s.radius) continue;
        const reach = s.radius - dy;
        const lo = if (bound != null) @max(0, s.x - reach) else s.x - reach;
        const hi = if (bound) |b| @min(b, s.x + reach) else s.x + reach;
        if (lo <= hi) {
            out[n] = .{ .lo = lo, .hi = hi };
            n += 1;
        }
    }
    std.mem.sort(Interval, out[0..n], {}, less);
    return out[0..n];
}
pub fn locate(a: c.Allocator, source: []const u8, part: u8, row: i64, bound: i64) !i64 {
    if (bound < 0) return error.InvalidBound;
    var sensors: std.ArrayList(Sensor) = .empty;
    var beacons = std.AutoHashMap(c.Point, void).init(a);
    for (try c.lines(a, source)) |line| {
        const ns = try c.ints(a, line);
        if (ns.len != 4) return error.InvalidSensor;
        const radius: i64 = @intCast(@abs(ns[0] - ns[2]) + @abs(ns[1] - ns[3]));
        try sensors.append(a, .{ .x = ns[0], .y = ns[1], .radius = radius });
        try beacons.put(.{ .x = ns[2], .y = ns[3] }, {});
    }
    const buffer = try a.alloc(Interval, sensors.items.len);
    if (part == 1) {
        const ranges = intervals(sensors.items, buffer, row, null);
        var total: i64 = 0;
        var end: ?i64 = null;
        for (ranges) |r| {
            const lo = if (end) |e| @max(e + 1, r.lo) else r.lo;
            if (lo <= r.hi) total += r.hi - lo + 1;
            end = @max(end orelse r.hi, r.hi);
        }
        var it = beacons.keyIterator();
        while (it.next()) |p| if (p.y == row) {
            for (ranges) |r| if (r.lo <= p.x and p.x <= r.hi) {
                total -= 1;
                break;
            };
        };
        return total;
    }
    var found: ?c.Point = null;
    var y: i64 = 0;
    while (y <= bound) : (y += 1) {
        const ranges = intervals(sensors.items, buffer, y, bound);
        var x: i64 = 0;
        for (ranges) |r| {
            if (r.lo > x) {
                if (r.lo - x != 1 or found != null) return error.NonUniqueBeacon;
                found = .{ .x = x, .y = y };
            }
            x = @max(x, r.hi + 1);
        }
        if (x <= bound) {
            if (x != bound or found != null) return error.NonUniqueBeacon;
            found = .{ .x = x, .y = y };
        }
    }
    const p = found orelse return error.NoBeacon;
    return p.x * 4000000 + p.y;
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    return c.answer(a, try locate(a, source, part, 2000000, 4000000));
}
pub fn tests(a: c.Allocator) !void {
    const sample = "Sensor at x=2, y=18: closest beacon is at x=-2, y=15\nSensor at x=9, y=16: closest beacon is at x=10, y=16\nSensor at x=13, y=2: closest beacon is at x=15, y=3\nSensor at x=12, y=14: closest beacon is at x=10, y=16\nSensor at x=10, y=20: closest beacon is at x=10, y=16\nSensor at x=14, y=17: closest beacon is at x=10, y=16\nSensor at x=8, y=7: closest beacon is at x=2, y=10\nSensor at x=2, y=0: closest beacon is at x=2, y=10\nSensor at x=0, y=11: closest beacon is at x=2, y=10\nSensor at x=20, y=14: closest beacon is at x=25, y=17\nSensor at x=17, y=20: closest beacon is at x=21, y=22\nSensor at x=16, y=7: closest beacon is at x=15, y=3\nSensor at x=14, y=3: closest beacon is at x=15, y=3\nSensor at x=20, y=1: closest beacon is at x=15, y=3\n";
    std.debug.assert(try locate(a, sample, 1, 10, 20) == 26);
    std.debug.assert(try locate(a, sample, 2, 10, 20) == 56000011);
}
