const std = @import("std");
const Moon = [3]i64;

fn parse(a: std.mem.Allocator, text: []const u8) ![]Moon {
    var moons: std.ArrayList(Moon) = .empty;
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t");
        if (!std.mem.startsWith(u8, line, "<x=") or !std.mem.endsWith(u8, line, ">")) return error.InvalidMoon;
        var fields = std.mem.splitSequence(u8, line[3 .. line.len - 1], ", ");
        var moon: Moon = undefined;
        moon[0] = try std.fmt.parseInt(i64, fields.next() orelse return error.InvalidMoon, 10);
        for (1..3) |k| {
            const field = fields.next() orelse return error.InvalidMoon;
            if (!std.mem.startsWith(u8, field, if (k == 1) "y=" else "z=")) return error.InvalidMoon;
            moon[k] = try std.fmt.parseInt(i64, field[2..], 10);
        }
        if (fields.next() != null) return error.InvalidMoon;
        try moons.append(a, moon);
    }
    if (moons.items.len == 0) return error.NoMoons;
    return moons.toOwnedSlice(a);
}

fn axisStep(p: []i64, v: []i64) void {
    for (0..p.len) |i| for (0..i) |j| {
        const d: i64 = if (p[j] > p[i]) 1 else if (p[j] < p[i]) -1 else 0;
        v[i] += d;
        v[j] -= d;
    };
    for (p, v) |*x, velocity| x.* += velocity;
}

fn energy(a: std.mem.Allocator, moons: []const Moon, steps: usize) !u128 {
    var p: [3][]i64 = undefined;
    var v: [3][]i64 = undefined;
    for (0..3) |k| {
        p[k] = try a.alloc(i64, moons.len);
        v[k] = try a.alloc(i64, moons.len);
        @memset(v[k], 0);
        for (moons, 0..) |m, i| p[k][i] = m[k];
    }
    defer for (0..3) |k| {
        a.free(p[k]);
        a.free(v[k]);
    };
    for (0..steps) |_| for (0..3) |k| axisStep(p[k], v[k]);
    var total: u128 = 0;
    for (0..moons.len) |i| {
        var potential: u128 = 0;
        var kinetic: u128 = 0;
        for (0..3) |k| {
            potential += @abs(p[k][i]);
            kinetic += @abs(v[k][i]);
        }
        total += potential * kinetic;
    }
    return total;
}

fn gcd(a: u128, b: u128) u128 {
    return if (b == 0) a else gcd(b, a % b);
}
fn period(a: std.mem.Allocator, moons: []const Moon) !u128 {
    var result: u128 = 1;
    const p = try a.alloc(i64, moons.len);
    defer a.free(p);
    const v = try a.alloc(i64, moons.len);
    defer a.free(v);
    for (0..3) |k| {
        for (moons, 0..) |m, i| p[i] = m[k];
        @memset(v, 0);
        var count: u128 = 0;
        while (true) {
            axisStep(p, v);
            count += 1;
            var done = true;
            for (moons, 0..) |m, i| {
                if (p[i] != m[k] or v[i] != 0) {
                    done = false;
                    break;
                }
            }
            if (done) break;
        }
        result = result / gcd(result, count) * count;
    }
    return result;
}

pub fn solve(a: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    const moons = try parse(a, text);
    defer a.free(moons);
    const answer = if (part == 1) try energy(a, moons, 1000) else try period(a, moons);
    return std.fmt.allocPrint(a, "{d}", .{answer});
}
pub fn selfTest(a: std.mem.Allocator) !void {
    const moons = try parse(a, "<x=-1, y=0, z=2>\n<x=2, y=-10, z=-7>\n<x=4, y=-8, z=8>\n<x=3, y=5, z=-1>");
    defer a.free(moons);
    std.debug.assert(try energy(a, moons, 10) == 179);
    std.debug.assert(try period(a, moons) == 2772);
    std.debug.assert(try period(a, &.{.{ 0, 0, 0 }}) == 1);
}
