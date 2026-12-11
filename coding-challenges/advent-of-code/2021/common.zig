const std = @import("std");
const Allocator = std.mem.Allocator;
const Point2 = [2]i64;
const Point3 = [3]i64;
const Set2 = std.AutoHashMap(Point2, void);

fn require(ok: bool) !void {
    if (!ok) return error.InvalidInput;
}
fn eql(a: []const u8, b: []const u8) bool {
    return std.mem.eql(u8, a, b);
}
fn lines(a: Allocator, s: []const u8) ![]const []const u8 {
    var out: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, s, '\n');
    while (it.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len > 0) try out.append(a, line);
    }
    return out.toOwnedSlice(a);
}
fn decimal(comptime T: type, s: []const u8) !T {
    try require(s.len > 0);
    const start: usize = if (s[0] == '-' or s[0] == '+') 1 else 0;
    try require(start < s.len);
    for (s[start..]) |c| try require(std.ascii.isDigit(c));
    return std.fmt.parseInt(T, s, 10);
}
fn csv(a: Allocator, s: []const u8) ![]i64 {
    var out: std.ArrayList(i64) = .empty;
    var it = std.mem.splitScalar(u8, std.mem.trim(u8, s, &std.ascii.whitespace), ',');
    while (it.next()) |word| try out.append(a, try decimal(i64, std.mem.trim(u8, word, &std.ascii.whitespace)));
    return out.toOwnedSlice(a);
}
fn interval(s: []const u8) ![2]i64 {
    var it = std.mem.splitSequence(u8, s, "..");
    const lo = try decimal(i64, it.next() orelse return error.InvalidInput);
    const hi = try decimal(i64, it.next() orelse return error.InvalidInput);
    try require(it.next() == null and lo <= hi);
    return .{ lo, hi };
}
fn digitGrid(a: Allocator, s: []const u8) ![][]u8 {
    const rows = try lines(a, s);
    try require(rows.len > 0 and rows[0].len > 0);
    const result = try a.alloc([]u8, rows.len);
    for (rows, 0..) |row, y| {
        try require(row.len == rows[0].len);
        result[y] = try a.alloc(u8, row.len);
        for (row, 0..) |c, x| {
            try require(std.ascii.isDigit(c));
            result[y][x] = c - '0';
        }
    }
    return result;
}
fn adjacent(y: usize, x: usize, h: usize, w: usize, out: *[4][2]usize) []const [2]usize {
    var n: usize = 0;
    if (y > 0) {
        out[n] = .{ y - 1, x };
        n += 1;
    }
    if (x > 0) {
        out[n] = .{ y, x - 1 };
        n += 1;
    }
    if (y + 1 < h) {
        out[n] = .{ y + 1, x };
        n += 1;
    }
    if (x + 1 < w) {
        out[n] = .{ y, x + 1 };
        n += 1;
    }
    return out[0..n];
}
fn day01(a: Allocator, s: []const u8, part: u8) !i128 {
    const rows = try lines(a, s);
    const values = try a.alloc(i64, rows.len);
    for (rows, 0..) |row, i| values[i] = try decimal(i64, row);
    const gap: usize = if (part == 1) 1 else 3;
    var count: i128 = 0;
    var i = gap;
    while (i < values.len) : (i += 1) {
        if (values[i] > values[i - gap]) count += 1;
    }
    return count;
}
fn day02(a: Allocator, s: []const u8, part: u8) !i128 {
    var x: i128 = 0;
    var y: i128 = 0;
    var aim: i128 = 0;
    for (try lines(a, s)) |line| {
        var it = std.mem.tokenizeAny(u8, line, " \t");
        const op = it.next() orelse return error.InvalidInput;
        const n = try decimal(i128, it.next() orelse return error.InvalidInput);
        try require(n >= 0 and it.next() == null);
        if (eql(op, "forward")) {
            x += n;
            if (part == 2) y += aim * n;
        } else if (eql(op, "down")) {
            if (part == 1) y += n else aim += n;
        } else if (eql(op, "up")) {
            if (part == 1) y -= n else aim -= n;
        } else return error.InvalidInput;
    }
    return x * y;
}
fn rating(a: Allocator, rows: []const []const u8, oxygen: bool) !i128 {
    var keep: std.ArrayList([]const u8) = .empty;
    try keep.appendSlice(a, rows);
    for (0..rows[0].len) |i| {
        if (keep.items.len == 1) break;
        var ones: usize = 0;
        for (keep.items) |row| {
            if (row[i] == '1') ones += 1;
        }
        const bit: u8 = if (ones == 0) '0' else if (ones == keep.items.len or (ones * 2 >= keep.items.len) == oxygen) '1' else '0';
        var n: usize = 0;
        for (keep.items) |row| {
            if (row[i] == bit) {
                keep.items[n] = row;
                n += 1;
            }
        }
        keep.items.len = n;
    }
    try require(keep.items.len > 0);
    for (keep.items) |row| try require(eql(row, keep.items[0]));
    return std.fmt.parseInt(i128, keep.items[0], 2);
}
fn day03(a: Allocator, s: []const u8, part: u8) !i128 {
    const rows = try lines(a, s);
    try require(rows.len > 0 and rows[0].len > 0 and rows[0].len <= 63);
    for (rows) |row| {
        try require(row.len == rows[0].len);
        for (row) |c| try require(c == '0' or c == '1');
    }
    if (part == 2) return try rating(a, rows, true) * try rating(a, rows, false);
    var gamma: i128 = 0;
    for (0..rows[0].len) |i| {
        var n: usize = 0;
        for (rows) |row| {
            if (row[i] == '1') n += 1;
        }
        gamma = gamma * 2 + @as(i128, @intFromBool(n * 2 >= rows.len));
    }
    return gamma * (((@as(i128, 1) << @intCast(rows[0].len)) - 1) ^ gamma);
}
fn day04(a: Allocator, s: []const u8, part: u8) !i128 {
    const rows = try lines(a, s);
    try require(rows.len > 1);
    const draws = try csv(a, rows[0]);
    for (draws) |v| try require(v >= 0);
    var values: std.ArrayList(i64) = .empty;
    for (rows[1..]) |row| {
        var it = std.mem.tokenizeAny(u8, row, " \t");
        var n: usize = 0;
        while (it.next()) |word| {
            const v = try decimal(i64, word);
            try require(v >= 0);
            try values.append(a, v);
            n += 1;
        }
        try require(n == 5);
    }
    try require(values.items.len > 0 and values.items.len % 25 == 0);
    const marked = try a.alloc(bool, values.items.len);
    @memset(marked, false);
    const won = try a.alloc(bool, values.items.len / 25);
    @memset(won, false);
    var last: ?i128 = null;
    for (draws) |draw| {
        for (won, 0..) |*win, board| {
            if (win.*) continue;
            const offset = board * 25;
            for (0..25) |j| {
                if (values.items[offset + j] == draw) marked[offset + j] = true;
            }
            var complete = false;
            for (0..5) |r| {
                var row = true;
                var col = true;
                for (0..5) |c| {
                    row = row and marked[offset + r * 5 + c];
                    col = col and marked[offset + c * 5 + r];
                }
                complete = complete or row or col;
            }
            if (complete) {
                win.* = true;
                var sum: i128 = 0;
                for (0..25) |j| {
                    if (!marked[offset + j]) sum += values.items[offset + j];
                }
                last = sum * draw;
                if (part == 1) return last.?;
            }
        }
    }
    for (won) |w| try require(w);
    return last orelse error.NoWinner;
}
fn sign(x: i64) i64 {
    return if (x > 0) 1 else if (x < 0) -1 else 0;
}
fn day05(a: Allocator, s: []const u8, part: u8) !i128 {
    var counts = std.AutoHashMap(Point2, usize).init(a);
    for (try lines(a, s)) |line| {
        var sides = std.mem.splitSequence(u8, line, " -> ");
        const left = try csv(a, sides.next() orelse return error.InvalidInput);
        const right = try csv(a, sides.next() orelse return error.InvalidInput);
        try require(sides.next() == null and left.len == 2 and right.len == 2);
        const v = [4]i64{ left[0], left[1], right[0], right[1] };
        const dx = v[2] - v[0];
        const dy = v[3] - v[1];
        if (dx != 0 and dy != 0) {
            if (part == 1) continue;
            try require(@abs(dx) == @abs(dy));
        }
        var i: i64 = 0;
        const length: i64 = @intCast(@max(@abs(dx), @abs(dy)));
        while (i <= length) : (i += 1) {
            const entry = try counts.getOrPut(.{ v[0] + sign(dx) * i, v[1] + sign(dy) * i });
            if (!entry.found_existing) entry.value_ptr.* = 0;
            entry.value_ptr.* += 1;
        }
    }
    var total: i128 = 0;
    var it = counts.valueIterator();
    while (it.next()) |n| {
        if (n.* >= 2) total += 1;
    }
    return total;
}
fn fish(a: Allocator, s: []const u8, days: usize) !i128 {
    var counts = [_]i128{0} ** 9;
    for (try csv(a, s)) |n| {
        try require(n >= 0 and n <= 8);
        counts[@intCast(n)] += 1;
    }
    for (0..days) |_| {
        const births = counts[0];
        for (0..8) |i| counts[i] = counts[i + 1];
        counts[8] = births;
        counts[6] += births;
    }
    var sum: i128 = 0;
    for (counts) |n| sum += n;
    return sum;
}
fn crabCost(values: []const i64, pos: i128, part: u8) i128 {
    var total: i128 = 0;
    for (values) |v| {
        const d: i128 = @intCast(@abs(@as(i128, v) - pos));
        total += if (part == 1) d else @divTrunc(d * (d + 1), 2);
    }
    return total;
}
fn day07(a: Allocator, s: []const u8, part: u8) !i128 {
    const values = try csv(a, s);
    try require(values.len > 0);
    std.mem.sort(i64, values, {}, std.sort.asc(i64));
    if (part == 1) return crabCost(values, values[values.len / 2], part);
    var sum: i128 = 0;
    for (values) |v| sum += v;
    const mean = @divFloor(sum, @as(i128, @intCast(values.len)));
    return @min(crabCost(values, mean, part), crabCost(values, mean + 1, part));
}
fn segmentMask(s: []const u8) !u8 {
    var m: u8 = 0;
    for (s) |c| {
        try require(c >= 'a' and c <= 'g');
        const bit = @as(u8, 1) << @intCast(c - 'a');
        try require(m & bit == 0);
        m |= bit;
    }
    return m;
}
fn day08(a: Allocator, s: []const u8, part: u8) !i128 {
    var total: i128 = 0;
    for (try lines(a, s)) |line| {
        var halves = std.mem.splitScalar(u8, line, '|');
        const left = halves.next().?;
        const right = halves.next() orelse return error.InvalidInput;
        try require(halves.next() == null);
        var it = std.mem.tokenizeAny(u8, left, " \t");
        var patterns: std.ArrayList(u8) = .empty;
        while (it.next()) |word| try patterns.append(a, try segmentMask(word));
        try require(patterns.items.len == 10);
        var d = [_]u8{0} ** 10;
        for (patterns.items) |m| {
            switch (@popCount(m)) {
                2 => d[1] = m,
                3 => d[7] = m,
                4 => d[4] = m,
                7 => d[8] = m,
                else => {},
            }
        }
        try require(d[1] != 0 and d[4] != 0 and d[7] != 0 and d[8] != 0);
        for (patterns.items) |m| {
            if (@popCount(m) == 6) {
                const index: usize = if (m & d[4] == d[4]) 9 else if (m & d[1] == d[1]) 0 else 6;
                d[index] = m;
            }
        }
        for (patterns.items) |m| {
            if (@popCount(m) == 5) {
                const index: usize = if (m & d[1] == d[1]) 3 else if (m & d[6] == m) 5 else 2;
                d[index] = m;
            }
        }
        for (d, 0..) |m, i| {
            try require(m != 0);
            for (d[0..i]) |n| try require(n != m);
        }
        it = std.mem.tokenizeAny(u8, right, " \t");
        var n: usize = 0;
        var value: i128 = 0;
        while (it.next()) |word| {
            const m = try segmentMask(word);
            n += 1;
            if (part == 1) {
                switch (@popCount(m)) {
                    2, 3, 4, 7 => total += 1,
                    else => {},
                }
            } else {
                const i = std.mem.indexOfScalar(u8, &d, m) orelse return error.InvalidInput;
                value = value * 10 + @as(i128, @intCast(i));
            }
        }
        try require(n == 4);
        if (part == 2) total += value;
    }
    return total;
}
fn lowPoint(g: [][]u8, y: usize, x: usize) bool {
    var buffer: [4][2]usize = undefined;
    for (adjacent(y, x, g.len, g[0].len, &buffer)) |p| {
        if (g[p[0]][p[1]] <= g[y][x]) return false;
    }
    return true;
}
fn day09(a: Allocator, s: []const u8, part: u8) !i128 {
    const g = try digitGrid(a, s);
    const h = g.len;
    const w = g[0].len;
    var total: i128 = 0;
    if (part == 1) {
        for (0..h) |y| {
            for (0..w) |x| {
                if (lowPoint(g, y, x)) total += @as(i128, g[y][x]) + 1;
            }
        }
        return total;
    }
    const owner = try a.alloc(?usize, h * w);
    @memset(owner, null);
    var sizes: std.ArrayList(usize) = .empty;
    for (0..9) |level| {
        for (0..h) |y| {
            for (0..w) |x| {
                if (g[y][x] != level) continue;
                var id: usize = undefined;
                if (lowPoint(g, y, x)) {
                    id = sizes.items.len;
                    try sizes.append(a, 0);
                } else {
                    var candidate: ?usize = null;
                    var buffer: [4][2]usize = undefined;
                    for (adjacent(y, x, h, w, &buffer)) |q| {
                        if (g[q[0]][q[1]] >= level) continue;
                        const other = owner[q[0] * w + q[1]] orelse return error.MissingDownhillBasin;
                        if (candidate != null and candidate.? != other) return error.AmbiguousDownhillBasin;
                        candidate = other;
                    }
                    id = candidate orelse return error.MissingDownhillBasin;
                }
                owner[y * w + x] = id;
                sizes.items[id] += 1;
            }
        }
    }
    try require(sizes.items.len >= 3);
    std.mem.sort(usize, sizes.items, {}, std.sort.desc(usize));
    return @as(i128, @intCast(sizes.items[0])) * @as(i128, @intCast(sizes.items[1])) * @as(i128, @intCast(sizes.items[2]));
}
fn day10(a: Allocator, s: []const u8, part: u8) !i128 {
    var total: i128 = 0;
    var scores: std.ArrayList(i128) = .empty;
    var stack: std.ArrayList(usize) = .empty;
    for (try lines(a, s)) |line| {
        stack.clearRetainingCapacity();
        var bad = false;
        for (line) |c| {
            if (std.mem.indexOfScalar(u8, "([{<", c)) |i| {
                try stack.append(a, i);
            } else {
                const i = std.mem.indexOfScalar(u8, ")]}>", c) orelse return error.InvalidInput;
                const old = stack.pop();
                if (old == null or old.? != i) {
                    total += ([_]i128{ 3, 57, 1197, 25137 })[i];
                    bad = true;
                    break;
                }
            }
        }
        if (!bad and stack.items.len > 0) {
            var score: i128 = 0;
            var i = stack.items.len;
            while (i > 0) {
                i -= 1;
                score = score * 5 + @as(i128, @intCast(stack.items[i])) + 1;
            }
            try scores.append(a, score);
        }
    }
    if (part == 1) return total;
    if (scores.items.len == 0) return error.NoCompletionMedian;
    std.mem.sort(i128, scores.items, {}, std.sort.asc(i128));
    return scores.items[scores.items.len / 2];
}
fn flash(a: Allocator, g: [][]u8) !usize {
    var queue: std.ArrayList([2]usize) = .empty;
    for (g, 0..) |row, y| {
        for (row, 0..) |*v, x| {
            v.* += 1;
            if (v.* == 10) try queue.append(a, .{ y, x });
        }
    }
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const y = queue.items[head][0];
        const x = queue.items[head][1];
        for (y -| 1..@min(y + 2, g.len)) |yy| {
            for (x -| 1..@min(x + 2, g[0].len)) |xx| {
                if (yy == y and xx == x) continue;
                g[yy][xx] += 1;
                if (g[yy][xx] == 10) try queue.append(a, .{ yy, xx });
            }
        }
    }
    for (g) |row| {
        for (row) |*v| {
            if (v.* > 9) v.* = 0;
        }
    }
    return queue.items.len;
}
fn day11(a: Allocator, s: []const u8, part: u8) !i128 {
    const g = try digitGrid(a, s);
    var seen = std.StringHashMap(void).init(a);
    var step: i128 = 0;
    var total: i128 = 0;
    while (true) {
        if (part == 2) {
            const key = try a.alloc(u8, g.len * g[0].len);
            for (g, 0..) |row, y| @memcpy(key[y * row.len ..][0..row.len], row);
            const e = try seen.getOrPut(key);
            if (e.found_existing) return error.NoSynchronisedFlash;
        }
        step += 1;
        const n = try flash(a, g);
        total += @intCast(n);
        if (part == 1 and step == 100) return total;
        if (part == 2 and n == g.len * g[0].len) return step;
    }
}

