const std = @import("std");
const Ins = [4]i64;
const names = [_][]const u8{ "addr", "addi", "mulr", "muli", "banr", "bani", "borr", "bori", "setr", "seti", "gtir", "gtri", "gtrr", "eqir", "eqri", "eqrr" };
fn ra(o: i64) bool {
    return o <= 8 or o == 11 or o == 12 or o == 14 or o == 15;
}
fn rb(o: i64) bool {
    return o == 0 or o == 2 or o == 4 or o == 6 or o == 10 or o == 12 or o == 13 or o == 15;
}
fn valid(x: i64, n: usize) bool {
    return x >= 0 and x < @as(i64, @intCast(n));
}
fn apply(v: Ins, r: []i64) bool {
    const o, const a, const b, const c = v;
    if (o < 0 or o > 15 or !valid(c, r.len) or (ra(o) and !valid(a, r.len)) or (rb(o) and !valid(b, r.len))) return false;
    const x = if (ra(o)) r[@intCast(a)] else a;
    const y = if (rb(o)) r[@intCast(b)] else b;
    r[@intCast(c)] = switch (o) {
        0, 1 => x + y,
        2, 3 => x * y,
        4, 5 => x & y,
        6, 7 => x | y,
        8, 9 => x,
        10...12 => @intFromBool(x > y),
        else => @intFromBool(x == y),
    };
    return true;
}
fn numbers(s: []const u8) !Ins {
    var body = s;
    const sample = std.mem.startsWith(u8, s, "Before:") or std.mem.startsWith(u8, s, "After:");
    if (sample) {
        body = std.mem.trim(u8, s[(std.mem.indexOfScalar(u8, s, ':') orelse return error.InvalidInput) + 1 ..], " \t\r");
        if (body.len < 2 or body[0] != '[' or body[body.len - 1] != ']') return error.InvalidInput;
        body = body[1 .. body.len - 1];
    }
    var tokens = std.mem.splitAny(u8, body, if (sample) "," else " \t\r");
    var v: Ins = undefined;
    var i: usize = 0;
    while (tokens.next()) |raw| {
        const t = std.mem.trim(u8, raw, " \t\r");
        if (t.len == 0 and !sample) continue;
        if (i >= 4) return error.InvalidInput;
        v[i] = try std.fmt.parseInt(i64, t, 10);
        i += 1;
    }
    if (i != 4) return error.InvalidInput;
    return v;
}
fn search(m: [16]u16, a: *[16]i64, used: u16, count: *usize, answer: *[16]i64) void {
    if (count.* > 1) return;
    var choice: ?usize = null;
    var size: u32 = 17;
    for (0..16) |i| {
        if (a[i] < 0) {
            const n = @popCount(m[i] & ~used);
            if (n < size) {
                choice = i;
                size = n;
            }
        }
    }
    if (choice) |i| {
        for (0..16) |op| {
            const bit = @as(u16, 1) << @as(u4, @intCast(op));
            if (m[i] & bit != 0 and used & bit == 0) {
                a[i] = @intCast(op);
                search(m, a, used | bit, count, answer);
                a[i] = -1;
            }
        }
    } else {
        count.* += 1;
        answer.* = a.*;
    }
}
fn mapping(m: [16]u16) ![16]i64 {
    var count: usize = 0;
    var answer: [16]i64 = undefined;
    var a = [_]i64{-1} ** 16;
    search(m, &a, 0, &count, &answer);
    if (count != 1) return error.NonUniqueMapping;
    return answer;
}
fn day16(allocator: std.mem.Allocator, s: []const u8, part: i64) !i64 {
    var lines: std.ArrayList([]const u8) = .empty;
    defer lines.deinit(allocator);
    var it = std.mem.tokenizeAny(u8, s, "\r\n");
    while (it.next()) |line| {
        const l = std.mem.trim(u8, line, " \t");
        if (l.len > 0) try lines.append(allocator, l);
    }
    var masks = [_]u16{65535} ** 16;
    var program: std.ArrayList(Ins) = .empty;
    defer program.deinit(allocator);
    var total: i64 = 0;
    var i: usize = 0;
    while (i < lines.items.len) {
        if (std.mem.startsWith(u8, lines.items[i], "Before:")) {
            if (i + 2 >= lines.items.len or std.mem.indexOfScalar(u8, lines.items[i + 1], ':') != null) return error.InvalidInput;
            if (i + 2 >= lines.items.len or !std.mem.startsWith(u8, lines.items[i + 2], "After:")) return error.InvalidInput;
            const before = try numbers(lines.items[i]);
            const v = try numbers(lines.items[i + 1]);
            const after = try numbers(lines.items[i + 2]);
            if (!valid(v[0], 16) or !valid(v[3], 4)) return error.InvalidInput;
            var mask: u16 = 0;
            for (0..16) |op| {
                var r = before;
                if (apply(.{ @intCast(op), v[1], v[2], v[3] }, &r) and std.mem.eql(i64, &r, &after)) mask |= @as(u16, 1) << @as(u4, @intCast(op));
            }
            if (@popCount(mask) >= 3) total += 1;
            masks[@intCast(v[0])] &= mask;
            i += 3;
        } else {
            if (std.mem.indexOfScalar(u8, lines.items[i], ':') != null) return error.InvalidInput;
            const v = try numbers(lines.items[i]);
            if (!valid(v[0], 16) or !valid(v[3], 4)) return error.InvalidInput;
            try program.append(allocator, v);
            i += 1;
        }
    }
    if (part == 1) return total;
    const table = try mapping(masks);
    var r = [_]i64{0} ** 4;
    for (program.items) |v| {
        if (!apply(.{ table[@intCast(v[0])], v[1], v[2], v[3] }, &r)) return error.InvalidInput;
    }
    return r[0];
}
const Program = struct { ip: usize, code: std.ArrayList(Ins) };
fn parse(allocator: std.mem.Allocator, s: []const u8) !Program {
    var lines = std.mem.tokenizeAny(u8, s, "\r\n");
    const head = lines.next() orelse return error.InvalidInput;
    var words = std.mem.tokenizeAny(u8, head, " \t");
    if (!std.mem.eql(u8, words.next() orelse "", "#ip")) return error.InvalidInput;
    const ip = try std.fmt.parseInt(usize, words.next() orelse "", 10);
    if (ip >= 6 or words.next() != null) return error.InvalidInput;
    var code: std.ArrayList(Ins) = .empty;
    errdefer code.deinit(allocator);
    while (lines.next()) |line| {
        var w = std.mem.tokenizeAny(u8, line, " \t");
        const name = w.next() orelse continue;
        var op: ?i64 = null;
        for (names, 0..) |n, i| {
            if (std.mem.eql(u8, n, name)) op = @intCast(i);
        }
        var v: Ins = .{ op orelse return error.InvalidInput, 0, 0, 0 };
        for (1..4) |j| {
            v[j] = try std.fmt.parseInt(i64, w.next() orelse "", 10);
        }
        if (w.next() != null) return error.InvalidInput;
        var r = [_]i64{0} ** 6;
        if (!apply(v, &r)) return error.InvalidInput;
        try code.append(allocator, v);
    }
    return .{ .ip = ip, .code = code };
}
fn distinct(v: []const i64) bool {
    for (v, 0..) |x, j| {
        if (!valid(x, 6)) return false;
        for (v[0..j]) |y| {
            if (x == y) return false;
        }
    }
    return true;
}
fn block(p: []const Ins, e: []const Ins) bool {
    if (p.len < e.len) return false;
    for (e, 0..) |want, j| {
        var got = p[j];
        if (got[0] == 8 or got[0] == 9) got[2] = 0;
        if (!std.mem.eql(i64, &got, &want)) return false;
    }
    return true;
}
fn accelerate(p: []const Ins, pc: usize, ip: usize, r: *[6]i64) ?i64 {
    const k: i64 = @intCast(pc);
    const i: i64 = @intCast(ip);
    if (pc + 15 <= p.len) {
        const x = p[pc][3];
        const y = p[pc + 1][3];
        const t = p[pc + 2][3];
        const n = p[pc + 3][2];
        const a = p[pc + 6][3];
        const e = [_]Ins{ .{ 9, 1, 0, x }, .{ 9, 1, 0, y }, .{ 2, x, y, t }, .{ 15, t, n, t }, .{ 0, t, i, i }, .{ 1, i, 1, i }, .{ 0, x, a, a }, .{ 1, y, 1, y }, .{ 12, y, n, t }, .{ 0, i, t, i }, .{ 9, k + 1, 0, i }, .{ 1, x, 1, x }, .{ 12, x, n, t }, .{ 0, t, i, i }, .{ 9, k, 0, i } };
        if (distinct(&.{ i, x, y, t, n, a }) and block(p[pc..], &e) and r[@intCast(n)] > 0) {
            const target = r[@intCast(n)];
            var d: i64 = 1;
            while (d <= @divTrunc(target, d)) : (d += 1) {
                if (@mod(target, d) == 0) {
                    r[@intCast(a)] += d;
                    if (d != @divTrunc(target, d)) r[@intCast(a)] += @divTrunc(target, d);
                }
            }
            r[@intCast(x)] = target + 1;
            r[@intCast(y)] = target + 1;
            r[@intCast(t)] = 1;
            r[ip] = k + 14;
            return k + 15;
        }
    }
    if (pc + 11 <= p.len) {
        const q = p[pc][3];
        const t = p[pc + 1][3];
        const n = p[pc + 3][2];
        const e = [_]Ins{ .{ 9, 0, 0, q }, .{ 1, q, 1, t }, .{ 3, t, 256, t }, .{ 12, t, n, t }, .{ 0, t, i, i }, .{ 1, i, 1, i }, .{ 9, k + 8, 0, i }, .{ 1, q, 1, q }, .{ 9, k, 0, i }, .{ 8, q, 0, n }, .{ 9, p[pc + 10][1], 0, i } };
        if (distinct(&.{ i, q, t, n }) and block(p[pc..], &e) and r[@intCast(n)] >= 0 and r[@intCast(n)] <= std.math.maxInt(i64) - 256) {
            r[@intCast(q)] = @divTrunc(r[@intCast(n)], 256);
            r[@intCast(t)] = 1;
            r[@intCast(n)] = r[@intCast(q)];
            r[ip] = p[pc + 10][1];
            return r[ip] + 1;
        }
    }
    return null;
}
fn day19(allocator: std.mem.Allocator, s: []const u8, part: i64) !i64 {
    var program = try parse(allocator, s);
    defer program.code.deinit(allocator);
    const p = program.code.items;
    const ip = program.ip;
    var r = [_]i64{0} ** 6;
    r[0] = part - 1;
    var pc: i64 = 0;
    while (valid(pc, p.len)) {
        r[ip] = pc;
        if (accelerate(p, @intCast(pc), ip, &r)) |next| {
            pc = next;
        } else {
            if (!apply(p[@intCast(pc)], &r)) return error.InvalidInput;
            pc = r[ip] + 1;
        }
    }
    return r[0];
}
fn day21(allocator: std.mem.Allocator, s: []const u8, part: i64) !i64 {
    var program = try parse(allocator, s);
    defer program.code.deinit(allocator);
    const p = program.code.items;
    const ip = program.ip;
    if (ip == 0) return error.InvalidInput;
    var watch: ?usize = null;
    for (p, 0..) |v, j| {
        if (v[0] == 15 and (v[1] == 0) != (v[2] == 0)) {
            if (watch != null) return error.InvalidInput;
            watch = j;
        }
    }
    const w = watch orelse return error.InvalidInput;
    const f = p[w][3];
    const other = if (p[w][1] == 0) p[w][2] else p[w][1];
    const i: i64 = @intCast(ip);
    if (w + 1 >= p.len or f == 0 or f == i or !(std.mem.eql(i64, &p[w + 1], &Ins{ 0, f, i, i }) or std.mem.eql(i64, &p[w + 1], &Ins{ 0, i, f, i }))) return error.InvalidInput;
    var exits = std.AutoHashMap(i64, void).init(allocator);
    defer exits.deinit();
    var exit: i64 = @as(i64, @intCast(w)) + 3;
    while (valid(exit, p.len)) {
        const v = p[@intCast(exit)];
        if (exits.contains(exit) or v[0] != 9 or v[3] != i) return error.InvalidInput;
        try exits.put(exit, {});
        exit = v[1] + 1;
    }
    for (p, 0..) |v, j| {
        if (v[3] == 0 or (j != w and ((ra(v[0]) and v[1] == 0) or (rb(v[0]) and v[2] == 0)))) return error.InvalidInput;
    }
    var states = std.AutoHashMap([6]i64, void).init(allocator);
    defer states.deinit();
    var values = std.AutoHashMap(i64, void).init(allocator);
    defer values.deinit();
    var last: ?i64 = null;
    var r = [_]i64{0} ** 6;
    var pc: i64 = 0;
    while (valid(pc, p.len)) {
        r[ip] = pc;
        if (pc == @as(i64, @intCast(w))) {
            const v = r[@intCast(other)];
            if (states.contains(r)) return last orelse error.InvalidInput;
            try states.put(r, {});
            if (v >= 0 and !values.contains(v)) {
                if (last == null or part == 2) last = v;
                try values.put(v, {});
            }
            r[@intCast(f)] = 0;
            pc += 1;
        } else if (accelerate(p, @intCast(pc), ip, &r)) |next| {
            pc = next;
        } else {
            if (!apply(p[@intCast(pc)], &r)) return error.InvalidInput;
            pc = r[ip] + 1;
        }
    }
    return error.FalseContinuationHalted;
}
pub fn solve(allocator: std.mem.Allocator, s: []const u8, day: i64, part: i64) !i64 {
    return switch (day) {
        16 => day16(allocator, s, part),
        19 => day19(allocator, s, part),
        21 => day21(allocator, s, part),
        else => error.InvalidInput,
    };
}
pub fn selfTest(a: std.mem.Allocator) !void {
    const divisor = "#ip 5\nseti 6 0 4\nseti 1 0 1\nseti 1 0 2\nmulr 1 2 3\neqrr 3 4 3\naddr 3 5 5\naddi 5 1 5\naddr 1 0 0\naddi 2 1 2\ngtrr 2 4 3\naddr 5 3 5\nseti 2 0 5\naddi 1 1 1\ngtrr 1 4 3\naddr 3 5 5\nseti 1 0 5\naddi 0 1000 0\nseti 99 0 5";
    std.debug.assert(try day19(a, divisor, 2) == 1013);
    const division = "#ip 5\nseti 1000000000000 0 1\nseti 0 0 2\naddi 2 1 3\nmuli 3 256 3\ngtrr 3 1 3\naddr 3 5 5\naddi 5 1 5\nseti 9 0 5\naddi 2 1 2\nseti 1 0 5\nsetr 2 0 1\nseti 11 0 5\neqrr 1 0 3\naddr 3 5 5\nseti 0 0 5";
    std.debug.assert(try day21(a, division, 1) == 3906250000);
    std.debug.assert(try day21(a, division, 2) == 0);
    std.debug.assert(try day16(a, "Before: [3, 2, 1, 1]\n9 2 1 2\nAfter: [3, 2, 2, 1]", 1) == 1);
    var masks: [16]u16 = undefined;
    for (0..16) |j| {
        masks[j] = @as(u16, 1) << @as(u4, @intCast(j));
    }
    masks[1] = 3;
    const table = try mapping(masks);
    for (table, 0..) |v, j| {
        std.debug.assert(v == @as(i64, @intCast(j)));
    }
    std.debug.assert(try day19(a, "#ip 5\naddi 0 7 0\nseti 99 0 5", 2) == 8);
    const s = "#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5";
    std.debug.assert(try day21(a, s, 1) == 1);
    std.debug.assert(try day21(a, s, 2) == 0);
    const duplicate = "#ip 5\nseti 0 0 2\nseti 1 0 1\ngtri 2 1 3\naddr 1 3 1\neqrr 1 0 3\naddr 3 5 5\nseti 7 0 5\nseti 99 0 5\naddi 2 1 2\ngtri 2 2 3\naddr 3 5 5\nseti 0 0 5\nseti 0 0 2\nseti 0 0 5";
    std.debug.assert(try day21(a, duplicate, 1) == 1);
    std.debug.assert(try day21(a, duplicate, 2) == 2);
}
