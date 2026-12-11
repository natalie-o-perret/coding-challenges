const std = @import("std");
fn natural(s: []const u8) !i128 {
    if (s.len == 0) return error.InvalidInteger;
    for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidInteger;
    return std.fmt.parseInt(i128, s, 10);
}
fn gcd(aa: i128, bb: i128) i128 {
    var a = aa;
    var b = bb;
    while (b != 0) {
        const r = @mod(a, b);
        a = b;
        b = r;
    }
    return a;
}
fn inverse(a: i128, m: i128) !i128 {
    var r = a;
    var s = m;
    var x: i128 = 1;
    var y: i128 = 0;
    while (s != 0) {
        const q = @divTrunc(r, s);
        const rr = @mod(r, s);
        r = s;
        s = rr;
        const xx = try std.math.sub(i128, x, try std.math.mul(i128, q, y));
        x = y;
        y = xx;
    }
    if (r != 1) return error.NoInverse;
    return @mod(x, m);
}
pub fn solve(_: std.mem.Allocator, source: []const u8, part: u8) !i128 {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    const time = try natural(std.mem.trimEnd(u8, lines.next() orelse return error.InvalidSchedule, "\r"));
    const schedule = std.mem.trimEnd(u8, lines.next() orelse return error.InvalidSchedule, "\r");
    if (lines.next() != null) return error.InvalidSchedule;
    var buses = std.mem.splitScalar(u8, schedule, ',');
    var offset: i128 = 0;
    var t: i128 = 0;
    var period: i128 = 1;
    var best_wait: ?i128 = null;
    var best_bus: i128 = 0;
    while (buses.next()) |s| : (offset += 1) {
        if (std.mem.eql(u8, s, "x")) continue;
        const bus = try natural(s);
        if (bus <= 0) return error.InvalidBus;
        const wait = @mod(-time, bus);
        if (best_wait == null or wait < best_wait.? or (wait == best_wait.? and bus < best_bus)) {
            best_wait = wait;
            best_bus = bus;
        }
        if (part == 1) continue;
        const g = gcd(period, bus);
        const delta = try std.math.sub(i128, -offset, t);
        if (@mod(delta, g) != 0) return error.InconsistentSchedule;
        const m = @divTrunc(bus, g);
        const step = if (m == 1) 0 else @mod(try std.math.mul(i128, @mod(@divTrunc(delta, g), m), try inverse(@mod(@divTrunc(period, g), m), m)), m);
        t = try std.math.add(i128, t, try std.math.mul(i128, period, step));
        period = try std.math.mul(i128, period, m);
        t = @mod(t, period);
    }
    const wait = best_wait orelse return error.NoBuses;
    if (part == 1) return std.math.mul(i128, wait, best_bus);
    return t;
}
pub fn check(a: std.mem.Allocator) !void {
    const s = "939\n7,13,x,x,59,x,31,19";
    std.debug.assert(try solve(a, s, 1) == 295);
    std.debug.assert(try solve(a, s, 2) == 1068781);
    std.debug.assert(try solve(a, "0\n6,x,8", 2) == 6);
    std.debug.assert(try solve(a, "10\n5,7", 1) == 0);
}
