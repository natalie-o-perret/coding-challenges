const std = @import("std");
const Allocator = std.mem.Allocator;
const Op = enum { AND, OR, XOR };
const Gate = struct { a: usize, op: Op, b: usize, out: usize };
pub const Circuit = struct { names: []const []const u8, values: []?u1, gates: []const Gate };

const Builder = struct {
    a: Allocator,
    names: std.ArrayList([]const u8) = .empty,
    values: std.ArrayList(?u1) = .empty,
    index: std.StringHashMap(usize),

    fn intern(self: *Builder, name: []const u8) !usize {
        if (self.index.get(name)) |i| return i;
        if (name.len == 0) return error.InvalidName;
        for (name) |c| if (!std.ascii.isAlphanumeric(c)) return error.InvalidName;
        const i = self.names.items.len;
        try self.names.append(self.a, name);
        try self.values.append(self.a, null);
        try self.index.put(name, i);
        return i;
    }
};

pub fn parse(a: Allocator, source: []const u8) !Circuit {
    var b = Builder{ .a = a, .index = std.StringHashMap(usize).init(a) };
    defer b.index.deinit();
    var gates: std.ArrayList(Gate) = .empty;
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n "), '\n');
    var wiring = false;
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, "\r ");
        if (line.len == 0) {
            wiring = true;
            continue;
        }
        if (!wiring) {
            const colon = std.mem.indexOfScalar(u8, line, ':') orelse return error.InvalidInput;
            const name = try b.intern(line[0..colon]);
            const bit = std.mem.trim(u8, line[colon + 1 ..], " ");
            if (bit.len != 1 or (bit[0] != '0' and bit[0] != '1') or b.values.items[name] != null) return error.InvalidInput;
            b.values.items[name] = @intCast(bit[0] - '0');
        } else {
            var tokens = std.mem.tokenizeScalar(u8, line, ' ');
            var fields: [5][]const u8 = undefined;
            for (&fields) |*f| f.* = tokens.next() orelse return error.InvalidGate;
            if (tokens.next() != null or !std.mem.eql(u8, fields[3], "->")) return error.InvalidGate;
            const op = std.meta.stringToEnum(Op, fields[1]) orelse return error.InvalidGate;
            try gates.append(a, .{ .a = try b.intern(fields[0]), .op = op, .b = try b.intern(fields[2]), .out = try b.intern(fields[4]) });
        }
    }
    const defined = try a.alloc(bool, b.names.items.len);
    @memset(defined, false);
    for (b.values.items, 0..) |v, i| defined[i] = v != null;
    for (gates.items) |g| {
        if (defined[g.out]) return error.DuplicateOutput;
        defined[g.out] = true;
    }
    for (defined) |v| if (!v) return error.UndefinedWire;
    if (!wiring or gates.items.len == 0) return error.InvalidInput;
    return .{ .names = try b.names.toOwnedSlice(a), .values = try b.values.toOwnedSlice(a), .gates = try gates.toOwnedSlice(a) };
}

pub fn evaluate(a: Allocator, c: Circuit) !u128 {
    const values = try a.dupe(?u1, c.values);
    defer a.free(values);
    const done = try a.alloc(bool, c.gates.len);
    defer a.free(done);
    @memset(done, false);
    var remaining = c.gates.len;
    while (remaining > 0) {
        const before = remaining;
        for (c.gates, 0..) |g, i| {
            if (done[i]) continue;
            const x = values[g.a] orelse continue;
            const y = values[g.b] orelse continue;
            values[g.out] = switch (g.op) {
                .AND => x & y,
                .OR => x | y,
                .XOR => x ^ y,
            };
            done[i] = true;
            remaining -= 1;
        }
        if (remaining == before) return error.CyclicCircuit;
    }
    var bits = [_]bool{false} ** 128;
    var count: usize = 0;
    var answer: u128 = 0;
    for (c.names, 0..) |name, i| {
        if (name[0] != 'z') continue;
        const bit = try std.fmt.parseInt(usize, name[1..], 10);
        if (bit >= 128 or bits[bit]) return error.OutputDoesNotFitU128;
        bits[bit] = true;
        count += 1;
        answer |= @as(u128, values[i].?) << @as(u7, @intCast(bit));
    }
    for (bits[0..count]) |present| if (!present) return error.NonContiguousOutput;
    return answer;
}

fn find(c: Circuit, op: Op, x: usize, y: usize) ?usize {
    for (c.gates, 0..) |g, i| {
        if (g.op == op and ((g.a == x and g.b == y) or (g.a == y and g.b == x))) return i;
    }
    return null;
}

fn named(c: Circuit, name: []const u8) ?usize {
    for (c.names, 0..) |n, i| if (std.mem.eql(u8, n, name)) return i;
    return null;
}

