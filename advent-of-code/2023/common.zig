const std = @import("std");
const A = std.mem.Allocator;
const P = struct { x: i32, y: i32 };
const dirs = [_]P{ .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = -1, .y = 0 }, .{ .x = 0, .y = -1 } };
fn add(p: P, d: P) P {
    return .{ .x = p.x + d.x, .y = p.y + d.y };
}
fn require(ok: bool) !void {
    if (!ok) return error.InvalidInput;
}
fn number(s: []const u8) !i128 {
    return std.fmt.parseInt(i128, s, 10);
}
fn nums(a: A, s: []const u8) ![]i128 {
    var out: std.ArrayList(i128) = .empty;
    var i: usize = 0;
    while (i < s.len) {
        if (std.ascii.isDigit(s[i]) or (s[i] == '-' and i + 1 < s.len and std.ascii.isDigit(s[i + 1]))) {
            const start = i;
            i += 1;
            while (i < s.len and std.ascii.isDigit(s[i])) : (i += 1) {}
            try out.append(a, try number(s[start..i]));
        } else i += 1;
    }
    return out.toOwnedSlice(a);
}
fn split(a: A, s: []const u8, delimiter: []const u8) ![][]const u8 {
    var out: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitSequence(u8, s, delimiter);
    while (it.next()) |v| try out.append(a, v);
    return out.toOwnedSlice(a);
}
fn fields(a: A, s: []const u8) ![][]const u8 {
    var out: std.ArrayList([]const u8) = .empty;
    var it = std.mem.tokenizeAny(u8, s, " \t");
    while (it.next()) |v| try out.append(a, v);
    return out.toOwnedSlice(a);
}
fn grid(a: A, s: []const u8) ![][]const u8 {
    const g = try split(a, s, "\n");
    try require(g.len > 0 and g[0].len > 0);
    for (g) |r| try require(r.len == g[0].len);
    return g;
}
fn abs(n: i128) i128 {
    return if (n < 0) -n else n;
}
fn inside(g: [][]const u8, p: P) bool {
    return p.x >= 0 and p.y >= 0 and p.x < g[0].len and p.y < g.len;
}
fn cell(g: [][]const u8, p: P) u8 {
    return g[@intCast(p.y)][@intCast(p.x)];
}
pub fn solve(a: A, day: usize, part: usize, input: []const u8) !i128 {
    const normalized = try std.mem.replaceOwned(u8, a, input, "\r\n", "\n");
    const s = std.mem.trim(u8, normalized, "\n");
    return switch (day) {
        1 => calibration(a, s, part),
        2 => cubes(a, s, part),
        3 => schematic(a, s, part),
        4 => cards(a, s, part),
        5 => almanac(a, s, part),
        6 => races(a, s, part),
        7 => camel(a, s, part),
        8 => desert(a, s, part),
        9 => history(a, s, part),
        10 => pipes(a, s, part),
        11 => galaxies(a, s, part),
        12 => springs(a, s, part),
        13 => mirrors(a, s, part),
        14 => rocks(a, s, part),
        15 => lenses(a, s, part),
        16 => beams(a, s, part),
        17 => crucible(a, s, part),
        18 => lagoon(a, s, part),
        19 => workflows(a, s, part),
        20 => pulses(a, s, part),
        21 => garden(a, s, if (part == 1) 64 else 26501365, part == 2),
        22 => bricks(a, s, part),
        23 => hike(a, s, part),
        24 => if (part == 1) intersections(a, s, 200000000000000, 400000000000000) else rock(a, s),
        25 => if (part == 1) cut(a, s) else error.CeremonialPart,
        else => error.InvalidDay,
    };
}
pub fn check(init: std.process.Init, a: A, day: usize, part: usize) !void {
    const data = try std.Io.Dir.cwd().readFileAlloc(init.io, "../../examples.json", a, .unlimited);
    const parsed = try std.json.parseFromSlice(std.json.Value, a, data, .{});
    for (parsed.value.array.items) |fixture| {
        if (fixture.object.get("day").?.integer == day) {
            const answer = fixture.object.get("answers").?.array.items[part - 1].integer;
            std.debug.assert(try solve(a, day, part, fixture.object.get("input").?.string) == answer);
            if (day == 21) {
                std.debug.assert(try garden(a, "S.#\n#..\n.#.", 201, true) == 202);
                std.debug.assert(try garden(a, "###\n#S#\n###", 202, true) == 0);
            }
            return;
        }
    }
    return error.MissingExample;
}
fn calibration(a: A, s: []const u8, part: usize) !i128 {
    const words = [_][]const u8{ "zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine" };
    var total: i128 = 0;
    for (try split(a, s, "\n")) |line| {
        var digits: std.ArrayList(i128) = .empty;
        for (line, 0..) |c, i| {
            if (std.ascii.isDigit(c)) try digits.append(a, c - '0') else if (part == 2) {
                for (words, 0..) |w, n| {
                    if (n > 0 and std.mem.startsWith(u8, line[i..], w)) try digits.append(a, @intCast(n));
                }
            }
        }
        try require(digits.items.len > 0);
        total += 10 * digits.items[0] + digits.items[digits.items.len - 1];
    }
    return total;
}
fn cubes(a: A, s: []const u8, part: usize) !i128 {
    var total: i128 = 0;
    for (try split(a, s, "\n")) |line| {
        const halves = try split(a, line, ":");
        try require(halves.len == 2);
        var mx = [_]i128{0} ** 3;
        for (try split(a, halves[1], ";")) |draw| {
            var counts = [_]i128{0} ** 3;
            for (try split(a, draw, ",")) |raw| {
                const f = try fields(a, raw);
                try require(f.len == 2);
                const c: usize = if (std.mem.eql(u8, f[1], "red")) 0 else if (std.mem.eql(u8, f[1], "green")) 1 else if (std.mem.eql(u8, f[1], "blue")) 2 else return error.InvalidColour;
                const n = try number(f[0]);
                try require(n >= 0);
                counts[c] += n;
            }
            for (0..3) |c| mx[c] = @max(mx[c], counts[c]);
        }
        if (part == 1) {
            if (mx[0] <= 12 and mx[1] <= 13 and mx[2] <= 14) total += (try nums(a, halves[0]))[0];
        } else total += mx[0] * mx[1] * mx[2];
    }
    return total;
}
fn schematic(a: A, s: []const u8, part: usize) !i128 {
    const g = try grid(a, s);
    var adjacent = std.AutoHashMap(P, std.ArrayList(i128)).init(a);
    var total: i128 = 0;
    for (g, 0..) |row, y| {
        var x: usize = 0;
        while (x < row.len) {
            if (!std.ascii.isDigit(row[x])) {
                x += 1;
                continue;
            }
            const start = x;
            while (x < row.len and std.ascii.isDigit(row[x])) : (x += 1) {}
            const value = try number(row[start..x]);
            var symbols = std.AutoHashMap(P, void).init(a);
            for (y -| 1..@min(g.len, y + 2)) |yy| for (start -| 1..@min(row.len, x + 1)) |xx| {
                if (g[yy][xx] != '.' and !std.ascii.isDigit(g[yy][xx])) try symbols.put(.{ .x = @intCast(xx), .y = @intCast(yy) }, {});
            };
            if (symbols.count() > 0) total += value;
            var it = symbols.keyIterator();
            while (it.next()) |p| {
                const entry = try adjacent.getOrPut(p.*);
                if (!entry.found_existing) entry.value_ptr.* = .empty;
                try entry.value_ptr.append(a, value);
            }
        }
    }
    if (part == 1) return total;
    total = 0;
    var it = adjacent.iterator();
    while (it.next()) |entry| {
        const vs = entry.value_ptr.items;
        if (cell(g, entry.key_ptr.*) == '*' and vs.len == 2) total += vs[0] * vs[1];
    }
    return total;
}
fn cards(a: A, s: []const u8, part: usize) !i128 {
    const ls = try split(a, s, "\n");
    const copies = try a.alloc(i128, ls.len);
    @memset(copies, 1);
    var total: i128 = 0;
    for (ls, 0..) |line, i| {
        const halves = try split(a, (try split(a, line, ":"))[1], "|");
        var left = std.AutoHashMap(i128, void).init(a);
        var right = std.AutoHashMap(i128, void).init(a);
        for (try nums(a, halves[0])) |n| try left.put(n, {});
        for (try nums(a, halves[1])) |n| try right.put(n, {});
        var n: usize = 0;
        var it = left.keyIterator();
        while (it.next()) |v| {
            if (right.contains(v.*)) n += 1;
        }
        if (n > 0) {
            try require(n < 128);
            total += @as(i128, 1) << @intCast(n - 1);
        }
        for (i + 1..@min(ls.len, i + n + 1)) |j| copies[j] += copies[i];
    }
    if (part == 1) return total;
    total = 0;
    for (copies) |n| total += n;
    return total;
}
const Range = struct { lo: i128, hi: i128 };
fn almanac(a: A, s: []const u8, part: usize) !i128 {
    const blocks = try split(a, s, "\n\n");
    const seeds = try nums(a, blocks[0]);
    try require(part == 1 or seeds.len % 2 == 0);
    var ranges: std.ArrayList(Range) = .empty;
    var i: usize = 0;
    while (i < seeds.len) : (i += if (part == 1) @as(usize, 1) else 2) {
        const n = if (part == 1) 1 else seeds[i + 1];
        if (n > 0) try ranges.append(a, .{ .lo = seeds[i], .hi = seeds[i] + n });
    }
    for (blocks[1..]) |block| {
        const ls = try split(a, block, "\n");
        var result: std.ArrayList(Range) = .empty;
        for (ranges.items) |interval| {
            var pending: std.ArrayList(Range) = .empty;
            try pending.append(a, interval);
            for (ls[1..]) |line| {
                const r = try nums(a, line);
                try require(r.len == 3 and r[2] >= 0);
                var rest: std.ArrayList(Range) = .empty;
                for (pending.items) |p| {
                    const x = @max(p.lo, r[1]);
                    const y = @min(p.hi, r[1] + r[2]);
                    if (x >= y) try rest.append(a, p) else {
                        try result.append(a, .{ .lo = x + r[0] - r[1], .hi = y + r[0] - r[1] });
                        if (p.lo < x) try rest.append(a, .{ .lo = p.lo, .hi = x });
                        if (y < p.hi) try rest.append(a, .{ .lo = y, .hi = p.hi });
                    }
                }
                pending = rest;
            }
            try result.appendSlice(a, pending.items);
        }
        ranges = result;
    }
    try require(ranges.items.len > 0);
    var answer = ranges.items[0].lo;
    for (ranges.items) |r| answer = @min(answer, r.lo);
    return answer;
}
fn races(a: A, s: []const u8, part: usize) !i128 {
    const ls = try split(a, s, "\n");
    try require(ls.len == 2);
    var values: [2][]i128 = undefined;
    for (ls, 0..) |line, i| {
        if (part == 1) values[i] = try nums(a, line) else {
            var digits: std.ArrayList(u8) = .empty;
            for (line) |c| {
                if (std.ascii.isDigit(c)) try digits.append(a, c);
            }
            values[i] = try a.alloc(i128, 1);
            values[i][0] = try number(digits.items);
        }
    }
    try require(values[0].len == values[1].len);
    var total: i128 = 1;
    for (values[0], values[1]) |t, d| {
        var lo: i128 = 0;
        var hi = @divTrunc(t, 2) + 1;
        while (lo < hi) {
            const mid = @divTrunc(lo + hi, 2);
            if (mid * (t - mid) > d) hi = mid else lo = mid + 1;
        }
        total *= @max(0, t - 2 * lo + 1);
    }
    return total;
}
fn camel(a: A, s: []const u8, part: usize) !i128 {
    const Hand = struct {
        key: [10]u8,
        bid: i128,
        fn less(_: void, x: @This(), y: @This()) bool {
            return std.mem.order(u8, &x.key, &y.key) == .lt;
        }
    };
    const order: []const u8 = if (part == 1) "23456789TJQKA" else "J23456789TQKA";
    var hands: std.ArrayList(Hand) = .empty;
    for (try split(a, s, "\n")) |line| {
        const f = try fields(a, line);
        try require(f.len == 2 and f[0].len == 5);
        var counts = [_]u8{0} ** 13;
        var key = [_]u8{0} ** 10;
        for (f[0], 0..) |c, i| {
            const n = std.mem.indexOfScalar(u8, order, c) orelse return error.InvalidCard;
            counts[n] += 1;
            key[5 + i] = @intCast(n);
        }
        const jokers = if (part == 2) counts[0] else 0;
        if (part == 2) counts[0] = 0;
        std.mem.sort(u8, &counts, {}, std.sort.desc(u8));
        counts[0] += jokers;
        @memcpy(key[0..5], counts[0..5]);
        try hands.append(a, .{ .key = key, .bid = try number(f[1]) });
    }
    std.mem.sort(Hand, hands.items, {}, Hand.less);
    var total: i128 = 0;
    for (hands.items, 1..) |h, rank| total += @as(i128, @intCast(rank)) * h.bid;
    return total;
}
const Congruence = struct { value: i128, modulus: i128 };
fn gcd(aa: i128, bb: i128) i128 {
    var x = aa;
    var y = bb;
    while (y != 0) {
        const r = @mod(x, y);
        x = y;
        y = r;
    }
    return abs(x);
}
fn crt(c: Congruence, b: i128, n: i128) ?Congruence {
    const g = gcd(c.modulus, n);
    if (@mod(b - c.value, g) != 0) return null;
    const q = @divTrunc(n, g);
    var old_r = @divTrunc(c.modulus, g);
    var r = q;
    var old_s: i128 = 1;
    var ss: i128 = 0;
    while (r != 0) {
        const d = @divTrunc(old_r, r);
        const nr = old_r - d * r;
        old_r = r;
        r = nr;
        const ns = old_s - d * ss;
        old_s = ss;
        ss = ns;
    }
    const modulus = c.modulus * q;
    const k = @mod(@divTrunc(b - c.value, g) * old_s, q);
    return .{ .value = @mod(c.value + c.modulus * k, modulus), .modulus = modulus };
}
fn atLeast(c: Congruence, minimum: i128) i128 {
    return c.value + @max(0, @divTrunc(minimum - c.value + c.modulus - 1, c.modulus)) * c.modulus;
}
fn combine(a: A, candidates: []Congruence, period: i128, residues: []i128) ![]Congruence {
    var seen = std.AutoHashMap(Congruence, void).init(a);
    var out: std.ArrayList(Congruence) = .empty;
    for (candidates) |c| for (residues) |b| {
        if (crt(c, b, period)) |v| {
            if (!seen.contains(v)) {
                try seen.put(v, {});
                try out.append(a, v);
            }
        }
    };
    return out.toOwnedSlice(a);
}
fn desert(a: A, s: []const u8, part: usize) !i128 {
    const ls = try split(a, s, "\n");
    const steps = ls[0];
    try require(steps.len > 0);
    for (steps) |c| try require(c == 'L' or c == 'R');
    var graph = std.StringHashMap([2][]const u8).init(a);
    for (ls[1..]) |line| {
        if (line.len == 0) continue;
        var tokens = std.mem.tokenizeAny(u8, line, " =(),");
        const name = tokens.next() orelse return error.InvalidNode;
        const left = tokens.next() orelse return error.InvalidNode;
        const right = tokens.next() orelse return error.InvalidNode;
        try require(tokens.next() == null);
        try graph.put(name, .{ left, right });
    }
    const Cycle = struct { mu: usize, period: usize, hits: []usize };
    var starts: std.ArrayList([]const u8) = .empty;
    if (part == 1) try starts.append(a, "AAA") else {
        var it = graph.keyIterator();
        while (it.next()) |name| {
            if (std.mem.endsWith(u8, name.*, "A")) try starts.append(a, name.*);
        }
    }
    var cycles: std.ArrayList(Cycle) = .empty;
    var threshold: usize = 0;
    for (starts.items) |start| {
        var seen = std.StringHashMap(usize).init(a);
        var hits: std.ArrayList(usize) = .empty;
        var node = start;
        var t: usize = 0;
        while (true) {
            const key = try std.fmt.allocPrint(a, "{s}:{d}", .{ node, t % steps.len });
            if (seen.get(key)) |mu| {
                try cycles.append(a, .{ .mu = mu, .period = t - mu, .hits = try hits.toOwnedSlice(a) });
                threshold = @max(threshold, mu);
                break;
            }
            try seen.put(key, t);
            if (if (part == 1) std.mem.eql(u8, node, "ZZZ") else std.mem.endsWith(u8, node, "Z")) try hits.append(a, t);
            const pair = graph.get(node) orelse return error.MissingNode;
            node = pair[@intFromBool(steps[t % steps.len] == 'R')];
            t += 1;
        }
    }
    for (0..threshold) |t| {
        var all = true;
        for (cycles.items) |c| {
            var found = false;
            for (c.hits) |h| {
                if (if (t < c.mu) t == h else h >= c.mu and @mod(@as(i128, @intCast(t)) - @as(i128, @intCast(h)), @as(i128, @intCast(c.period))) == 0) {
                    found = true;
                    break;
                }
            }
            all = all and found;
        }
        if (all) return @intCast(t);
    }
    var candidates = try a.alloc(Congruence, 1);
    candidates[0] = .{ .value = 0, .modulus = 1 };
    for (cycles.items) |c| {
        var residues: std.ArrayList(i128) = .empty;
        for (c.hits) |h| {
            if (h >= c.mu) try residues.append(a, @intCast(h % c.period));
        }
        candidates = try combine(a, candidates, @intCast(c.period), residues.items);
    }
    try require(candidates.len > 0);
    var answer: i128 = std.math.maxInt(i128);
    for (candidates) |c| answer = @min(answer, atLeast(c, @intCast(threshold)));
    return answer;
}
fn history(a: A, s: []const u8, part: usize) !i128 {
    var total: i128 = 0;
    for (try split(a, s, "\n")) |line| {
        var row = try nums(a, line);
        if (part == 2) std.mem.reverse(i128, row);
        while (row.len > 0) {
            total += row[row.len - 1];
            for (0..row.len - 1) |i| row[i] = row[i + 1] - row[i];
            row = row[0 .. row.len - 1];
        }
    }
    return total;
}
fn pipeExits(c: u8) []const usize {
    return switch (c) {
        '|' => &.{ 1, 3 },
        '-' => &.{ 0, 2 },
        'L' => &.{ 0, 3 },
        'J' => &.{ 2, 3 },
        '7' => &.{ 1, 2 },
        'F' => &.{ 0, 1 },
        else => &.{},
    };
}
fn pipes(a: A, s: []const u8, part: usize) !i128 {
    const g = try grid(a, s);
    var start: P = undefined;
    var count: usize = 0;
    for (g, 0..) |row, y| for (row, 0..) |c, x| {
        if (c == 'S') {
            start = .{ .x = @intCast(x), .y = @intCast(y) };
            count += 1;
        }
    };
    try require(count == 1);
    var connections: std.ArrayList(usize) = .empty;
    for (dirs, 0..) |d, i| {
        const p = add(start, d);
        if (inside(g, p) and std.mem.indexOfScalar(usize, pipeExits(cell(g, p)), (i + 2) % 4) != null) try connections.append(a, i);
    }
    try require(connections.items.len == 2);
    var path: std.ArrayList(P) = .empty;
    try path.append(a, start);
    var seen = std.AutoHashMap(P, void).init(a);
    try seen.put(start, {});
    var current = start;
    var previous = P{ .x = -1, .y = -1 };
    while (true) {
        const exits = if (std.meta.eql(current, start)) connections.items else pipeExits(cell(g, current));
        var next: ?P = null;
        for (exits) |d| {
            const p = add(current, dirs[d]);
            if (!std.meta.eql(p, previous)) {
                next = p;
                break;
            }
        }
        const p = next orelse return error.BrokenPipe;
        if (std.meta.eql(p, start)) break;
        try require(inside(g, p) and !seen.contains(p));
        try seen.put(p, {});
        try path.append(a, p);
        previous = current;
        current = p;
    }
    if (part == 1) return @intCast(path.items.len / 2);
    var area: i128 = 0;
    for (path.items, 0..) |p, i| {
        const q = path.items[(i + 1) % path.items.len];
        area += @as(i128, p.x) * q.y - @as(i128, p.y) * q.x;
    }
    return @divExact(abs(area) - @as(i128, @intCast(path.items.len)) + 2, 2);
}
fn galaxies(a: A, s: []const u8, part: usize) !i128 {
    const g = try grid(a, s);
    var ey: std.ArrayList(usize) = .empty;
    var ex: std.ArrayList(usize) = .empty;
    for (g, 0..) |row, y| {
        if (std.mem.indexOfScalar(u8, row, '#') == null) try ey.append(a, y);
    }
    for (0..g[0].len) |x| {
        var empty = true;
        for (g) |r| {
            if (r[x] == '#') empty = false;
        }
        if (empty) try ex.append(a, x);
    }
    const Point = struct { x: i128, y: i128 };
    var ps: std.ArrayList(Point) = .empty;
    const scale: i128 = if (part == 1) 1 else 999999;
    for (g, 0..) |r, y| for (r, 0..) |c, x| {
        if (c == '#') {
            var xx: i128 = @intCast(x);
            var yy: i128 = @intCast(y);
            for (ex.items) |e| {
                if (e < x) xx += scale;
            }
            for (ey.items) |e| {
                if (e < y) yy += scale;
            }
            try ps.append(a, .{ .x = xx, .y = yy });
        }
    };
    var total: i128 = 0;
    for (ps.items, 0..) |p, i| for (ps.items[i + 1 ..]) |q| {
        total += abs(p.x - q.x) + abs(p.y - q.y);
    };
    return total;
}
fn springVisit(pattern: []const u8, groups: []i128, i: usize, j: usize, run: usize, memo: *std.AutoHashMap([3]usize, i128)) !i128 {
    if (i == pattern.len) return @intFromBool((j == groups.len and run == 0) or (j + 1 == groups.len and run == groups[j]));
    const key = [3]usize{ i, j, run };
    if (memo.get(key)) |v| return v;
    try require(std.mem.indexOfScalar(u8, ".#?", pattern[i]) != null);
    var answer: i128 = 0;
    if (pattern[i] == '.' or pattern[i] == '?') {
        if (run == 0) answer += try springVisit(pattern, groups, i + 1, j, 0, memo) else if (j < groups.len and run == groups[j]) answer += try springVisit(pattern, groups, i + 1, j + 1, 0, memo);
    }
    if ((pattern[i] == '#' or pattern[i] == '?') and j < groups.len and run < groups[j]) answer += try springVisit(pattern, groups, i + 1, j, run + 1, memo);
    try memo.put(key, answer);
    return answer;
}
fn springs(a: A, s: []const u8, part: usize) !i128 {
    var total: i128 = 0;
    for (try split(a, s, "\n")) |line| {
        const f = try fields(a, line);
        try require(f.len == 2);
        const base = try nums(a, f[1]);
        for (base) |n| try require(n > 0);
        const n: usize = if (part == 1) 1 else 5;
        var pattern: std.ArrayList(u8) = .empty;
        var groups: std.ArrayList(i128) = .empty;
        for (0..n) |i| {
            if (i > 0) try pattern.append(a, '?');
            try pattern.appendSlice(a, f[0]);
            try groups.appendSlice(a, base);
        }
        var memo = std.AutoHashMap([3]usize, i128).init(a);
        total += try springVisit(pattern.items, groups.items, 0, 0, 0, &memo);
    }
    return total;
}
fn mirrors(a: A, s: []const u8, part: usize) !i128 {
    var total: i128 = 0;
    for (try split(a, s, "\n\n")) |block| {
        const g = try grid(a, block);
        var found: usize = 0;
        var answer: usize = 0;
        for (0..2) |axis| {
            const length = if (axis == 0) g.len else g[0].len;
            const width = if (axis == 0) g[0].len else g.len;
            for (1..length) |pivot| {
                var wrong: usize = 0;
                for (0..@min(pivot, length - pivot)) |i| for (0..width) |j| {
                    const x = if (axis == 0) g[pivot - i - 1][j] else g[j][pivot - i - 1];
                    const y = if (axis == 0) g[pivot + i][j] else g[j][pivot + i];
                    wrong += @intFromBool(x != y);
                };
                if (wrong == part - 1) {
                    found += 1;
                    answer = pivot * @as(usize, if (axis == 0) 100 else 1);
                }
            }
        }
        try require(found == 1);
        total += @intCast(answer);
    }
    return total;
}
fn tilt(g: [][]u8, d: usize) void {
    const h: i32 = @intCast(g.len);
    const w: i32 = @intCast(g[0].len);
    const dx = dirs[d].x;
    const dy = dirs[d].y;
    for (0..g.len) |iy| for (0..g[0].len) |ix| {
        const x: i32 = if (dx > 0) w - 1 - @as(i32, @intCast(ix)) else @intCast(ix);
        const y: i32 = if (dy > 0) h - 1 - @as(i32, @intCast(iy)) else @intCast(iy);
        if (g[@intCast(y)][@intCast(x)] != 'O') continue;
        var xx = x;
        var yy = y;
        while (xx + dx >= 0 and yy + dy >= 0 and xx + dx < w and yy + dy < h and g[@intCast(yy + dy)][@intCast(xx + dx)] == '.') {
            xx += dx;
            yy += dy;
        }
        g[@intCast(y)][@intCast(x)] = '.';
        g[@intCast(yy)][@intCast(xx)] = 'O';
    };
}
fn rocks(a: A, s: []const u8, part: usize) !i128 {
    const rows = try grid(a, s);
    const g = try a.alloc([]u8, rows.len);
    for (rows, 0..) |row, i| g[i] = try a.dupe(u8, row);
    if (part == 1) tilt(g, 3) else {
        var seen = std.StringHashMap(usize).init(a);
        var t: usize = 0;
        while (t < 1000000000) {
            const state = try std.mem.join(a, "", g);
            if (seen.get(state)) |old| {
                const skip = (1000000000 - t) / (t - old);
                if (skip > 0) {
                    t += skip * (t - old);
                    continue;
                }
            }
            try seen.put(state, t);
            for ([_]usize{ 3, 2, 1, 0 }) |d| tilt(g, d);
            t += 1;
        }
    }
    var total: i128 = 0;
    for (g, 0..) |row, y| for (row) |c| {
        if (c == 'O') total += @intCast(g.len - y);
    };
    return total;
}
fn holidayHash(s: []const u8) usize {
    var v: usize = 0;
    for (s) |c| v = (v + c) * 17 % 256;
    return v;
}
fn lenses(a: A, s: []const u8, part: usize) !i128 {
    const Lens = struct { label: []const u8, focal: i128 };
    var boxes = [_]std.ArrayList(Lens){.empty} ** 256;
    var total: i128 = 0;
    for (try split(a, std.mem.trim(u8, s, " \n"), ",")) |raw| {
        if (part == 1) {
            total += @intCast(holidayHash(raw));
            continue;
        }
        const minus = std.mem.endsWith(u8, raw, "-");
        const index = if (minus) raw.len - 1 else std.mem.indexOfScalar(u8, raw, '=') orelse return error.InvalidLens;
        const label = raw[0..index];
        try require(label.len > 0);
        for (label) |c| try require(std.ascii.isLower(c));
        const box = &boxes[holidayHash(label)];
        var at: ?usize = null;
        for (box.items, 0..) |v, i| {
            if (std.mem.eql(u8, v.label, label)) at = i;
        }
        if (minus) {
            if (at) |i| {
                _ = box.orderedRemove(i);
            }
        } else {
            const value = Lens{ .label = label, .focal = try number(raw[index + 1 ..]) };
            if (at) |i| box.items[i] = value else try box.append(a, value);
        }
    }
    if (part == 2) for (boxes, 1..) |box, i| for (box.items, 1..) |v, j| {
        total += @as(i128, @intCast(i)) * @as(i128, @intCast(j)) * v.focal;
    };
    return total;
}
fn beam(a: A, g: [][]const u8, start: struct { p: P, d: usize }) !i128 {
    const State = struct { p: P, d: usize };
    var pending: std.ArrayList(State) = .empty;
    try pending.append(a, .{ .p = start.p, .d = start.d });
    var seen = std.AutoHashMap(State, void).init(a);
    var lit = std.AutoHashMap(P, void).init(a);
    while (pending.pop()) |p| {
        if (!inside(g, p.p) or seen.contains(p)) continue;
        try seen.put(p, {});
        try lit.put(p.p, {});
        const c = cell(g, p.p);
        const single = [_]usize{p.d};
        const slash = [_]usize{3 - p.d};
        const backslash = [_]usize{p.d ^ 1};
        const exits: []const usize = switch (c) {
            '/' => &slash,
            '\\' => &backslash,
            '|' => if (p.d % 2 == 0) &.{ 1, 3 } else &single,
            '-' => if (p.d % 2 == 1) &.{ 0, 2 } else &single,
            '.' => &single,
            else => return error.InvalidMirror,
        };
        for (exits) |d| try pending.append(a, .{ .p = add(p.p, dirs[d]), .d = d });
    }
    return lit.count();
}
fn beams(a: A, s: []const u8, part: usize) !i128 {
    const g = try grid(a, s);
    if (part == 1) return beam(a, g, .{ .p = .{ .x = 0, .y = 0 }, .d = 0 });
    var answer: i128 = 0;
    for (0..g[0].len) |x| {
        answer = @max(answer, try beam(a, g, .{ .p = .{ .x = @intCast(x), .y = 0 }, .d = 1 }));
        answer = @max(answer, try beam(a, g, .{ .p = .{ .x = @intCast(x), .y = @intCast(g.len - 1) }, .d = 3 }));
    }
    for (0..g.len) |y| {
        answer = @max(answer, try beam(a, g, .{ .p = .{ .x = 0, .y = @intCast(y) }, .d = 0 }));
        answer = @max(answer, try beam(a, g, .{ .p = .{ .x = @intCast(g[0].len - 1), .y = @intCast(y) }, .d = 2 }));
    }
    return answer;
}
fn crucible(a: A, s: []const u8, part: usize) !i128 {
    const g = try grid(a, s);
    const minimum: usize = if (part == 1) 1 else 4;
    const maximum: usize = if (part == 1) 3 else 10;
    const State = struct { p: P, d: usize, run: usize };
    const Item = struct {
        state: State,
        cost: i128,
        fn compare(_: void, x: @This(), y: @This()) std.math.Order {
            return std.math.order(x.cost, y.cost);
        }
    };
    const start = State{ .p = .{ .x = 0, .y = 0 }, .d = 4, .run = 0 };
    var best = std.AutoHashMap(State, i128).init(a);
    try best.put(start, 0);
    var queue = std.PriorityQueue(Item, void, Item.compare).initContext({});
    try queue.push(a, .{ .state = start, .cost = 0 });
    while (queue.pop()) |item| {
        const p = item.state;
        if (best.get(p).? != item.cost) continue;
        if (p.p.x == g[0].len - 1 and p.p.y == g.len - 1 and (p.d == 4 or p.run >= minimum)) return item.cost;
        for (dirs, 0..) |dir, d| {
            if (p.d < 4 and (d == (p.d + 2) % 4 or (d != p.d and p.run < minimum))) continue;
            const run = if (d == p.d) p.run + 1 else 1;
            const q = State{ .p = add(p.p, dir), .d = d, .run = run };
            if (run > maximum or !inside(g, q.p)) continue;
            const c = cell(g, q.p);
            try require(std.ascii.isDigit(c));
            const cost = item.cost + c - '0';
            if (cost < (best.get(q) orelse std.math.maxInt(i128))) {
                try best.put(q, cost);
                try queue.push(a, .{ .state = q, .cost = cost });
            }
        }
    }
    return error.NoLegalPath;
}
fn lagoon(a: A, s: []const u8, part: usize) !i128 {
    var x: i128 = 0;
    var y: i128 = 0;
    var area: i128 = 0;
    var boundary: i128 = 0;
    for (try split(a, s, "\n")) |line| {
        const f = try fields(a, line);
        try require(f.len == 3);
        const d: usize = if (part == 1) std.mem.indexOfScalar(u8, "RDLU", f[0][0]) orelse return error.InvalidDirection else f[2][7] - '0';
        const n = if (part == 1) try number(f[1]) else try std.fmt.parseInt(i128, f[2][2..7], 16);
        try require(d < 4 and n >= 0);
        const xx = x + dirs[d].x * n;
        const yy = y + dirs[d].y * n;
        area += x * yy - y * xx;
        boundary += n;
        x = xx;
        y = yy;
    }
    try require(x == 0 and y == 0);
    return @divExact(abs(area) + boundary, 2) + 1;
}
const Rule = struct { index: ?usize, op: u8, n: i128, dest: []const u8 };
fn rangeCount(a: A, node: []const u8, bounds: [4]Range, rules: std.StringHashMap([]Rule), active: *std.StringHashMap(void), memo: *std.StringHashMap(i128)) anyerror!i128 {
    if (std.mem.eql(u8, node, "R")) return 0;
    if (std.mem.eql(u8, node, "A")) {
        var product: i128 = 1;
        for (bounds) |b| product *= b.hi - b.lo;
        return product;
    }
    const key = try std.fmt.allocPrint(a, "{s}:{any}", .{ node, bounds });
    if (memo.get(key)) |v| return v;
    if (active.contains(key)) return 0;
    try active.put(key, {});
    var remaining = bounds;
    var total: i128 = 0;
    for (rules.get(node) orelse return error.MissingWorkflow) |r| {
        const i = r.index orelse {
            total += try rangeCount(a, r.dest, remaining, rules, active, memo);
            break;
        };
        const b = remaining[i];
        const yes = if (r.op == '<') Range{ .lo = b.lo, .hi = @min(b.hi, r.n) } else Range{ .lo = @max(b.lo, r.n + 1), .hi = b.hi };
        const no = if (r.op == '<') Range{ .lo = @max(b.lo, r.n), .hi = b.hi } else Range{ .lo = b.lo, .hi = @min(b.hi, r.n + 1) };
        if (yes.lo < yes.hi) {
            var branch = remaining;
            branch[i] = yes;
            total += try rangeCount(a, r.dest, branch, rules, active, memo);
        }
        if (no.lo >= no.hi) break;
        remaining[i] = no;
    }
    _ = active.remove(key);
    try memo.put(key, total);
    return total;
}
fn workflows(a: A, s: []const u8, part: usize) !i128 {
    const blocks = try split(a, s, "\n\n");
    try require(blocks.len == 2);
    var rules = std.StringHashMap([]Rule).init(a);
    for (try split(a, blocks[0], "\n")) |line| {
        const brace = std.mem.indexOfScalar(u8, line, '{') orelse return error.InvalidWorkflow;
        var entries: std.ArrayList(Rule) = .empty;
        for (try split(a, line[brace + 1 .. line.len - 1], ",")) |raw| {
            if (std.mem.indexOfScalar(u8, raw, ':')) |colon| {
                const i = std.mem.indexOfScalar(u8, "xmas", raw[0]) orelse return error.InvalidAttribute;
                try require(raw[1] == '<' or raw[1] == '>');
                try entries.append(a, .{ .index = i, .op = raw[1], .n = try number(raw[2..colon]), .dest = raw[colon + 1 ..] });
            } else try entries.append(a, .{ .index = null, .op = 0, .n = 0, .dest = raw });
        }
        try require(entries.items.len > 0 and entries.items[entries.items.len - 1].index == null);
        try rules.put(line[0..brace], try entries.toOwnedSlice(a));
    }
    if (part == 1) {
        var total: i128 = 0;
        for (try split(a, blocks[1], "\n")) |line| {
            var values: [4]i128 = undefined;
            var found = [_]bool{false} ** 4;
            for (try split(a, std.mem.trim(u8, line, "{}"), ",")) |raw| {
                const f = try split(a, raw, "=");
                try require(f.len == 2);
                const i = std.mem.indexOfScalar(u8, "xmas", f[0][0]) orelse return error.InvalidAttribute;
                values[i] = try number(f[1]);
                found[i] = true;
            }
            for (found) |v| try require(v);
            var node: []const u8 = "in";
            var seen = std.StringHashMap(void).init(a);
            while (!std.mem.eql(u8, node, "A") and !std.mem.eql(u8, node, "R") and !seen.contains(node)) {
                try seen.put(node, {});
                const entries = rules.get(node) orelse return error.MissingWorkflow;
                for (entries) |r| {
                    if (if (r.index) |i| (if (r.op == '<') values[i] < r.n else values[i] > r.n) else true) {
                        node = r.dest;
                        break;
                    }
                }
            }
            if (std.mem.eql(u8, node, "A")) for (values) |v| {
                total += v;
            };
        }
        return total;
    }
    var active = std.StringHashMap(void).init(a);
    var memo = std.StringHashMap(i128).init(a);
    return rangeCount(a, "in", [_]Range{.{ .lo = 1, .hi = 4001 }} ** 4, rules, &active, &memo);
}
const PulseModule = struct { kind: u8 = '.', dest: []usize = &.{} };
const Network = struct { modules: []PulseModule, names: [][]const u8, broadcaster: usize, rx: usize };
fn moduleId(a: A, ids: *std.StringHashMap(usize), names: *std.ArrayList([]const u8), name: []const u8) !usize {
    if (ids.get(name)) |i| return i;
    const i = names.items.len;
    try names.append(a, name);
    try ids.put(name, i);
    return i;
}
fn network(a: A, s: []const u8) !Network {
    var ids = std.StringHashMap(usize).init(a);
    var names: std.ArrayList([]const u8) = .empty;
    const ls = try split(a, s, "\n");
    for (ls) |line| {
        const f = try split(a, line, " -> ");
        try require(f.len == 2);
        const special = f[0][0] == '%' or f[0][0] == '&';
        _ = try moduleId(a, &ids, &names, if (special) f[0][1..] else f[0]);
        for (try split(a, f[1], ", ")) |d| {
            _ = try moduleId(a, &ids, &names, d);
        }
    }
    const rx = try moduleId(a, &ids, &names, "rx");
    const ms = try a.alloc(PulseModule, names.items.len);
    @memset(ms, .{});
    for (ls) |line| {
        const f = try split(a, line, " -> ");
        const special = f[0][0] == '%' or f[0][0] == '&';
        const id = ids.get(if (special) f[0][1..] else f[0]).?;
        try require(ms[id].kind == '.');
        const ds = try split(a, f[1], ", ");
        const dest = try a.alloc(usize, ds.len);
        for (ds, 0..) |d, i| dest[i] = ids.get(d).?;
        ms[id] = .{ .kind = if (special) f[0][0] else 'b', .dest = dest };
    }
    return .{ .modules = ms, .names = try names.toOwnedSlice(a), .broadcaster = ids.get("broadcaster") orelse return error.MissingBroadcaster, .rx = rx };
}
const PulseEvent = struct { path: []usize, high: bool };
const PulseResult = struct { counts: [2]i128, events: []PulseEvent, rx: bool };
const Circuit = struct {
    flips: []bool,
    memory: [][]bool,
    net: Network,
    fn init(a: A, net: Network) !Circuit {
        const flips = try a.alloc(bool, net.modules.len);
        @memset(flips, false);
        const memory = try a.alloc([]bool, net.modules.len);
        for (net.modules, 0..) |m, i| {
            memory[i] = try a.alloc(bool, if (m.kind == '&') net.modules.len else 0);
            @memset(memory[i], false);
        }
        return .{ .flips = flips, .memory = memory, .net = net };
    }
    fn key(self: Circuit, a: A) ![]u8 {
        var out: std.ArrayList(u8) = .empty;
        for (self.net.modules, 0..) |m, i| {
            if (m.kind == '%') try out.append(a, @intFromBool(self.flips[i]));
            if (m.kind == '&') for (self.net.modules, 0..) |source, j| {
                if (std.mem.indexOfScalar(usize, source.dest, i) != null) try out.append(a, @intFromBool(self.memory[i][j]));
            };
        }
        return out.toOwnedSlice(a);
    }
    fn press(self: *Circuit, a: A, allowed: ?[]bool, gate: ?usize) !PulseResult {
        var scratch = std.heap.ArenaAllocator.init(a);
        defer scratch.deinit();
        const temp = scratch.allocator();
        const Pulse = struct { source: usize, dest: usize, high: bool, path: []usize };
        var queue: std.ArrayList(Pulse) = .empty;
        try queue.append(temp, .{ .source = self.net.modules.len, .dest = self.net.broadcaster, .high = false, .path = &.{} });
        var counts = [_]i128{ 0, 0 };
        var events: std.ArrayList(PulseEvent) = .empty;
        var rx = false;
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) {
            const p = queue.items[head];
            var high = p.high;
            counts[@intFromBool(high)] += 1;
            rx = rx or (p.dest == self.net.rx and !high);
            if (gate != null and p.dest == gate.?) {
                try events.append(a, .{ .path = try a.dupe(usize, p.path), .high = high });
                continue;
            }
            if (allowed != null and p.dest != self.net.broadcaster and !allowed.?[p.dest]) continue;
            const m = self.net.modules[p.dest];
            if (m.kind == '%') {
                if (high) continue;
                self.flips[p.dest] = !self.flips[p.dest];
                high = self.flips[p.dest];
            } else if (m.kind == '&') {
                self.memory[p.dest][p.source] = high;
                high = false;
                for (self.net.modules, 0..) |sm, source| {
                    if (std.mem.indexOfScalar(usize, sm.dest, p.dest) != null and !self.memory[p.dest][source]) high = true;
                }
            }
            for (m.dest, 0..) |d, i| {
                if (allowed == null or allowed.?[d] or (gate != null and d == gate.?)) {
                    const path = try temp.alloc(usize, p.path.len + 1);
                    @memcpy(path[0..p.path.len], p.path);
                    path[p.path.len] = i;
                    try queue.append(temp, .{ .source = p.dest, .dest = d, .high = high, .path = path });
                }
            }
        }
        return .{ .counts = counts, .events = try events.toOwnedSlice(a), .rx = rx };
    }
};
const PulseRow = struct { last: bool, events: []PulseEvent };
const PulseCycle = struct { mu: usize, period: usize, rows: []PulseRow };
fn branchCycles(a: A, net: Network) !?[]PulseCycle {
    var parents: std.ArrayList(usize) = .empty;
    for (net.modules, 0..) |m, i| {
        if (std.mem.indexOfScalar(usize, m.dest, net.rx) != null) try parents.append(a, i);
    }
    if (parents.items.len != 1 or net.modules[parents.items[0]].kind != '&') return null;
    const gate = parents.items[0];
    var sources: std.ArrayList(usize) = .empty;
    for (net.modules, 0..) |m, i| {
        if (std.mem.indexOfScalar(usize, m.dest, net.broadcaster) != null) return null;
        if (std.mem.indexOfScalar(usize, m.dest, gate) != null) {
            if (i == net.broadcaster) return null;
            try sources.append(a, i);
        }
    }
    if (sources.items.len == 0) return null;
    const used = try a.alloc(bool, net.modules.len);
    @memset(used, false);
    var branches: std.ArrayList([]bool) = .empty;
    for (sources.items) |source| {
        const branch = try a.alloc(bool, net.modules.len);
        @memset(branch, false);
        var pending: std.ArrayList(usize) = .empty;
        try pending.append(a, source);
        while (pending.pop()) |node| {
            if (node == net.broadcaster or branch[node]) continue;
            if (node == gate) return null;
            branch[node] = true;
            for (net.modules, 0..) |m, i| {
                if (std.mem.indexOfScalar(usize, m.dest, node) != null) try pending.append(a, i);
            }
        }
        for (branch, 0..) |v, i| {
            if (v and used[i]) return null;
            used[i] = used[i] or v;
        }
        try branches.append(a, branch);
    }
    var cycles: std.ArrayList(PulseCycle) = .empty;
    for (branches.items) |branch| {
        var circuit = try Circuit.init(a, net);
        var seen = std.StringHashMap(usize).init(a);
        var rows: std.ArrayList(PulseRow) = .empty;
        var last = false;
        while (true) {
            const state = try circuit.key(a);
            const key = try a.alloc(u8, state.len + 1);
            @memcpy(key[0..state.len], state);
            key[state.len] = @intFromBool(last);
            if (seen.get(key)) |mu| {
                try cycles.append(a, .{ .mu = mu, .period = rows.items.len - mu, .rows = try rows.toOwnedSlice(a) });
                break;
            }
            try seen.put(key, rows.items.len);
            const result = try circuit.press(a, branch, gate);
            try rows.append(a, .{ .last = last, .events = result.events });
            if (result.events.len > 0) last = result.events[result.events.len - 1].high;
        }
    }
    return try cycles.toOwnedSlice(a);
}
fn pathCompare(x: []usize, y: []usize) std.math.Order {
    if (x.len != y.len) return std.math.order(x.len, y.len);
    return std.mem.order(usize, x, y);
}
fn pulses(a: A, s: []const u8, part: usize) !i128 {
    const net = try network(a, s);
    var circuit = try Circuit.init(a, net);
    if (part == 1) {
        var counts = [_]i128{ 0, 0 };
        for (0..1000) |_| {
            const r = try circuit.press(a, null, null);
            for (0..2) |i| counts[i] += r.counts[i];
        }
        return counts[0] * counts[1];
    }
    if (try branchCycles(a, net)) |cycles| {
        var threshold: usize = 1;
        var keys: std.ArrayList([]usize) = .empty;
        var seen_keys = std.StringHashMap(void).init(a);
        for (cycles) |c| {
            threshold = @max(threshold, c.mu + 1);
            for (c.rows[c.mu..]) |row| for (row.events) |e| {
                if (e.high) {
                    const key = try std.fmt.allocPrint(a, "{any}", .{e.path});
                    if (!seen_keys.contains(key)) {
                        try seen_keys.put(key, {});
                        try keys.append(a, e.path);
                    }
                }
            };
        }
        for (1..threshold) |t| {
            if ((try circuit.press(a, null, null)).rx) return @intCast(t);
        }
        const Allowed = struct { period: i128, residues: []i128, triggers: []i128 };
        var answer: ?i128 = null;
        for (keys.items) |key| {
            var all: std.ArrayList(Allowed) = .empty;
            for (cycles) |c| {
                var residues: std.ArrayList(i128) = .empty;
                var triggers: std.ArrayList(i128) = .empty;
                for (c.mu..c.mu + c.period) |i| {
                    const row = c.rows[i];
                    var last = row.last;
                    for (row.events) |e| {
                        const comparison = pathCompare(e.path, key);
                        if (comparison != .gt) last = e.high;
                        if (comparison == .eq and e.high) try triggers.append(a, @intCast((i + 1) % c.period));
                    }
                    if (last) try residues.append(a, @intCast((i + 1) % c.period));
                }
                try all.append(a, .{ .period = @intCast(c.period), .residues = try residues.toOwnedSlice(a), .triggers = try triggers.toOwnedSlice(a) });
            }
            for (0..cycles.len) |pivot| {
                var candidates = try a.alloc(Congruence, 1);
                candidates[0] = .{ .value = 0, .modulus = 1 };
                for (all.items, 0..) |c, i| {
                    var residues: std.ArrayList(i128) = .empty;
                    for (c.residues) |r| {
                        if (i != pivot or std.mem.indexOfScalar(i128, c.triggers, r) != null) try residues.append(a, r);
                    }
                    candidates = try combine(a, candidates, c.period, residues.items);
                }
                for (candidates) |c| {
                    const t = atLeast(c, @intCast(threshold));
                    answer = if (answer) |old| @min(old, t) else t;
                }
            }
        }
        return answer orelse error.RxNeverLow;
    }
    var seen = std.StringHashMap(void).init(a);
    var t: i128 = 0;
    while (true) {
        const key = try circuit.key(a);
        if (seen.contains(key)) return error.RxNeverLow;
        try seen.put(key, {});
        t += 1;
        if ((try circuit.press(a, null, null)).rx) return t;
    }
}
const GardenLabels = struct {
    distances: []i32,
    side: i32,
    offset: i32,
    n: i32,
    k: i32,
    fn index(self: @This(), p: P) usize {
        return @intCast((p.y + self.offset) * self.side + p.x + self.offset);
    }
    fn get(self: @This(), p: P) i32 {
        return self.distances[self.index(p)];
    }
    fn label(self: @This(), p: P) i32 {
        const xx = @mod(p.x, self.n);
        const yy = @mod(p.y, self.n);
        const tx = @divExact(p.x - xx, self.n);
        const ty = @divExact(p.y - yy, self.n);
        const cx = std.math.clamp(tx, -self.k, self.k);
        const cy = std.math.clamp(ty, -self.k, self.k);
        const d = self.get(.{ .x = cx * self.n + xx, .y = cy * self.n + yy });
        return if (d < 0) -1 else d + self.n * (@as(i32, @intCast(@abs(tx - cx))) + @as(i32, @intCast(@abs(ty - cy))));
    }
};
fn gardenWalk(a: A, g: [][]const u8, start: P, steps: i32, infinite: bool) !i128 {
    const n: i32 = @intCast(g.len);
    const w: i32 = @intCast(g[0].len);
    var open = false;
    for (dirs) |dir| {
        const q = add(start, dir);
        if ((infinite or inside(g, q)) and g[@intCast(@mod(q.y, n))][@intCast(@mod(q.x, w))] != '#') open = true;
    }
    if (steps > 0 and !open) return 0;
    var distances = std.AutoHashMap(P, i32).init(a);
    try distances.put(start, 0);
    var queue: std.ArrayList(P) = .empty;
    try queue.append(a, start);
    var head: usize = 0;
    var total: i128 = 0;
    while (head < queue.items.len) : (head += 1) {
        const p = queue.items[head];
        const d = distances.get(p).?;
        total += @intFromBool(@mod(d, 2) == @mod(steps, 2));
        if (d < steps) for (dirs) |dir| {
            const q = add(p, dir);
            if ((infinite or inside(g, q)) and g[@intCast(@mod(q.y, n))][@intCast(@mod(q.x, w))] != '#' and !distances.contains(q)) {
                try distances.put(q, d + 1);
                try queue.append(a, q);
            }
        };
    }
    return total;
}
pub fn garden(a: A, s: []const u8, steps: i32, infinite: bool) !i128 {
    const g = try grid(a, s);
    const n: i32 = @intCast(g.len);
    const w: i32 = @intCast(g[0].len);
    var starts: std.ArrayList(P) = .empty;
    for (g, 0..) |row, y| for (row, 0..) |c, x| {
        try require(c == '.' or c == '#' or c == 'S');
        if (c == 'S') try starts.append(a, .{ .x = @intCast(x), .y = @intCast(y) });
    };
    try require(starts.items.len == 1);
    const start = starts.items[0];
    if (!infinite or steps <= 200 or n != w) return gardenWalk(a, g, start, steps, infinite);
    var open = false;
    for (dirs) |dir| {
        const q = add(start, dir);
        if (g[@intCast(@mod(q.y, n))][@intCast(@mod(q.x, w))] != '#') open = true;
    }
    if (!open and steps > 0) return 0;
    var k: i32 = 1;
    while (k <= 4) : (k += 1) {
        const radius = (k + 2) * n;
        const side = (2 * k + 5) * n;
        const distances = try a.alloc(i32, @intCast(side * side));
        @memset(distances, -1);
        const labels = GardenLabels{ .distances = distances, .side = side, .offset = radius, .n = n, .k = k };
        var queue: std.ArrayList(P) = .empty;
        try queue.append(a, start);
        distances[labels.index(start)] = 0;
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) {
            const p = queue.items[head];
            for (dirs) |dir| {
                const q = add(p, dir);
                if (q.x >= -radius and q.y >= -radius and q.x < radius + n and q.y < radius + n and g[@intCast(@mod(q.y, n))][@intCast(@mod(q.x, n))] != '#' and labels.get(q) < 0) {
                    distances[labels.index(q)] = labels.get(p) + 1;
                    try queue.append(a, q);
                }
            }
        }
        var valid = true;
        var ty = -k - 1;
        while (ty <= k + 1) : (ty += 1) {
            var tx = -k - 1;
            while (tx <= k + 1) : (tx += 1) {
                for (g, 0..) |row, yy| for (row, 0..) |c, xx| {
                    if (c == '#') continue;
                    const p = P{ .x = tx * n + @as(i32, @intCast(xx)), .y = ty * n + @as(i32, @intCast(yy)) };
                    const d = labels.label(p);
                    var descending = std.meta.eql(p, start) and d == 0;
                    for (dirs) |dir| {
                        const q = add(p, dir);
                        if (g[@intCast(@mod(q.y, n))][@intCast(@mod(q.x, n))] == '#') continue;
                        const v = labels.label(q);
                        if (d < 0) valid = valid and v < 0 else {
                            valid = valid and v >= 0 and @abs(v - d) <= 1;
                            descending = descending or (d > 0 and v == d - 1);
                        }
                    }
                    if (d >= 0) valid = valid and descending;
                };
            }
        }
        if (!valid) continue;
        var total: i128 = 0;
        ty = -k;
        while (ty <= k) : (ty += 1) {
            var tx = -k;
            while (tx <= k) : (tx += 1) {
                const dimensions = @as(usize, @intFromBool(@abs(tx) == k)) + @intFromBool(@abs(ty) == k);
                for (g, 0..) |row, y| for (row, 0..) |_, x| {
                    const d = labels.get(.{ .x = tx * n + @as(i32, @intCast(x)), .y = ty * n + @as(i32, @intCast(y)) });
                    if (d < 0 or d > steps) continue;
                    if (dimensions == 0) {
                        total += @intFromBool(@mod(steps - d, 2) == 0);
                        continue;
                    }
                    const limit = @divTrunc(steps - d, n);
                    const first: i32 = if (@mod(n, 2) == 0) 0 else @mod(steps - d, 2);
                    const stride: i32 = if (@mod(n, 2) == 0) 1 else 2;
                    if (@mod(n, 2) == 0 and @mod(steps - d, 2) != 0) continue;
                    const count: i128 = if (limit < first) 0 else @divTrunc(limit - first, stride) + 1;
                    total += if (dimensions == 1) count else count * (first + 1) + @divExact(@as(i128, stride) * count * (count - 1), 2);
                };
            }
        }
        return total;
    }
    return gardenWalk(a, g, start, steps, infinite);
}
fn bricks(a: A, s: []const u8, part: usize) !i128 {
    const Brick = struct {
        v: []i128,
        fn less(_: void, x: @This(), y: @This()) bool {
            return x.v[2] < y.v[2];
        }
    };
    var bs: std.ArrayList(Brick) = .empty;
    for (try split(a, s, "\n")) |l| {
        const v = try nums(a, l);
        try require(v.len == 6 and v[0] <= v[3] and v[1] <= v[4] and v[2] >= 1 and v[2] <= v[5]);
        try bs.append(a, .{ .v = v });
    }
    std.mem.sort(Brick, bs.items, {}, Brick.less);
    const Top = struct { height: i128, brick: usize };
    var top = std.AutoHashMap([2]i128, Top).init(a);
    const parents = try a.alloc([]usize, bs.items.len);
    const children = try a.alloc(std.ArrayList(usize), bs.items.len);
    @memset(children, .empty);
    for (bs.items, 0..) |brick, i| {
        const b = brick.v;
        var cells: std.ArrayList([2]i128) = .empty;
        var height: i128 = 0;
        var x = b[0];
        while (x <= b[3]) : (x += 1) {
            var y = b[1];
            while (y <= b[4]) : (y += 1) {
                const p = [2]i128{ x, y };
                try cells.append(a, p);
                if (top.get(p)) |v| height = @max(height, v.height);
            }
        }
        var support = std.AutoHashMap(usize, void).init(a);
        for (cells.items) |p| {
            if (top.get(p)) |v| {
                if (v.height == height) try support.put(v.brick, {});
            }
        }
        var ps: std.ArrayList(usize) = .empty;
        var it = support.keyIterator();
        while (it.next()) |p| {
            try ps.append(a, p.*);
            try children[p.*].append(a, i);
        }
        parents[i] = try ps.toOwnedSlice(a);
        for (cells.items) |p| try top.put(p, .{ .height = height + b[5] - b[2] + 1, .brick = i });
    }
    var total: i128 = 0;
    for (bs.items, 0..) |_, i| {
        if (part == 1) {
            var safe = true;
            for (children[i].items) |c| safe = safe and parents[c].len > 1;
            total += @intFromBool(safe);
        } else {
            const fallen = try a.alloc(bool, bs.items.len);
            @memset(fallen, false);
            fallen[i] = true;
            var pending: std.ArrayList(usize) = .empty;
            try pending.appendSlice(a, children[i].items);
            var head: usize = 0;
            while (head < pending.items.len) : (head += 1) {
                const b = pending.items[head];
                if (fallen[b]) continue;
                var all = true;
                for (parents[b]) |p| all = all and fallen[p];
                if (all) {
                    fallen[b] = true;
                    total += 1;
                    try pending.appendSlice(a, children[b].items);
                }
            }
        }
    }
    return total;
}
fn hikeNeighbours(g: [][]const u8, p: P, slopes: bool, out: *[4]P) usize {
    const forced = std.mem.indexOfScalar(u8, ">v<^", cell(g, p));
    var n: usize = 0;
    for (dirs, 0..) |dir, d| {
        if (slopes and forced != null and d != forced.?) continue;
        const q = add(p, dir);
        if (inside(g, q) and cell(g, q) != '#') {
            out[n] = q;
            n += 1;
        }
    }
    return n;
}
const HikeEdge = struct { node: usize, distance: i128 };
fn longest(node: usize, end: usize, graph: []std.ArrayList(HikeEdge), visited: []bool) i128 {
    if (node == end) return 0;
    var best: i128 = -1;
    for (graph[node].items) |e| {
        if (!visited[e.node]) {
            visited[e.node] = true;
            const tail = longest(e.node, end, graph, visited);
            visited[e.node] = false;
            if (tail >= 0) best = @max(best, e.distance + tail);
        }
    }
    return best;
}
fn hike(a: A, s: []const u8, part: usize) !i128 {
    const g = try grid(a, s);
    const start = P{ .x = @intCast(std.mem.indexOfScalar(u8, g[0], '.') orelse return error.InvalidEntrance), .y = 0 };
    const end = P{ .x = @intCast(std.mem.indexOfScalar(u8, g[g.len - 1], '.') orelse return error.InvalidExit), .y = @intCast(g.len - 1) };
    var nodes = std.AutoHashMap(P, usize).init(a);
    var positions: std.ArrayList(P) = .empty;
    for (g, 0..) |row, y| for (row, 0..) |c, x| {
        if (c == '#') continue;
        const p = P{ .x = @intCast(x), .y = @intCast(y) };
        var ns: [4]P = undefined;
        if (std.meta.eql(p, start) or std.meta.eql(p, end) or hikeNeighbours(g, p, false, &ns) != 2) {
            try nodes.put(p, positions.items.len);
            try positions.append(a, p);
        }
    };
    const graph = try a.alloc(std.ArrayList(HikeEdge), positions.items.len);
    @memset(graph, .empty);
    for (positions.items, 0..) |node, i| {
        var ns: [4]P = undefined;
        const n = hikeNeighbours(g, node, part == 1, &ns);
        for (ns[0..n]) |next| {
            var previous = node;
            var current = next;
            var distance: i128 = 1;
            var seen = std.AutoHashMap(P, void).init(a);
            try seen.put(node, {});
            while (!nodes.contains(current)) {
                if (seen.contains(current)) break;
                try seen.put(current, {});
                var exits: [4]P = undefined;
                const count = hikeNeighbours(g, current, part == 1, &exits);
                var good: ?P = null;
                var alternatives: usize = 0;
                for (exits[0..count]) |p| {
                    if (!std.meta.eql(p, previous)) {
                        good = p;
                        alternatives += 1;
                    }
                }
                if (alternatives != 1) break;
                previous = current;
                current = good.?;
                distance += 1;
            }
            if (nodes.get(current)) |j| {
                if (j != i) try graph[i].append(a, .{ .node = j, .distance = distance });
            }
        }
    }
    const visited = try a.alloc(bool, graph.len);
    @memset(visited, false);
    visited[nodes.get(start).?] = true;
    const answer = longest(nodes.get(start).?, nodes.get(end).?, graph, visited);
    try require(answer >= 0);
    return answer;
}
const Wide = i512;
const Big = std.math.big.int.Managed;
fn bigNew(a: A) Big {
    return Big.init(a) catch @panic("allocation failed");
}
const Rat = struct {
    n: Big,
    d: Big,
    fn normal(n0: Big, d0: Big) Rat {
        var n = n0;
        var d = d0;
        defer n.deinit();
        defer d.deinit();
        std.debug.assert(d.toConst().orderAgainstScalar(0) != .eq);
        if (!d.isPositive()) {
            n.negate();
            d.negate();
        }
        var g = bigNew(n.allocator);
        defer g.deinit();
        g.gcd(&n, &d) catch @panic("allocation failed");
        var numerator = bigNew(n.allocator);
        var denominator = bigNew(n.allocator);
        var remainder = bigNew(n.allocator);
        defer remainder.deinit();
        numerator.divTrunc(&remainder, &n, &g) catch @panic("allocation failed");
        denominator.divTrunc(&remainder, &d, &g) catch @panic("allocation failed");
        return .{ .n = numerator, .d = denominator };
    }
    fn integer(a: A, n: Wide) Rat {
        return .{ .n = Big.initSet(a, n) catch @panic("allocation failed"), .d = Big.initSet(a, 1) catch @panic("allocation failed") };
    }
    fn plus(x: Rat, y: Rat) Rat {
        var left = bigNew(x.n.allocator);
        var right = bigNew(x.n.allocator);
        defer left.deinit();
        defer right.deinit();
        left.mul(&x.n, &y.d) catch @panic("allocation failed");
        right.mul(&y.n, &x.d) catch @panic("allocation failed");
        var n = bigNew(x.n.allocator);
        var d = bigNew(x.n.allocator);
        n.add(&left, &right) catch @panic("allocation failed");
        d.mul(&x.d, &y.d) catch @panic("allocation failed");
        return normal(n, d);
    }
    fn minus(x: Rat, y: Rat) Rat {
        var negated = y;
        negated.n.negate();
        return plus(x, negated);
    }
    fn times(x: Rat, y: Rat) Rat {
        var n = bigNew(x.n.allocator);
        var d = bigNew(x.n.allocator);
        n.mul(&x.n, &y.n) catch @panic("allocation failed");
        d.mul(&x.d, &y.d) catch @panic("allocation failed");
        return normal(n, d);
    }
    fn divide(x: Rat, y: Rat) Rat {
        return times(x, .{ .n = y.d, .d = y.n });
    }
    fn equal(x: Rat, y: Rat) bool {
        return Big.order(x.n, y.n) == .eq and Big.order(x.d, y.d) == .eq;
    }
    fn zero(x: Rat) bool {
        return x.n.toConst().orderAgainstScalar(0) == .eq;
    }
    fn negative(x: Rat) bool {
        return !x.n.isPositive() and !x.zero();
    }
};
fn hail(a: A, s: []const u8) ![][6]Wide {
    var out: std.ArrayList([6]Wide) = .empty;
    for (try split(a, s, "\n")) |line| {
        const ns = try nums(a, line);
        try require(ns.len == 6);
        var row: [6]Wide = undefined;
        for (ns, 0..) |n, i| row[i] = n;
        try out.append(a, row);
    }
    return out.toOwnedSlice(a);
}
pub fn intersections(a: A, s: []const u8, lo: i128, hi: i128) !i128 {
    const stones = try hail(a, s);
    var total: i128 = 0;
    for (stones, 0..) |p, i| for (stones[i + 1 ..]) |q| {
        var det = p[3] * q[4] - p[4] * q[3];
        if (det == 0) continue;
        const dx = q[0] - p[0];
        const dy = q[1] - p[1];
        var t = dx * q[4] - dy * q[3];
        var u = dx * p[4] - dy * p[3];
        if (det < 0) {
            det = -det;
            t = -t;
            u = -u;
        }
        var ok = t >= 0 and u >= 0;
        for (0..2) |k| {
            const value_xy = p[k] * det + t * p[k + 3];
            ok = ok and lo * det <= value_xy and value_xy <= hi * det;
        }
        total += @intFromBool(ok);
    };
    return total;
}
fn cross(x: [3]Wide, y: [3]Wide) [3]Wide {
    var out: [3]Wide = undefined;
    for (0..3) |i| out[i] = x[(i + 1) % 3] * y[(i + 2) % 3] - x[(i + 2) % 3] * y[(i + 1) % 3];
    return out;
}
fn rock(a: A, s: []const u8) !i128 {
    const stones = try hail(a, s);
    try require(stones.len >= 3);
    const p = stones[0][0..3].*;
    const v = stones[0][3..6].*;
    var basis: [6]?[7]Rat = .{null} ** 6;
    for (stones[1..]) |stone| {
        const q = stone[0..3].*;
        const w = stone[3..6].*;
        var dv: [3]Wide = undefined;
        var dp: [3]Wide = undefined;
        var rhs: [3]Wide = undefined;
        const pv = cross(p, v);
        const qw = cross(q, w);
        for (0..3) |i| {
            dv[i] = v[i] - w[i];
            dp[i] = p[i] - q[i];
            rhs[i] = pv[i] - qw[i];
        }
        var columns: [6][3]Wide = undefined;
        for (0..6) |j| {
            var unit = [_]Wide{0} ** 3;
            unit[j % 3] = 1;
            columns[j] = if (j < 3) cross(unit, dv) else cross(dp, unit);
        }
        for (0..3) |c| {
            var row: [7]Rat = undefined;
            for (0..6) |j| row[j] = Rat.integer(a, columns[j][c]);
            row[6] = Rat.integer(a, rhs[c]);
            for (basis, 0..) |maybe_known, pivot| {
                if (maybe_known) |known| {
                    const factor = row[pivot];
                    for (0..7) |j| row[j] = Rat.minus(row[j], Rat.times(factor, known[j]));
                }
            }
            var pivot: ?usize = null;
            for (0..6) |j| {
                if (!row[j].zero()) {
                    pivot = j;
                    break;
                }
            }
            if (pivot) |k| {
                const divisor = row[k];
                for (&row) |*r| r.* = Rat.divide(r.*, divisor);
                basis[k] = row;
            } else try require(row[6].zero());
        }
    }
    for (basis) |b| try require(b != null);
    var answer = [_]Rat{Rat.integer(a, 0)} ** 6;
    var index: usize = 6;
    while (index > 0) {
        index -= 1;
        answer[index] = basis[index].?[6];
        for (index + 1..6) |j| answer[index] = Rat.minus(answer[index], Rat.times(basis[index].?[j], answer[j]));
    }
    for (stones) |stone| {
        var time = Rat.integer(a, 0);
        for (0..3) |i| {
            if (!Rat.equal(answer[i + 3], Rat.integer(a, stone[i + 3]))) {
                time = Rat.divide(Rat.minus(answer[i], Rat.integer(a, stone[i])), Rat.minus(Rat.integer(a, stone[i + 3]), answer[i + 3]));
                break;
            }
        }
        try require(!time.negative());
        for (0..3) |i| try require(Rat.equal(Rat.plus(answer[i], Rat.times(time, answer[i + 3])), Rat.plus(Rat.integer(a, stone[i]), Rat.times(time, Rat.integer(a, stone[i + 3])))));
    }
    const total = Rat.plus(Rat.plus(answer[0], answer[1]), answer[2]);
    try require(total.d.toConst().orderAgainstScalar(1) == .eq);
    return total.n.toInt(i128);
}
fn cut(a: A, s: []const u8) !i128 {
    var ids = std.StringHashMap(usize).init(a);
    var names: std.ArrayList([]const u8) = .empty;
    var edges = std.AutoHashMap([2]usize, void).init(a);
    for (try split(a, s, "\n")) |line| {
        const f = try split(a, line, ":");
        try require(f.len == 2);
        const x = try moduleId(a, &ids, &names, f[0]);
        for (try fields(a, f[1])) |raw| {
            const y = try moduleId(a, &ids, &names, raw);
            if (x != y) try edges.put(.{ @min(x, y), @max(x, y) }, {});
        }
    }
    const n = names.items.len;
    try require(n > 1);
    const weights = try a.alloc(i128, n * n);
    @memset(weights, 0);
    var it = edges.keyIterator();
    while (it.next()) |e| {
        weights[e[0] * n + e[1]] += 1;
        weights[e[1] * n + e[0]] += 1;
    }
    const sizes = try a.alloc(i128, n);
    @memset(sizes, 1);
    var vertices: std.ArrayList(usize) = .empty;
    for (0..n) |i| try vertices.append(a, i);
    var best: i128 = std.math.maxInt(i128);
    var answer: i128 = 0;
    while (vertices.items.len > 1) {
        const used = try a.alloc(bool, n);
        @memset(used, false);
        const connection = try a.alloc(i128, n);
        @memset(connection, 0);
        var previous: usize = 0;
        for (0..vertices.items.len) |phase| {
            var selected: ?usize = null;
            for (vertices.items) |v| {
                if (!used[v] and (selected == null or connection[v] > connection[selected.?])) selected = v;
            }
            const v = selected.?;
            used[v] = true;
            if (phase == vertices.items.len - 1) {
                if (connection[v] < best) {
                    best = connection[v];
                    answer = sizes[v] * (@as(i128, @intCast(n)) - sizes[v]);
                }
                for (vertices.items) |j| {
                    if (j != previous and j != v) {
                        weights[previous * n + j] += weights[v * n + j];
                        weights[j * n + previous] = weights[previous * n + j];
                    }
                }
                sizes[previous] += sizes[v];
                _ = vertices.orderedRemove(std.mem.indexOfScalar(usize, vertices.items, v).?);
                break;
            }
            previous = v;
            for (vertices.items) |j| {
                if (!used[j]) connection[j] += weights[v * n + j];
            }
        }
    }
    return answer;
}
