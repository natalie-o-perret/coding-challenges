const std = @import("std");
const Big = std.math.big.int.Managed;
fn num(a: std.mem.Allocator, n: anytype) !Big {
    return Big.initSet(a, n);
}
fn decimal(a: std.mem.Allocator, s: []const u8) !Big {
    var b = try Big.init(a);
    try b.setString(10, s);
    return b;
}
fn add(a: std.mem.Allocator, x: Big, y: Big) !Big {
    var r = try Big.init(a);
    try r.add(&x, &y);
    return r;
}
fn sub(a: std.mem.Allocator, x: Big, y: Big) !Big {
    var r = try Big.init(a);
    try r.sub(&x, &y);
    return r;
}
fn mul(a: std.mem.Allocator, x: Big, y: Big) !Big {
    var r = try Big.init(a);
    try r.mul(&x, &y);
    return r;
}
fn modulo(a: std.mem.Allocator, x: Big, n: Big) !Big {
    var q = try Big.init(a);
    var r = try Big.init(a);
    try Big.divFloor(&q, &r, &x, &n);
    return r;
}
fn inverse(a: std.mem.Allocator, x: Big, n: Big) !Big {
    var r = n;
    var s = try modulo(a, x, n);
    var t = try num(a, 0);
    var u = try num(a, 1);
    while (!s.eqlZero()) {
        var q = try Big.init(a);
        var rem = try Big.init(a);
        try Big.divTrunc(&q, &rem, &r, &s);
        const nt = try sub(a, t, try mul(a, q, u));
        r = s;
        s = rem;
        t = u;
        u = nt;
    }
    if (r.toConst().orderAgainstScalar(1) != .eq) return error.NotInvertible;
    return modulo(a, t, n);
}
fn compose(a: std.mem.Allocator, p: [2]Big, q: [2]Big, n: Big) ![2]Big {
    return .{ try modulo(a, try mul(a, p[0], q[0]), n), try modulo(a, try add(a, try mul(a, p[0], q[1]), p[1]), n) };
}
fn shuffle(a: std.mem.Allocator, text: []const u8, n: Big, count: Big, pos: Big, backwards: bool) !Big {
    if (n.toConst().orderAgainstScalar(1) != .gt or count.toConst().orderAgainstScalar(0) == .lt) return error.InvalidParameters;
    var p = [2]Big{ try num(a, 1), try num(a, 0) };
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |line| {
        var q: [2]Big = undefined;
        if (std.mem.eql(u8, line, "deal into new stack")) {
            q = .{ try num(a, -1), try num(a, -1) };
        } else if (std.mem.startsWith(u8, line, "cut ")) {
            var cut = try decimal(a, line[4..]);
            cut.negate();
            q = .{ try num(a, 1), cut };
        } else if (std.mem.startsWith(u8, line, "deal with increment ")) {
            const c = try decimal(a, line[20..]);
            _ = try inverse(a, c, n);
            q = .{ c, try num(a, 0) };
        } else return error.InvalidShuffle;
        p = try compose(a, q, p, n);
    }
    var result = [2]Big{ try num(a, 1), try num(a, 0) };
    var e = count;
    while (!e.eqlZero()) {
        if (e.toConst().limbs[0] & 1 == 1) result = try compose(a, p, result, n);
        p = try compose(a, p, p, n);
        var half = try Big.init(a);
        try half.shiftRight(&e, 1);
        e = half;
    }
    return modulo(a, if (backwards) try mul(a, try sub(a, pos, result[1]), try inverse(a, result[0], n)) else try add(a, try mul(a, result[0], pos), result[1]), n);
}
pub fn answer(allocator: std.mem.Allocator, text: []const u8, part2: bool) ![]const u8 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const r = try shuffle(a, text, try num(a, if (part2) @as(i64, 119315717514047) else 10007), try num(a, if (part2) @as(i64, 101741582076661) else 1), try num(a, if (part2) @as(i64, 2020) else 2019), part2);
    return r.toString(allocator, 10, .lower);
}
pub fn checks(allocator: std.mem.Allocator) !void {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const n = try num(a, 10);
    const one = try num(a, 1);
    const s = "deal with increment 7\ndeal into new stack\ndeal into new stack";
    for ([_]u8{ 0, 3, 6, 9, 2, 5, 8, 1, 4, 7 }, 0..) |w, i| {
        const r = try shuffle(a, s, n, one, try num(a, i), true);
        std.debug.assert(r.toConst().orderAgainstScalar(w) == .eq);
    }
    const r = try shuffle(a, "cut -3", n, try num(a, 7), try num(a, 4), false);
    std.debug.assert(r.toConst().orderAgainstScalar(5) == .eq);
    const huge = try decimal(a, "100000000000000000000000000000000000000000000000000000000000000000000000000000007");
    const big = try shuffle(a, "cut 123456789012345678901234567890", huge, try num(a, 11), try num(a, 42), true);
    const want = try modulo(a, try add(a, try num(a, 42), try mul(a, try num(a, 11), try decimal(a, "123456789012345678901234567890"))), huge);
    std.debug.assert(big.eql(want));
}