const CaveState = struct { node: usize, visited: u128, used: bool };
fn caveCount(i: usize, end: usize, states: []const CaveState, edges: []const std.ArrayList(usize), useful: []const bool, active: []bool, memo: []?i128) anyerror!i128 {
    if (!useful[i]) return 0;
    if (states[i].node == end) return 1;
    if (memo[i]) |n| return n;
    if (active[i]) return error.UnboundedBigCaveCycle;
    active[i] = true;
    var count: i128 = 0;
    for (edges[i].items) |j| count += try caveCount(j, end, states, edges, useful, active, memo);
    active[i] = false;
    memo[i] = count;
    return count;
}
fn day12(a: Allocator, s: []const u8, part: u8) !i128 {
    var ids = std.StringHashMap(usize).init(a);
    var names: std.ArrayList([]const u8) = .empty;
    var links: std.ArrayList([2]usize) = .empty;
    for (try lines(a, s)) |line| {
        var sides = std.mem.splitScalar(u8, line, '-');
        var pair: [2]usize = undefined;
        for (&pair) |*id| {
            const name = sides.next() orelse return error.InvalidInput;
            try require(name.len > 0);
            var lower = true;
            var upper = true;
            for (name) |c| {
                lower = lower and std.ascii.isLower(c);
                upper = upper and std.ascii.isUpper(c);
            }
            try require(lower or upper);
            const entry = try ids.getOrPut(name);
            if (!entry.found_existing) {
                entry.value_ptr.* = names.items.len;
                try names.append(a, name);
            }
            id.* = entry.value_ptr.*;
        }
        try require(sides.next() == null);
        try links.append(a, pair);
    }
    const start = ids.get("start") orelse return error.InvalidInput;
    const end = ids.get("end") orelse return error.InvalidInput;
    const graph = try a.alloc(std.ArrayList(usize), names.items.len);
    for (graph) |*row| row.* = .empty;
    for (links.items) |pair| {
        if (std.mem.indexOfScalar(usize, graph[pair[0]].items, pair[1]) == null) try graph[pair[0]].append(a, pair[1]);
        if (std.mem.indexOfScalar(usize, graph[pair[1]].items, pair[0]) == null) try graph[pair[1]].append(a, pair[0]);
    }
    const small = try a.alloc(?u7, names.items.len);
    var bits: usize = 0;
    for (names.items, 0..) |name, i| {
        small[i] = null;
        if (std.ascii.isLower(name[0])) {
            try require(bits < 128);
            small[i] = @intCast(bits);
            bits += 1;
        }
    }
    const initial: CaveState = .{ .node = start, .visited = @as(u128, 1) << small[start].?, .used = part == 1 };
    var states: std.ArrayList(CaveState) = .empty;
    try states.append(a, initial);
    var indexes = std.AutoHashMap(CaveState, usize).init(a);
    try indexes.put(initial, 0);
    var edges: std.ArrayList(std.ArrayList(usize)) = .empty;
    var head: usize = 0;
    while (head < states.items.len) : (head += 1) {
        const state = states.items[head];
        var out: std.ArrayList(usize) = .empty;
        if (state.node != end) {
            for (graph[state.node].items) |to| {
                if (to == start) continue;
                var next = state;
                next.node = to;
                if (small[to]) |bit| {
                    const mask = @as(u128, 1) << bit;
                    if (next.visited & mask != 0) {
                        if (next.used or to == end) continue;
                        next.used = true;
                    }
                    next.visited |= mask;
                }
                const entry = try indexes.getOrPut(next);
                if (!entry.found_existing) {
                    entry.value_ptr.* = states.items.len;
                    try states.append(a, next);
                }
                try out.append(a, entry.value_ptr.*);
            }
        }
        try edges.append(a, out);
    }
    const reverse = try a.alloc(std.ArrayList(usize), states.items.len);
    for (reverse) |*row| row.* = .empty;
    for (edges.items, 0..) |row, i| {
        for (row.items) |j| try reverse[j].append(a, i);
    }
    // Dead big-cave cycles do not add start-to-end paths.
    const useful = try a.alloc(bool, states.items.len);
    @memset(useful, false);
    var queue: std.ArrayList(usize) = .empty;
    for (states.items, 0..) |state, i| {
        if (state.node == end) {
            useful[i] = true;
            try queue.append(a, i);
        }
    }
    head = 0;
    while (head < queue.items.len) : (head += 1) {
        for (reverse[queue.items[head]].items) |i| {
            if (!useful[i]) {
                useful[i] = true;
                try queue.append(a, i);
            }
        }
    }
    const active = try a.alloc(bool, states.items.len);
    @memset(active, false);
    const memo = try a.alloc(?i128, states.items.len);
    @memset(memo, null);
    return caveCount(0, end, states.items, edges.items, useful, active, memo);
}
fn day13(a: Allocator, s: []const u8, part: u8) ![]const u8 {
    var points = Set2.init(a);
    var folds: std.ArrayList(struct { axis: u8, pos: i64 }) = .empty;
    for (try lines(a, s)) |line| {
        if (std.mem.startsWith(u8, line, "fold along ")) {
            try require(line.len >= 14 and (line[11] == 'x' or line[11] == 'y') and line[12] == '=');
            try folds.append(a, .{ .axis = line[11], .pos = try decimal(i64, line[13..]) });
        } else {
            const v = try csv(a, line);
            try require(v.len == 2);
            try points.put(.{ v[0], v[1] }, {});
        }
    }
    try require(folds.items.len > 0);
    for (folds.items, 0..) |fold, i| {
        if (part == 1 and i > 0) break;
        var next = Set2.init(a);
        var it = points.keyIterator();
        while (it.next()) |p| {
            var q = p.*;
            const axis: usize = if (fold.axis == 'x') 0 else 1;
            if (q[axis] > fold.pos) q[axis] = 2 * fold.pos - q[axis];
            try next.put(q, {});
        }
        points = next;
    }
    if (part == 1) return std.fmt.allocPrint(a, "{d}", .{points.count()});
    try require(points.count() > 0);
    var lo: Point2 = .{ std.math.maxInt(i64), std.math.maxInt(i64) };
    var hi: Point2 = .{ std.math.minInt(i64), std.math.minInt(i64) };
    var it = points.keyIterator();
    while (it.next()) |p| {
        for (0..2) |i| {
            lo[i] = @min(lo[i], p[i]);
            hi[i] = @max(hi[i], p[i]);
        }
    }
    var output: std.ArrayList(u8) = .empty;
    var y = lo[1];
    while (y <= hi[1]) : (y += 1) {
        if (y != lo[1]) try output.append(a, '\n');
        var x = lo[0];
        while (x <= hi[0]) : (x += 1) try output.append(a, if (points.contains(.{ x, y })) '#' else '.');
    }
    return output.toOwnedSlice(a);
}
fn polymer(a: Allocator, s: []const u8, steps: usize) !i128 {
    const rows = try lines(a, s);
    try require(rows.len > 0);
    for (rows[0]) |c| try require(std.ascii.isUpper(c));
    const rules = try a.alloc(i16, 26 * 26);
    @memset(rules, -1);
    for (rows[1..]) |row| {
        try require(row.len == 7 and eql(row[2..6], " -> ") and std.ascii.isUpper(row[0]) and std.ascii.isUpper(row[1]) and std.ascii.isUpper(row[6]));
        const index = @as(usize, row[0] - 'A') * 26 + row[1] - 'A';
        try require(rules[index] == -1);
        rules[index] = row[6] - 'A';
    }
    var pairs = [_]i128{0} ** (26 * 26);
    for (1..rows[0].len) |i| pairs[@as(usize, rows[0][i - 1] - 'A') * 26 + rows[0][i] - 'A'] += 1;
    for (0..steps) |_| {
        var next = [_]i128{0} ** (26 * 26);
        for (pairs, 0..) |n, i| {
            if (rules[i] >= 0) {
                const mid: usize = @intCast(rules[i]);
                next[i / 26 * 26 + mid] += n;
                next[mid * 26 + i % 26] += n;
            } else next[i] += n;
        }
        pairs = next;
    }
    var counts = [_]i128{0} ** 26;
    counts[rows[0][0] - 'A'] = 1;
    for (pairs, 0..) |n, i| counts[i % 26] += n;
    var lo: i128 = std.math.maxInt(i128);
    var hi: i128 = 0;
    for (counts) |n| {
        if (n > 0) {
            lo = @min(lo, n);
            hi = @max(hi, n);
        }
    }
    return hi - lo;
}
const GridEntry = struct { cost: u64, index: usize };
fn gridOrder(_: void, a: GridEntry, b: GridEntry) std.math.Order {
    return std.math.order(a.cost, b.cost);
}
fn day15(a: Allocator, s: []const u8, part: u8) !i128 {
    const g = try digitGrid(a, s);
    for (g) |row| {
        for (row) |v| try require(v > 0);
    }
    const scale: usize = if (part == 1) 1 else 5;
    const h = g.len * scale;
    const w = g[0].len * scale;
    const dist = try a.alloc(u64, h * w);
    @memset(dist, std.math.maxInt(u64));
    dist[0] = 0;
    var heap = std.PriorityQueue(GridEntry, void, gridOrder).initContext({});
    try heap.push(a, .{ .cost = 0, .index = 0 });
    while (heap.pop()) |entry| {
        const i = entry.index;
        if (dist[i] != entry.cost) continue;
        if (i == h * w - 1) return entry.cost;
        var buffer: [4][2]usize = undefined;
        for (adjacent(i / w, i % w, h, w, &buffer)) |p| {
            const y = p[0];
            const x = p[1];
            const risk = (@as(usize, g[y % g.len][x % g[0].len]) + y / g.len + x / g[0].len - 1) % 9 + 1;
            const cost = entry.cost + risk;
            const j = y * w + x;
            if (cost < dist[j]) {
                dist[j] = cost;
                try heap.push(a, .{ .cost = cost, .index = j });
            }
        }
    }
    return error.NoPath;
}
const Packet = struct { version: i128, value: i128 };
const Bits = struct {
    bits: []const u8,
    at: usize = 0,
    fn take(self: *Bits, n: usize) !i128 {
        try require(n <= self.bits.len - self.at);
        var value: i128 = 0;
        for (0..n) |_| {
            value = value * 2 + self.bits[self.at];
            self.at += 1;
        }
        return value;
    }
    fn packet(self: *Bits, a: Allocator) anyerror!Packet {
        var version = try self.take(3);
        const kind = try self.take(3);
        if (kind == 4) {
            var value: i128 = 0;
            while (true) {
                const more = try self.take(1);
                value = value * 16 + try self.take(4);
                if (more == 0) return .{ .version = version, .value = value };
            }
        }
        var args: std.ArrayList(i128) = .empty;
        if (try self.take(1) == 0) {
            const length: usize = @intCast(try self.take(15));
            try require(length <= self.bits.len - self.at);
            const end = self.at + length;
            while (self.at < end) {
                const p = try self.packet(a);
                version += p.version;
                try args.append(a, p.value);
            }
            try require(self.at == end);
        } else {
            const n: usize = @intCast(try self.take(11));
            for (0..n) |_| {
                const p = try self.packet(a);
                version += p.version;
                try args.append(a, p.value);
            }
        }
        try require(args.items.len > 0);
        var value: i128 = undefined;
        switch (kind) {
            0 => {
                value = 0;
                for (args.items) |v| value += v;
            },
            1 => {
                value = 1;
                for (args.items) |v| value *= v;
            },
            2 => {
                value = args.items[0];
                for (args.items) |v| value = @min(value, v);
            },
            3 => {
                value = args.items[0];
                for (args.items) |v| value = @max(value, v);
            },
            5, 6, 7 => {
                try require(args.items.len == 2);
                value = @intFromBool(switch (kind) {
                    5 => args.items[0] > args.items[1],
                    6 => args.items[0] < args.items[1],
                    else => args.items[0] == args.items[1],
                });
            },
            else => return error.InvalidInput,
        }
        return .{ .version = version, .value = value };
    }
};
fn day16(a: Allocator, s: []const u8, part: u8) !i128 {
    const text = std.mem.trim(u8, s, &std.ascii.whitespace);
    const bits = try a.alloc(u8, text.len * 4);
    for (text, 0..) |c, i| {
        const v = std.fmt.charToDigit(c, 16) catch return error.InvalidInput;
        for (0..4) |j| bits[i * 4 + j] = (v >> @as(u3, @intCast(3 - j))) & 1;
    }
    var parser: Bits = .{ .bits = bits };
    const result = try parser.packet(a);
    for (bits[parser.at..]) |b| try require(b == 0);
    return if (part == 1) result.version else result.value;
}
fn day17(a: Allocator, s: []const u8, part: u8) !i128 {
    const text = std.mem.trim(u8, s, &std.ascii.whitespace);
    try require(std.mem.startsWith(u8, text, "target area: x="));
    var axes = std.mem.splitSequence(u8, text[15..], ", y=");
    const xr = try interval(axes.next() orelse return error.InvalidInput);
    const yr = try interval(axes.next() orelse return error.InvalidInput);
    try require(axes.next() == null);
    const v = [4]i64{ xr[0], xr[1], yr[0], yr[1] };
    var hits = std.AutoHashMap([2]i128, void).init(a);
    var vx = @min(v[0], 0);
    var times: std.ArrayList(i64) = .empty;
    while (vx <= @max(v[1], 0)) : (vx += 1) {
        var x: i64 = 0;
        var speed = vx;
        var t: i64 = 0;
        var tail: ?i64 = null;
        times.clearRetainingCapacity();
        while (true) {
            t += 1;
            x += speed;
            speed -= sign(speed);
            if (x >= v[0] and x <= v[1]) {
                try times.append(a, t);
                if (speed == 0) tail = t;
            }
            if (speed == 0 or (speed > 0 and x > v[1]) or (speed < 0 and x < v[0])) break;
        }
        if (tail) |start| {
            if (v[2] <= 0 and v[3] >= 0) return error.InfiniteTrajectories;
            // At a nonzero height y, the integer flight time divides 2*y.
            const limit: i64 = @intCast(2 * @max(@abs(v[2]), @abs(v[3])));
            t = start + 1;
            while (t <= limit) : (t += 1) try times.append(a, t);
        }
        for (times.items) |time| {
            const tt: i128 = time;
            const base = @divTrunc(tt * (tt - 1), 2);
            const lo = -@divFloor(-(@as(i128, v[2]) + base), tt);
            const hi = @divFloor(@as(i128, v[3]) + base, tt);
            var vy = lo;
            while (vy <= hi) : (vy += 1) try hits.put(.{ vx, vy }, {});
        }
    }
    if (part == 2) return @intCast(hits.count());
    if (hits.count() == 0) return error.NoTrajectory;
    var height: i128 = 0;
    var it = hits.keyIterator();
    while (it.next()) |p| {
        if (p[1] > 0) height = @max(height, @divTrunc(p[1] * (p[1] + 1), 2));
    }
    return height;
}
const SnailItem = struct { value: i128, depth: u16 };
const Snail = std.ArrayList(SnailItem);
fn readSnail(a: Allocator, s: []const u8, at: *usize, depth: u16, result: *Snail) anyerror!void {
    try require(at.* < s.len);
    if (s[at.*] == '[') {
        at.* += 1;
        try readSnail(a, s, at, depth + 1, result);
        try require(at.* < s.len and s[at.*] == ',');
        at.* += 1;
        try readSnail(a, s, at, depth + 1, result);
        try require(at.* < s.len and s[at.*] == ']');
        at.* += 1;
    } else {
        const start = at.*;
        while (at.* < s.len and std.ascii.isDigit(s[at.*])) at.* += 1;
        try require(at.* > start);
        try result.append(a, .{ .value = try std.fmt.parseInt(i128, s[start..at.*], 10), .depth = depth });
    }
}
fn parseSnail(a: Allocator, s: []const u8) !Snail {
    var result: Snail = .empty;
    var at: usize = 0;
    try readSnail(a, s, &at, 0, &result);
    try require(at == s.len);
    return result;
}
fn addSnail(a: Allocator, left: []const SnailItem, right: []const SnailItem) !Snail {
    var result: Snail = .empty;
    for (left) |x| try result.append(a, .{ .value = x.value, .depth = x.depth + 1 });
    for (right) |x| try result.append(a, .{ .value = x.value, .depth = x.depth + 1 });
    while (true) {
        var changed = false;
        var i: usize = 0;
        while (i + 1 < result.items.len) : (i += 1) {
            const l = result.items[i];
            const r = result.items[i + 1];
            if (l.depth > 4 and l.depth == r.depth) {
                if (i > 0) result.items[i - 1].value += l.value;
                if (i + 2 < result.items.len) result.items[i + 2].value += r.value;
                result.items[i] = .{ .value = 0, .depth = l.depth - 1 };
                _ = result.orderedRemove(i + 1);
                changed = true;
                break;
            }
        }
        if (changed) continue;
        for (result.items, 0..) |v, index| {
            if (v.value >= 10) {
                result.items[index] = .{ .value = @divTrunc(v.value, 2), .depth = v.depth + 1 };
                try result.insert(a, index + 1, .{ .value = @divTrunc(v.value + 1, 2), .depth = v.depth + 1 });
                changed = true;
                break;
            }
        }
        if (!changed) return result;
    }
}
fn magnitude(a: Allocator, snail: []const SnailItem) !i128 {
    var stack: Snail = .empty;
    for (snail) |v| {
        try stack.append(a, v);
        while (stack.items.len >= 2 and stack.items[stack.items.len - 1].depth == stack.items[stack.items.len - 2].depth) {
            const r = stack.pop().?;
            const l = stack.pop().?;
            try require(r.depth > 0);
            try stack.append(a, .{ .value = 3 * l.value + 2 * r.value, .depth = r.depth - 1 });
        }
    }
    try require(stack.items.len == 1 and stack.items[0].depth == 0);
    return stack.items[0].value;
}
fn day18(a: Allocator, s: []const u8, part: u8) !i128 {
    const rows = try lines(a, s);
    try require(rows.len > 0);
    const snails = try a.alloc(Snail, rows.len);
    for (rows, 0..) |row, i| snails[i] = try parseSnail(a, row);
    if (part == 1) {
        var current = snails[0];
        for (snails[1..]) |v| current = try addSnail(a, current.items, v.items);
        return magnitude(a, current.items);
    }
    try require(snails.len >= 2);
    var best: i128 = 0;
    for (snails, 0..) |l, i| {
        for (snails, 0..) |r, j| {
            if (i == j) continue;
            const sum = try addSnail(a, l.items, r.items);
            best = @max(best, try magnitude(a, sum.items));
        }
    }
    return best;
}

