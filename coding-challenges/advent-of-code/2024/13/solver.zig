const std = @import("std");
fn gcd(a: i128, b: i128) [3]i128 {
    if (b == 0) return .{ a, 1, 0 };
    const r = gcd(b, @mod(a, b));
    return .{ r[0], r[2], r[1] - @divTrunc(a, b) * r[2] };
}
pub fn cost(v: [6]i128, limit: ?i128) i128 {
    const ax = v[0];
    const ay = v[1];
    const bx = v[2];
    const by = v[3];
    const px = v[4];
    const py = v[5];
    const det = ax * by - ay * bx;
    if (det != 0) {
        const na = px * by - py * bx;
        const nb = ax * py - ay * px;
        if (@rem(na, det) != 0 or @rem(nb, det) != 0) return 0;
        const aa = @divTrunc(na, det);
        const b = @divTrunc(nb, det);
        if (aa < 0 or b < 0) return 0;
        if (limit) |m| {
            if (aa > m or b > m) return 0;
        }
        return 3 * aa + b;
    }
    if (ax * py != ay * px or bx * py != by * px) return 0;
    const u = if (ax != 0 or bx != 0) ax else ay;
    const w = if (ax != 0 or bx != 0) bx else by;
    const t = if (ax != 0 or bx != 0) px else py;
    if (u == 0 and w == 0) return 0;
    if (u == 0) {
        if (@rem(t, w) != 0) return 0;
        const b = @divTrunc(t, w);
        if (limit) |m| {
            if (b > m) return 0;
        }
        return b;
    }
    if (w == 0) {
        if (@rem(t, u) != 0) return 0;
        const aa = @divTrunc(t, u);
        if (limit) |m| {
            if (aa > m) return 0;
        }
        return 3 * aa;
    }
    const g = gcd(u, w);
    if (@rem(t, g[0]) != 0) return 0;
    const aa = g[1] * @divTrunc(t, g[0]);
    const b = g[2] * @divTrunc(t, g[0]);
    const da = @divTrunc(w, g[0]);
    const db = @divTrunc(u, g[0]);
    var lo = -@divFloor(aa, da);
    var hi = @divFloor(b, db);
    if (limit) |m| {
        lo = @max(lo, -@divFloor(m - b, db));
        hi = @min(hi, @divFloor(m - aa, da));
    }
    if (lo > hi) return 0;
    const k = if (3 * da >= db) lo else hi;
    return 3 * (aa + k * da) + b - k * db;
}
pub fn solve(source: []const u8, shifted: bool) !i128 {
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    var v: [6]i128 = undefined;
    var row: usize = 0;
    var total: i128 = 0;
    while (lines.next()) |line| {
        const prefixes = [_][]const u8{ "Button A: X+", "Button B: X+", "Prize: X=" };
        const separators = [_][]const u8{ ", Y+", ", Y+", ", Y=" };
        if (!std.mem.startsWith(u8, line, prefixes[row])) return error.InvalidMachine;
        const sep = std.mem.indexOf(u8, line, separators[row]) orelse return error.InvalidMachine;
        const x = line[prefixes[row].len..sep];
        const y = line[sep + separators[row].len ..];
        for (x) |c| {
            if (c < '0' or c > '9') return error.InvalidMachine;
        }
        for (y) |c| {
            if (c < '0' or c > '9') return error.InvalidMachine;
        }
        v[2 * row] = try std.fmt.parseInt(i128, x, 10);
        v[2 * row + 1] = try std.fmt.parseInt(i128, y, 10);
        row += 1;
        if (row == 3) {
            if (shifted) {
                v[4] += 10000000000000;
                v[5] += 10000000000000;
            }
            total += cost(v, if (shifted) null else 100);
            row = 0;
        }
    }
    if (row != 0 or std.mem.trim(u8, source, "\r\n \t").len == 0) return error.InvalidMachine;
    return total;
}
pub fn run(init: std.process.Init, shifted: bool) !void {
    std.debug.assert(cost(.{ 94, 34, 22, 67, 8400, 5400 }, 100) == 280);
    std.debug.assert(cost(.{ 2, 2, 1, 1, 4, 4 }, null) == 4);
    std.debug.assert(cost(.{ 1, 1, 4, 4, 8, 8 }, null) == 2);
    std.debug.assert(cost(.{ 0, 2, 0, 3, 0, 7 }, null) == 7);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(input, shifted)});
}