fn wire(c: Circuit, prefix: u8, bit: usize, width: usize) ?usize {
    for (c.names, 0..) |name, i| {
        if (name.len == width + 1 and name[0] == prefix) {
            const index = std.fmt.parseInt(usize, name[1..], 10) catch continue;
            if (index == bit) return i;
        }
    }
    return null;
}

const Pair = struct { a: usize, b: usize };
const Requirement = struct { producer: usize, target: usize };
const Alternative = struct { op: Op, a: usize, b: usize, paired: bool };
const Repairer = struct {
    a: Allocator,
    c: Circuit,
    basic: [][2]usize,
    zs: []usize,
    count: usize,
    seen: std.StringHashMap(void),

    fn apply(self: *Repairer, outputs: []const usize, used: []const bool, swaps: []const Pair, requirements: []const Requirement) anyerror!?[]const Pair {
        const trial = try self.a.dupe(usize, outputs);
        const touched = try self.a.dupe(bool, used);
        var pairs: std.ArrayList(Pair) = .empty;
        try pairs.appendSlice(self.a, swaps);
        var changed = false;
        for (requirements) |r| {
            const current = trial[r.producer];
            if (current == r.target) continue;
            if (touched[current] or touched[r.target] or pairs.items.len >= self.count) return null;
            const other = std.mem.indexOfScalar(usize, trial, r.target) orelse return null;
            trial[r.producer] = r.target;
            trial[other] = current;
            touched[current] = true;
            touched[r.target] = true;
            try pairs.append(self.a, .{ .a = current, .b = r.target });
            changed = true;
        }
        if (!changed) return null;
        return self.search(trial, touched, pairs.items);
    }

    fn backtrack(self: *Repairer, outputs: []const usize, used: []const bool, swaps: []const Pair, alternatives: []const Alternative, requirements: []const Requirement) anyerror!?[]const Pair {
        if (requirements.len > 0) {
            if (try self.apply(outputs, used, swaps, requirements)) |result| return result;
        }
        var j = alternatives.len;
        while (j > 0) {
            j -= 1;
            const alt = alternatives[j];
            for (self.c.gates) |g| {
                if (g.op != alt.op or std.mem.indexOfScalar(usize, outputs, g.a) == null or std.mem.indexOfScalar(usize, outputs, g.b) == null) continue;
                if (alt.paired and find(self.c, .AND, g.a, g.b) == null) continue;
                for ([_][2]usize{ .{ g.a, g.b }, .{ g.b, g.a } }) |inputs| {
                    if (try self.apply(outputs, used, swaps, &.{ .{ .producer = alt.a, .target = inputs[0] }, .{ .producer = alt.b, .target = inputs[1] } })) |result| return result;
                }
            }
        }
        return null;
    }

    fn search(self: *Repairer, outputs: []const usize, used: []const bool, swaps: []const Pair) anyerror!?[]const Pair {
        const state = try std.mem.concat(self.a, u8, &.{ std.mem.sliceAsBytes(outputs), std.mem.sliceAsBytes(used) });
        const seen = try self.seen.getOrPut(state);
        if (seen.found_existing) return null;
        const p0 = self.basic[0][0];
        var carry = self.basic[0][1];
        if (outputs[p0] != self.zs[0]) return self.apply(outputs, used, swaps, &.{.{ .producer = p0, .target = self.zs[0] }});
        var alternatives: std.ArrayList(Alternative) = .empty;
        for (1..self.basic.len) |bit| {
            const p, const g = self.basic[bit];
            try alternatives.append(self.a, .{ .op = .XOR, .a = p, .b = carry, .paired = true });
            const s = find(self.c, .XOR, outputs[p], outputs[carry]) orelse return self.backtrack(outputs, used, swaps, alternatives.items, &.{});
            const h = find(self.c, .AND, outputs[p], outputs[carry]) orelse return self.backtrack(outputs, used, swaps, alternatives.items, &.{});
            if (outputs[s] != self.zs[bit]) return self.backtrack(outputs, used, swaps, alternatives.items, &.{.{ .producer = s, .target = self.zs[bit] }});
            try alternatives.append(self.a, .{ .op = .OR, .a = g, .b = h, .paired = false });
            carry = find(self.c, .OR, outputs[g], outputs[h]) orelse return self.backtrack(outputs, used, swaps, alternatives.items, &.{});
        }
        if (outputs[carry] != self.zs[self.basic.len]) return self.backtrack(outputs, used, swaps, alternatives.items, &.{.{ .producer = carry, .target = self.zs[self.basic.len] }});
        // The entire ripple recurrence matches, proving the adder for every input.
        if (swaps.len == self.count) return try self.a.dupe(Pair, swaps);
        return self.backtrack(outputs, used, swaps, alternatives.items, &.{});
    }
};