fn rotate(p: Point3, rotation: usize) Point3 {
    var index: usize = 0;
    for ([_][3]usize{ .{ 0, 1, 2 }, .{ 0, 2, 1 }, .{ 1, 0, 2 }, .{ 1, 2, 0 }, .{ 2, 0, 1 }, .{ 2, 1, 0 } }) |perm| {
        var inversions: usize = 0;
        for (0..3) |i| {
            for (i + 1..3) |j| {
                if (perm[i] > perm[j]) inversions += 1;
            }
        }
        for ([_]i64{ -1, 1 }) |x| {
            for ([_]i64{ -1, 1 }) |y| {
                for ([_]i64{ -1, 1 }) |z| {
                    if (x * y * z != @as(i64, if (inversions % 2 == 0) 1 else -1)) continue;
                    if (index == rotation) return .{ p[perm[0]] * x, p[perm[1]] * y, p[perm[2]] * z };
                    index += 1;
                }
            }
        }
    }
    unreachable;
}
fn day19(a: Allocator, s: []const u8, part: u8) !i128 {
    var scanners: std.ArrayList(std.ArrayList(Point3)) = .empty;
    for (try lines(a, s)) |line| {
        if (std.mem.startsWith(u8, line, "--- scanner ") and std.mem.endsWith(u8, line, " ---")) {
            _ = try decimal(usize, line[12 .. line.len - 4]);
            try scanners.append(a, .empty);
        } else {
            const v = try csv(a, line);
            try require(v.len == 3 and scanners.items.len > 0);
            const point: Point3 = .{ v[0], v[1], v[2] };
            for (scanners.items[scanners.items.len - 1].items) |p| try require(!std.meta.eql(p, point));
            try scanners.items[scanners.items.len - 1].append(a, point);
        }
    }
    try require(scanners.items.len > 0);
    for (scanners.items) |scanner| try require(scanner.items.len > 0);
    var known = std.AutoHashMap(Point3, void).init(a);
    for (scanners.items[0].items) |p| try known.put(p, {});
    _ = scanners.orderedRemove(0);
    var positions: std.ArrayList(Point3) = .empty;
    try positions.append(a, .{ 0, 0, 0 });
    var shifts = std.AutoHashMap(Point3, usize).init(a);
    var rotated: std.ArrayList(Point3) = .empty;
    while (scanners.items.len > 0) {
        var found = false;
        scanner_loop: for (scanners.items, 0..) |scanner, i| {
            for (0..24) |r| {
                rotated.clearRetainingCapacity();
                for (scanner.items) |p| try rotated.append(a, rotate(p, r));
                shifts.clearRetainingCapacity();
                var it = known.keyIterator();
                while (it.next()) |p| {
                    for (rotated.items) |q| {
                        const d: Point3 = .{ p[0] - q[0], p[1] - q[1], p[2] - q[2] };
                        const entry = try shifts.getOrPut(d);
                        if (!entry.found_existing) entry.value_ptr.* = 0;
                        entry.value_ptr.* += 1;
                        if (entry.value_ptr.* < 12) continue;
                        var overlap: usize = 0;
                        for (rotated.items) |b| {
                            if (known.contains(.{ b[0] + d[0], b[1] + d[1], b[2] + d[2] })) overlap += 1;
                        }
                        if (overlap < 12) continue;
                        for (rotated.items) |b| try known.put(.{ b[0] + d[0], b[1] + d[1], b[2] + d[2] }, {});
                        try positions.append(a, d);
                        _ = scanners.orderedRemove(i);
                        found = true;
                        break :scanner_loop;
                    }
                }
            }
        }
        if (!found) return error.UnalignableScanners;
    }
    if (part == 1) return @intCast(known.count());
    var distance: i128 = 0;
    for (positions.items) |p| {
        for (positions.items) |q| {
            var n: i128 = 0;
            for (0..3) |i| n += @intCast(@abs(@as(i128, p[i]) - q[i]));
            distance = @max(distance, n);
        }
    }
    return distance;
}
fn enhance(a: Allocator, s: []const u8, steps: usize) !i128 {
    const rows = try lines(a, s);
    try require(rows.len >= 2 and rows[0].len == 512);
    for (rows[0]) |c| try require(c == '.' or c == '#');
    const alg = rows[0];
    const w = rows[1].len;
    var pixels = Set2.init(a);
    for (rows[1..], 0..) |row, y| {
        try require(row.len == w and w > 0);
        for (row, 0..) |c, x| {
            try require(c == '.' or c == '#');
            if (c == '#') try pixels.put(.{ @intCast(x), @intCast(y) }, {});
        }
    }
    var background = false;
    for (0..steps) |_| {
        const new_background = alg[if (background) @as(usize, 511) else 0] == '#';
        var next = Set2.init(a);
        if (pixels.count() > 0) {
            var lo: Point2 = .{ std.math.maxInt(i64), std.math.maxInt(i64) };
            var hi: Point2 = .{ std.math.minInt(i64), std.math.minInt(i64) };
            var it = pixels.keyIterator();
            while (it.next()) |p| {
                for (0..2) |i| {
                    lo[i] = @min(lo[i], p[i] - 1);
                    hi[i] = @max(hi[i], p[i] + 1);
                }
            }
            var y = lo[1];
            while (y <= hi[1]) : (y += 1) {
                var x = lo[0];
                while (x <= hi[0]) : (x += 1) {
                    var index: usize = 0;
                    var dy: i64 = -1;
                    while (dy <= 1) : (dy += 1) {
                        var dx: i64 = -1;
                        while (dx <= 1) : (dx += 1) index = index * 2 + @intFromBool(background != pixels.contains(.{ x + dx, y + dy }));
                    }
                    if ((alg[index] == '#') != new_background) try next.put(.{ x, y }, {});
                }
            }
        }
        pixels = next;
        background = new_background;
    }
    if (background) return error.InfiniteLitPixelCount;
    return @intCast(pixels.count());
}
const QuantumKey = struct { a: u8, b: u8, sa: u8, sb: u8 };
fn quantum(key: QuantumKey, memo: *std.AutoHashMap(QuantumKey, [2]i128)) anyerror![2]i128 {
    if (key.sb >= 21) return .{ 0, 1 };
    if (memo.get(key)) |v| return v;
    var result: [2]i128 = .{ 0, 0 };
    for ([_][2]u8{ .{ 3, 1 }, .{ 4, 3 }, .{ 5, 6 }, .{ 6, 7 }, .{ 7, 6 }, .{ 8, 3 }, .{ 9, 1 } }) |roll| {
        const pos = (key.a + roll[0]) % 10;
        const other = try quantum(.{ .a = key.b, .b = pos, .sa = key.sb, .sb = key.sa + pos + 1 }, memo);
        result[0] += other[1] * roll[1];
        result[1] += other[0] * roll[1];
    }
    try memo.put(key, result);
    return result;
}
fn day21(a: Allocator, s: []const u8, part: u8) !i128 {
    const rows = try lines(a, s);
    try require(rows.len == 2);
    var positions: [2]usize = undefined;
    for (rows, 0..) |row, i| {
        const colon = std.mem.lastIndexOfScalar(u8, row, ':') orelse return error.InvalidInput;
        const n = try std.fmt.parseInt(usize, std.mem.trim(u8, row[colon + 1 ..], &std.ascii.whitespace), 10);
        try require(n >= 1 and n <= 10);
        positions[i] = n - 1;
    }
    if (part == 2) {
        var memo = std.AutoHashMap(QuantumKey, [2]i128).init(a);
        const wins = try quantum(.{ .a = @intCast(positions[0]), .b = @intCast(positions[1]), .sa = 0, .sb = 0 }, &memo);
        return @max(wins[0], wins[1]);
    }
    var scores = [_]usize{ 0, 0 };
    var die: usize = 0;
    var rolls: usize = 0;
    var turn: usize = 0;
    while (true) {
        var sum: usize = 0;
        for (0..3) |_| {
            die = die % 100 + 1;
            sum += die;
            rolls += 1;
        }
        positions[turn] = (positions[turn] + sum) % 10;
        scores[turn] += positions[turn] + 1;
        if (scores[turn] >= 1000) return @intCast(scores[1 - turn] * rolls);
        turn = 1 - turn;
    }
}
const Cuboid = struct {
    lo: Point3,
    hi: Point3,
    fn intersect(self: Cuboid, other: Cuboid) ?Cuboid {
        var out = self;
        for (0..3) |i| {
            out.lo[i] = @max(out.lo[i], other.lo[i]);
            out.hi[i] = @min(out.hi[i], other.hi[i]);
            if (out.lo[i] > out.hi[i]) return null;
        }
        return out;
    }
    fn volume(self: Cuboid) i128 {
        var n: i128 = 1;
        for (0..3) |i| n *= @as(i128, self.hi[i]) - self.lo[i] + 1;
        return n;
    }
};
fn day22(a: Allocator, s: []const u8, part: u8) !i128 {
    // Equal intersections must coalesce rather than double on repeated instructions.
    var terms = std.AutoHashMap(Cuboid, i128).init(a);
    var extra = std.AutoHashMap(Cuboid, i128).init(a);
    for (try lines(a, s)) |line| {
        const on = std.mem.startsWith(u8, line, "on ");
        try require(on or std.mem.startsWith(u8, line, "off "));
        var axes = std.mem.splitScalar(u8, line[if (on) @as(usize, 3) else 4..], ',');
        var v: [6]i64 = undefined;
        for ([_][]const u8{ "x=", "y=", "z=" }, 0..) |prefix, i| {
            const axis = axes.next() orelse return error.InvalidInput;
            try require(std.mem.startsWith(u8, axis, prefix));
            const bounds = try interval(axis[2..]);
            v[2 * i] = bounds[0];
            v[2 * i + 1] = bounds[1];
        }
        try require(axes.next() == null);
        var c: Cuboid = .{ .lo = .{ v[0], v[2], v[4] }, .hi = .{ v[1], v[3], v[5] } };
        for (0..3) |i| try require(c.lo[i] <= c.hi[i]);
        if (part == 1) c = c.intersect(.{ .lo = .{ -50, -50, -50 }, .hi = .{ 50, 50, 50 } }) orelse continue;
        extra.clearRetainingCapacity();
        var it = terms.iterator();
        while (it.next()) |term| {
            if (c.intersect(term.key_ptr.*)) |overlap| {
                const coefficient = try extra.getOrPut(overlap);
                if (!coefficient.found_existing) coefficient.value_ptr.* = 0;
                coefficient.value_ptr.* -= term.value_ptr.*;
            }
        }
        if (on) {
            const coefficient = try extra.getOrPut(c);
            if (!coefficient.found_existing) coefficient.value_ptr.* = 0;
            coefficient.value_ptr.* += 1;
        }
        var changes = extra.iterator();
        while (changes.next()) |change| {
            const coefficient = (terms.get(change.key_ptr.*) orelse 0) + change.value_ptr.*;
            if (coefficient == 0) {
                _ = terms.remove(change.key_ptr.*);
            } else try terms.put(change.key_ptr.*, coefficient);
        }
    }
    var result: i128 = 0;
    var it = terms.iterator();
    while (it.next()) |term| result += term.value_ptr.* * term.key_ptr.volume();
    return result;
}
const Burrow = [27]u8;
const BurrowEntry = struct { state: Burrow, cost: u64 };
fn burrowOrder(_: void, a: BurrowEntry, b: BurrowEntry) std.math.Order {
    return std.math.order(a.cost, b.cost);
}
fn hallwayClear(state: Burrow, from: usize, to: usize) bool {
    if (from < to) {
        for (from + 1..to + 1) |i| {
            if (state[i] != 0) return false;
        }
    } else {
        for (to..from) |i| {
            if (state[i] != 0) return false;
        }
    }
    return true;
}
fn burrowMove(a: Allocator, heap: *std.PriorityQueue(BurrowEntry, void, burrowOrder), best: *std.AutoHashMap(Burrow, u64), state: Burrow, from: usize, to: usize, cost: u64) !void {
    var next = state;
    next[to] = next[from];
    next[from] = 0;
    if (best.get(next)) |old| {
        if (old <= cost) return;
    }
    try best.put(next, cost);
    try heap.push(a, .{ .state = next, .cost = cost });
}
fn amphipod(c: u8) !u8 {
    if (c == '.') return 0;
    try require(c >= 'A' and c <= 'D');
    return c - 'A' + 1;
}
fn day23(a: Allocator, s: []const u8, part: u8) !i128 {
    const rows = try lines(a, s);
    var hall_index: ?usize = null;
    for (rows, 0..) |row, i| {
        if (row.len != 13) continue;
        var ok = true;
        for (row[1..12]) |c| {
            if (c != '.' and (c < 'A' or c > 'D')) ok = false;
        }
        if (ok) {
            try require(hall_index == null);
            hall_index = i;
        }
    }
    const hi = hall_index orelse return error.InvalidInput;
    var rooms: std.ArrayList([4]u8) = .empty;
    for (rows, 0..) |row, i| {
        if (i <= hi or (row.len != 9 and row.len != 13)) continue;
        const start: usize = if (row.len == 13) 3 else 1;
        if (row[start] == '#') continue;
        var room: [4]u8 = undefined;
        for (&room, 0..) |*v, j| v.* = try amphipod(row[start + 2 * j]);
        try rooms.append(a, room);
    }
    try require(rooms.items.len == 2 or rooms.items.len == 4);
    if (part == 2 and rooms.items.len == 2) {
        try rooms.insert(a, 1, .{ 4, 3, 2, 1 });
        try rooms.insert(a, 2, .{ 4, 2, 1, 3 });
    }
    const depth = rooms.items.len;
    var initial = [_]u8{0} ** 27;
    for (rows[hi][1..12], 0..) |c, i| initial[i] = try amphipod(c);
    var goal = [_]u8{0} ** 27;
    for (0..4) |r| {
        for (0..depth) |d| {
            initial[11 + r * depth + d] = rooms.items[d][r];
            goal[11 + r * depth + d] = @intCast(r + 1);
        }
    }
    const doors = [_]usize{ 2, 4, 6, 8 };
    const stops = [_]usize{ 0, 1, 3, 5, 7, 9, 10 };
    const energy = [_]u64{ 0, 1, 10, 100, 1000 };
    for (doors) |door| try require(initial[door] == 0);
    for (1..5) |t| {
        var count: usize = 0;
        for (initial) |v| {
            if (v == t) count += 1;
        }
        try require(count == depth);
    }
    for (0..4) |r| {
        var occupied = false;
        for (0..depth) |d| {
            const v = initial[11 + r * depth + d];
            if (v != 0) occupied = true else try require(!occupied);
        }
    }
    var best = std.AutoHashMap(Burrow, u64).init(a);
    try best.put(initial, 0);
    var heap = std.PriorityQueue(BurrowEntry, void, burrowOrder).initContext({});
    try heap.push(a, .{ .state = initial, .cost = 0 });
    while (heap.pop()) |entry| {
        const state = entry.state;
        if (best.get(state).? != entry.cost) continue;
        if (std.meta.eql(state, goal)) return entry.cost;
        for (stops) |h| {
            const t: usize = state[h];
            if (t == 0) continue;
            const r = t - 1;
            var valid = true;
            var slot: ?usize = null;
            for (0..depth) |d| {
                const v = state[11 + r * depth + d];
                if (v == 0) {
                    slot = d;
                } else if (v != t) {
                    valid = false;
                }
            }
            if (valid and slot != null and hallwayClear(state, h, doors[r])) {
                const d = slot.?;
                const distance = @max(h, doors[r]) - @min(h, doors[r]) + d + 1;
                try burrowMove(a, &heap, &best, state, h, 11 + r * depth + d, entry.cost + distance * energy[t]);
            }
        }
        for (0..4) |r| {
            var top: ?usize = null;
            for (0..depth) |d| {
                if (state[11 + r * depth + d] != 0) {
                    top = d;
                    break;
                }
            }
            const d = top orelse continue;
            const t: usize = state[11 + r * depth + d];
            var settled = t == r + 1;
            for (d..depth) |j| settled = settled and state[11 + r * depth + j] == t;
            if (settled) continue;
            for (stops) |h| {
                if (hallwayClear(state, doors[r], h)) {
                    const distance = @max(h, doors[r]) - @min(h, doors[r]) + d + 1;
                    try burrowMove(a, &heap, &best, state, 11 + r * depth + d, h, entry.cost + distance * energy[t]);
                }
            }
        }
    }
    return error.NoAmphipodSolution;
}
const Arg = union(enum) { reg: u8, literal: i128 };
const Instruction = struct { op: u8, reg: u8, arg: Arg };
fn register(s: []const u8) !u8 {
    try require(s.len == 1 and s[0] >= 'w' and s[0] <= 'z');
    return s[0] - 'w';
}
fn parseAlu(a: Allocator, s: []const u8) ![]Instruction {
    var result: std.ArrayList(Instruction) = .empty;
    for (try lines(a, s)) |line| {
        var it = std.mem.tokenizeAny(u8, line, " \t");
        const word = it.next() orelse return error.InvalidInput;
        const op: u8 = if (eql(word, "inp")) 0 else if (eql(word, "add")) 1 else if (eql(word, "mul")) 2 else if (eql(word, "div")) 3 else if (eql(word, "mod")) 4 else if (eql(word, "eql")) 5 else return error.InvalidInput;
        const r = try register(it.next() orelse return error.InvalidInput);
        var arg: Arg = .{ .literal = 0 };
        if (op != 0) {
            const token = it.next() orelse return error.InvalidInput;
            arg = if (token.len == 1 and token[0] >= 'w' and token[0] <= 'z') .{ .reg = try register(token) } else .{ .literal = try decimal(i128, token) };
        }
        try require(it.next() == null);
        try result.append(a, .{ .op = op, .reg = r, .arg = arg });
    }
    return result.toOwnedSlice(a);
}
fn runAlu(program: []const Instruction, initial: [4]i128, digits: []const u8) ?[4]i128 {
    var state = initial;
    var at: usize = 0;
    for (program) |inst| {
        const b = switch (inst.arg) {
            .reg => |r| state[r],
            .literal => |n| n,
        };
        const dest = &state[inst.reg];
        switch (inst.op) {
            0 => {
                if (at >= digits.len) return null;
                if (digits[at] < 1 or digits[at] > 9) @panic("ALU input digit outside 1..9");
                dest.* = digits[at];
                at += 1;
            },
            1 => {
                const pair = @addWithOverflow(dest.*, b);
                if (pair[1] != 0) @panic("ALU addition exceeds i128");
                dest.* = pair[0];
            },
            2 => {
                const pair = @mulWithOverflow(dest.*, b);
                if (pair[1] != 0) @panic("ALU multiplication exceeds i128");
                dest.* = pair[0];
            },
            3 => {
                if (b == 0) return null;
                if (dest.* == std.math.minInt(i128) and b == -1) @panic("ALU division exceeds i128");
                dest.* = @divTrunc(dest.*, b);
            },
            4 => {
                if (dest.* < 0 or b <= 0) return null;
                dest.* = @mod(dest.*, b);
            },
            5 => dest.* = @intFromBool(dest.* == b),
            else => unreachable,
        }
    }
    if (at != digits.len) return null;
    return state;
}
fn monad(a: Allocator, program: []const Instruction, largest: bool) !?[]const u8 {
    if (program.len == 0 or program.len % 18 != 0) return null;
    const pattern = try parseAlu(a, "inp w\nmul x 0\nadd x z\nmod x 26\ndiv z 1\nadd x 0\neql x w\neql x 0\nmul y 0\nadd y 25\nmul y x\nadd y 1\nmul z y\nmul y 0\nadd y w\nadd y 0\nmul y x\nadd z y");
    const count = program.len / 18;
    const params = try a.alloc([3]i128, count);
    for (params, 0..) |*values, block| {
        for (pattern, 0..) |expected, j| {
            const actual = program[block * 18 + j];
            if (actual.op != expected.op or actual.reg != expected.reg) return null;
            if (j != 4 and j != 5 and j != 15 and !std.meta.eql(actual.arg, expected.arg)) return null;
        }
        for ([_]usize{ 4, 5, 15 }, 0..) |j, i| values[i] = switch (program[block * 18 + j].arg) {
            .literal => |v| v,
            else => return null,
        };
        const aa = values[0];
        const b = values[1];
        const c = values[2];
        if (c < 0 or c > 16 or !((aa == 1 and b > 9 and b <= std.math.maxInt(i128) - 25) or (aa == 26 and b >= -25 and b <= 0))) return null;
    }
    // Validated blocks push nonzero base-26 digits, so successful pops give exact constraints.
    var stack: std.ArrayList(struct { index: usize, value: i128 }) = .empty;
    const digits = try a.alloc(u8, count);
    @memset(digits, 0);
    for (params, 0..) |v, i| {
        if (v[0] == 1) {
            try stack.append(a, .{ .index = i, .value = v[2] });
        } else {
            const old = stack.pop() orelse return null;
            const delta = old.value + v[1];
            var found = false;
            for (0..9) |offset| {
                const d: i128 = @intCast(if (largest) 9 - offset else offset + 1);
                if (d + delta < 1 or d + delta > 9) continue;
                digits[old.index] = @intCast(d);
                digits[i] = @intCast(d + delta);
                found = true;
                break;
            }
            if (!found) return null;
        }
    }
    if (stack.items.len != 0) return null;
    const result = runAlu(program, .{ 0, 0, 0, 0 }, digits) orelse return null;
    if (result[3] != 0) return null;
    for (digits) |*d| d.* += '0';
    return digits;
}
fn prefer(candidate: []const u8, old: []const u8, largest: bool) bool {
    const order = std.mem.order(u8, candidate, old);
    return if (largest) order == .gt else order == .lt;
}
fn day24(a: Allocator, s: []const u8, part: u8) ![]const u8 {
    const program = try parseAlu(a, s);
    if (try monad(a, program, part == 1)) |number| return number;
    var states = std.AutoHashMap([4]i128, []const u8).init(a);
    try states.put(.{ 0, 0, 0, 0 }, "");
    var at: usize = 0;
    while (at < program.len) {
        const input = program[at].op == 0;
        var end = at + 1;
        while (end < program.len and program[end].op != 0) : (end += 1) {}
        var next = std.AutoHashMap([4]i128, []const u8).init(a);
        var it = states.iterator();
        while (it.next()) |entry| {
            const first: u8 = if (input) 1 else 0;
            const last: u8 = if (input) 9 else 0;
            var digit = first;
            while (digit <= last) : (digit += 1) {
                const digits = [_]u8{digit};
                const state = runAlu(program[at..end], entry.key_ptr.*, if (input) &digits else "") orelse continue;
                const text = if (input) try std.fmt.allocPrint(a, "{s}{d}", .{ entry.value_ptr.*, digit }) else entry.value_ptr.*;
                const slot = try next.getOrPut(state);
                if (!slot.found_existing or prefer(text, slot.value_ptr.*, part == 1)) slot.value_ptr.* = text;
            }
        }
        states = next;
        at = end;
    }
    var best: ?[]const u8 = null;
    var it = states.iterator();
    while (it.next()) |entry| {
        if (entry.key_ptr.*[3] == 0 and (best == null or prefer(entry.value_ptr.*, best.?, part == 1))) best = entry.value_ptr.*;
    }
    const number = best orelse return error.NoModelNumber;
    try require(number.len > 0);
    const digits = try a.dupe(u8, number);
    for (digits) |*d| d.* -= '0';
    const result = runAlu(program, .{ 0, 0, 0, 0 }, digits) orelse return error.InvalidModelNumber;
    try require(result[3] == 0);
    return number;
}
fn day25(a: Allocator, s: []const u8) !i128 {
    const rows = try lines(a, s);
    try require(rows.len > 0 and rows[0].len > 0);
    const h = rows.len;
    const w = rows[0].len;
    var state = try a.alloc(u8, h * w);
    var next = try a.alloc(u8, h * w);
    for (rows, 0..) |row, y| {
        try require(row.len == w);
        for (row) |c| try require(c == '.' or c == '>' or c == 'v');
        @memcpy(state[y * w ..][0..w], row);
    }
    var seen = std.StringHashMap(void).init(a);
    try seen.put(try a.dupe(u8, state), {});
    var step: i128 = 0;
    while (true) {
        step += 1;
        var moved = false;
        @memcpy(next, state);
        for (0..h) |y| {
            for (0..w) |x| {
                const i = y * w + x;
                const j = y * w + (x + 1) % w;
                if (state[i] == '>' and state[j] == '.') {
                    next[i] = '.';
                    next[j] = '>';
                    moved = true;
                }
            }
        }
        std.mem.swap([]u8, &state, &next);
        @memcpy(next, state);
        for (0..h) |y| {
            for (0..w) |x| {
                const i = y * w + x;
                const j = ((y + 1) % h) * w + x;
                if (state[i] == 'v' and state[j] == '.') {
                    next[i] = '.';
                    next[j] = 'v';
                    moved = true;
                }
            }
        }
        if (!moved) return step;
        std.mem.swap([]u8, &state, &next);
        const key = try a.dupe(u8, state);
        const entry = try seen.getOrPut(key);
        if (entry.found_existing) return error.NonsettlingCucumberCycle;
    }
}

pub fn solve(allocator: Allocator, comptime day: u8, comptime part: u8, s: []const u8) ![]const u8 {
    try require(part == 1 or part == 2);
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    if (day == 13) return allocator.dupe(u8, try day13(a, s, part));
    if (day == 24) return allocator.dupe(u8, try day24(a, s, part));
    const answer = switch (day) {
        1 => try day01(a, s, part),
        2 => try day02(a, s, part),
        3 => try day03(a, s, part),
        4 => try day04(a, s, part),
        5 => try day05(a, s, part),
        6 => try fish(a, s, if (part == 1) 80 else 256),
        7 => try day07(a, s, part),
        8 => try day08(a, s, part),
        9 => try day09(a, s, part),
        10 => try day10(a, s, part),
        11 => try day11(a, s, part),
        12 => try day12(a, s, part),
        14 => try polymer(a, s, if (part == 1) 10 else 40),
        15 => try day15(a, s, part),
        16 => try day16(a, s, part),
        17 => try day17(a, s, part),
        18 => try day18(a, s, part),
        19 => try day19(a, s, part),
        20 => try enhance(a, s, if (part == 1) 2 else 50),
        21 => try day21(a, s, part),
        22 => try day22(a, s, part),
        23 => try day23(a, s, part),
        25 => blk: {
            try require(part == 1);
            break :blk try day25(a, s);
        },
        else => return error.InvalidDay,
    };
    return std.fmt.allocPrint(allocator, "{d}", .{answer});
}
pub fn run(init: std.process.Init, comptime solver: fn (Allocator, []const u8) anyerror![]const u8) !void {
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const answer = try solver(init.gpa, input);
    defer init.gpa.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
pub fn check(allocator: Allocator, comptime day: u8) !void {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    switch (day) {
        1 => {
            std.debug.assert(try day01(a, "1\n2\n3\n4", 1) == 3);
            std.debug.assert(try day01(a, "1\n2\n3\n4", 2) == 1);
        },
        2 => {
            const s = "forward 5\ndown 5\nforward 8\nup 3\ndown 8\nforward 2";
            std.debug.assert(try day02(a, s, 1) == 150);
            std.debug.assert(try day02(a, s, 2) == 900);
        },
        3 => {
            const s = "00100\n11110\n10110\n10111\n10101\n01111\n00111\n11100\n10000\n11001\n00010\n01010";
            std.debug.assert(try day03(a, s, 1) == 198);
            std.debug.assert(try day03(a, s, 2) == 230);
            std.debug.assert(try day03(a, "1\n1", 2) == 1);
        },
        4 => {
            const s = "1,2,3,4,5\n\n1 2 3 4 5\n6 7 8 9 10\n11 12 13 14 15\n16 17 18 19 20\n21 22 23 24 25";
            std.debug.assert(try day04(a, s, 1) == 1550);
            std.debug.assert(try day04(a, s, 2) == 1550);
        },
        5 => {
            std.debug.assert(try day05(a, "0,0 -> 2,0\n1,0 -> 1,2", 1) == 1);
            std.debug.assert(try day05(a, "0,0 -> 2,2\n2,0 -> 0,2", 2) == 1);
        },
        6 => {
            std.debug.assert(try fish(a, "3,4,3,1,2", 18) == 26);
            std.debug.assert(try fish(a, "3,4,3,1,2", 256) == 26984457539);
        },
        7 => {
            std.debug.assert(try day07(a, "16,1,2,0,4,2,7,1,2,14", 1) == 37);
            std.debug.assert(try day07(a, "16,1,2,0,4,2,7,1,2,14", 2) == 168);
        },
        8 => {
            const s = "acedgfb cdfbe gcdfa fbcad dab cefabd cdfgeb eafb cagedb ab | cdfeb fcadb cdfeb cdbaf";
            std.debug.assert(try day08(a, s, 1) == 0);
            std.debug.assert(try day08(a, s, 2) == 5353);
        },
        9 => {
            const s = "2199943210\n3987894921\n9856789892\n8767896789\n9899965678";
            std.debug.assert(try day09(a, s, 1) == 15);
            std.debug.assert(try day09(a, s, 2) == 1134);
            std.debug.assert(try day09(a, "01221012210", 1) == 3);
            std.debug.assert(try day09(a, "01221012210", 2) == 45);
        },
        10 => {
            std.debug.assert(try day10(a, "{([(<{}[<>[]}>{[]{[(<()>", 1) == 1197);
            std.debug.assert(try day10(a, "[({(<(())[]>[[{[]{<()<>>", 2) == 288957);
        },
        11 => {
            std.debug.assert(try day11(a, "0", 1) == 10);
            std.debug.assert(try day11(a, "0", 2) == 10);
        },
        12 => {
            const s = "start-A\nstart-b\nA-c\nA-b\nb-d\nA-end\nb-end";
            std.debug.assert(try day12(a, s, 1) == 10);
            std.debug.assert(try day12(a, s, 2) == 36);
            std.debug.assert(try day12(a, "start-A\nA-B\nstart-end", 2) == 1);
            if (day12(a, "start-A\nA-B\nB-end", 1)) |_| return error.MissingCycleGuard else |err| std.debug.assert(err == error.UnboundedBigCaveCycle);
        },
        13 => {
            std.debug.assert(eql(try day13(a, "0,0\n2,0\n\nfold along x=1", 1), "1"));
            std.debug.assert(eql(try day13(a, "0,0\n2,0\n\nfold along x=1", 2), "#"));
        },
        14 => {
            std.debug.assert(try polymer(a, "AB\n\nAB -> A", 10) == 10);
            std.debug.assert(try polymer(a, "AB\n\nAB -> A", 40) == 40);
        },
        15 => {
            std.debug.assert(try day15(a, "12\n11", 1) == 2);
            std.debug.assert(try day15(a, "8", 2) == 37);
        },
        16 => {
            std.debug.assert(try day16(a, "8A004A801A8002F478", 1) == 16);
            std.debug.assert(try day16(a, "9C0141080250320F1802104A08", 2) == 1);
            if (day16(a, "D2FE28F", 2)) |_| return error.MissingPaddingGuard else |err| std.debug.assert(err == error.InvalidInput);
        },
        17 => {
            std.debug.assert(try day17(a, "target area: x=20..30, y=-10..-5", 1) == 45);
            std.debug.assert(try day17(a, "target area: x=-30..-20, y=-10..-5", 2) == 112);
            std.debug.assert(try day17(a, "target area: x=1..1, y=1..1", 1) == 1);
            if (day17(a, "target area: x=0..0, y=0..0", 2)) |_| return error.MissingInfinityGuard else |err| std.debug.assert(err == error.InfiniteTrajectories);
        },
        18 => {
            const n = try parseSnail(a, "[[1,2],[[3,4],5]]");
            std.debug.assert(try magnitude(a, n.items) == 143);
            std.debug.assert(try day18(a, "[1,1]\n[2,2]", 2) == 40);
            const l = try parseSnail(a, "[[[[4,3],4],4],[7,[[8,4],9]]]");
            const r = try parseSnail(a, "[1,1]");
            const sum = try addSnail(a, l.items, r.items);
            std.debug.assert(try magnitude(a, sum.items) == 1384);
        },
        19 => {
            var seen = std.AutoHashMap(Point3, void).init(a);
            for (0..24) |r| try seen.put(rotate(.{ 1, 2, 3 }, r), {});
            std.debug.assert(seen.count() == 24);
            var sample: std.ArrayList(u8) = .empty;
            try sample.appendSlice(a, "--- scanner 0 ---\n");
            for (0..12) |i| try sample.appendSlice(a, try std.fmt.allocPrint(a, "{d},{d},{d}\n", .{ i, i * i, i * i * i }));
            try sample.appendSlice(a, "\n--- scanner 1 ---\n");
            for (0..12) |i| {
                const n: i64 = @intCast(i);
                try sample.appendSlice(a, try std.fmt.allocPrint(a, "{d},{d},{d}\n", .{ n - 30, n * n - 20, n * n * n - 10 }));
            }
            std.debug.assert(try day19(a, sample.items, 1) == 12);
            std.debug.assert(try day19(a, sample.items, 2) == 60);
        },
        20 => {
            var sample: std.ArrayList(u8) = .empty;
            for (0..512) |i| try sample.append(a, if (i & 16 != 0) '#' else '.');
            try sample.appendSlice(a, "\n\n.#.\n###\n...");
            std.debug.assert(try enhance(a, sample.items, 2) == 4);
            std.debug.assert(try enhance(a, sample.items, 50) == 4);
            var toggle = [_]u8{'.'} ** 512;
            toggle[0] = '#';
            const text = try std.mem.concat(a, u8, &.{ &toggle, "\n\n." });
            std.debug.assert(try enhance(a, text, 2) == 0);
        },
        21 => {
            const s = "Player 1 starting position: 4\nPlayer 2 starting position: 8";
            std.debug.assert(try day21(a, s, 1) == 739785);
            std.debug.assert(try day21(a, s, 2) == 444356092776315);
        },
        22 => {
            const s = "on x=10..12,y=10..12,z=10..12\non x=11..13,y=11..13,z=11..13\noff x=9..11,y=9..11,z=9..11\non x=10..10,y=10..10,z=10..10";
            std.debug.assert(try day22(a, s, 1) == 39);
            std.debug.assert(try day22(a, s, 2) == 39);
            const instruction = "on x=0..1,y=0..1,z=0..1\n";
            const repeated = try a.alloc(u8, instruction.len * 200);
            for (0..200) |i| @memcpy(repeated[i * instruction.len ..][0..instruction.len], instruction);
            std.debug.assert(try day22(a, repeated, 2) == 8);
        },
        23 => {
            std.debug.assert(try day23(a, "#############\n#...........#\n###A#B#C#D###\n  #A#B#C#D#\n  #########", 1) == 0);
            std.debug.assert(try day23(a, "#############\n#...........#\n###A#B#C#D###\n  #A#B#C#D#\n  #A#B#C#D#\n  #A#B#C#D#\n  #########", 2) == 0);
            std.debug.assert(try day23(a, "#############\n#A..........#\n###.#B#C#D###\n  #A#B#C#D#\n  #########", 1) == 3);
        },
        24 => {
            std.debug.assert(eql(try day24(a, "inp z\nmod z 2", 1), "8"));
            std.debug.assert(eql(try day24(a, "inp z\nmod z 2", 2), "2"));
            std.debug.assert(eql(try day24(a, "add z 1\ninp x\nadd z x\nmod z 2", 1), "9"));
            std.debug.assert(eql(try day24(a, "add z 1\ninp x\nadd z x\nmod z 2", 2), "1"));
            std.debug.assert(eql(try day24(a, "inp x\ninp z\nmul x 3\neql z x\neql z 0", 1), "39"));
        },
        25 => {
            std.debug.assert(try day25(a, "...\n...") == 1);
            std.debug.assert(try day25(a, ">>") == 1);
            if (day25(a, ">.")) |_| return error.MissingCycleGuard else |err| std.debug.assert(err == error.NonsettlingCucumberCycle);
        },
        else => return error.InvalidDay,
    }
}