pub fn repair(a: Allocator, c: Circuit, pair_count: usize) ![]const u8 {
    var arena = std.heap.ArenaAllocator.init(a);
    defer arena.deinit();
    const temp = arena.allocator();
    var n: usize = 0;
    var ny: usize = 0;
    var width: usize = 0;
    for (c.names, c.values) |name, value| {
        if (value == null) continue;
        if (name[0] == 'x') {
            n += 1;
            width = name.len - 1;
        }
        if (name[0] == 'y') ny += 1;
    }
    if (n == 0 or n != ny) return error.InvalidAdderInputs;
    const basic = try temp.alloc([2]usize, n);
    const zs = try temp.alloc(usize, n + 1);
    for (0..n) |i| {
        const x = wire(c, 'x', i, width) orelse return error.NonContiguousInput;
        const y = wire(c, 'y', i, width) orelse return error.NonContiguousInput;
        basic[i] = .{ find(c, .XOR, x, y) orelse return error.MissingInputGate, find(c, .AND, x, y) orelse return error.MissingInputGate };
    }
    for (zs, 0..) |*z, i| z.* = wire(c, 'z', i, width) orelse return error.MissingOutput;
    var z_count: usize = 0;
    for (c.gates) |g| if (c.names[g.out][0] == 'z') {
        z_count += 1;
    };
    if (z_count != n + 1) return error.InvalidAdderOutputs;
    for (c.gates, 0..) |g, i| {
        for (c.gates[i + 1 ..]) |h| if (g.op == h.op and ((g.a == h.a and g.b == h.b) or (g.a == h.b and g.b == h.a))) return error.DuplicateExpression;
    }
    const original = try temp.alloc(usize, c.gates.len);
    for (c.gates, original) |g, *out| out.* = g.out;
    const used = try temp.alloc(bool, c.names.len);
    @memset(used, false);
    var r = Repairer{ .a = temp, .c = c, .basic = basic, .zs = zs, .count = pair_count, .seen = std.StringHashMap(void).init(temp) };
    const solution = try r.search(original, used, &.{}) orelse return error.NoDisjointRippleRepair;
    const names = try temp.alloc([]const u8, solution.len * 2);
    for (solution, 0..) |pair, i| {
        names[2 * i] = c.names[pair.a];
        names[2 * i + 1] = c.names[pair.b];
    }
    std.mem.sort([]const u8, names, {}, struct {
        fn less(_: void, x: []const u8, y: []const u8) bool {
            return std.mem.lessThan(u8, x, y);
        }
    }.less);
    return std.mem.join(a, ",", names);
}

const example =
    "x00: 1\nx01: 0\nx02: 1\nx03: 0\ny00: 0\ny01: 1\ny02: 1\ny03: 0\n\n" ++
    "x00 XOR y00 -> z00\nx00 AND y00 -> c01\nx01 XOR y01 -> p01\nx01 AND y01 -> g01\np01 XOR c01 -> z01\np01 AND c01 -> h01\ng01 OR h01 -> c02\n" ++
    "x02 XOR y02 -> p02\nx02 AND y02 -> g02\np02 XOR c02 -> z02\np02 AND c02 -> h02\ng02 OR h02 -> c03\nx03 XOR y03 -> p03\nx03 AND y03 -> g03\np03 XOR c03 -> z03\np03 AND c03 -> h03\ng03 OR h03 -> z04\n";

pub fn selfTest(a: Allocator) !void {
    var arena = std.heap.ArenaAllocator.init(a);
    defer arena.deinit();
    const temp = arena.allocator();
    const c = try parse(temp, example);
    std.debug.assert(try evaluate(temp, c) == 11);
    std.debug.assert((try repair(temp, c, 0)).len == 0);
    const gates = try temp.dupe(Gate, c.gates);
    for ([_][2][]const u8{ .{ "z00", "z01" }, .{ "z02", "z03" }, .{ "p01", "g01" }, .{ "p02", "g02" } }) |pair| {
        const x = named(c, pair[0]).?;
        const y = named(c, pair[1]).?;
        for (gates) |*g| {
            if (g.out == x) g.out = y else if (g.out == y) g.out = x;
        }
    }
    const broken = Circuit{ .names = c.names, .values = c.values, .gates = gates };
    std.debug.assert(std.mem.eql(u8, try repair(temp, broken, 4), "g01,g02,p01,p02,z00,z01,z02,z03"));
    for (0..16) |x| {
        for (0..16) |y| {
            for (0..4) |i| {
                c.values[wire(c, 'x', i, 2).?] = @intCast((x >> @as(u6, @intCast(i))) & 1);
                c.values[wire(c, 'y', i, 2).?] = @intCast((y >> @as(u6, @intCast(i))) & 1);
            }
            std.debug.assert(try evaluate(temp, c) == x + y);
        }
    }
}
