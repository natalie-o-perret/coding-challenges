const std = @import("std");
const State = struct { ip: usize, a: u64, b: u64, c: u64 };
fn run(alloc: std.mem.Allocator, p: []const u8, a0: u64, b0: u64, c0: u64, cap: usize) !?[]u8 {
    var ip: usize = 0;
    var a = a0;
    var b = b0;
    var c = c0;
    var output: std.ArrayList(u8) = .empty;
    errdefer output.deinit(alloc);
    var seen: std.AutoHashMap(State, void) = .init(alloc);
    defer seen.deinit();
    while (ip < p.len) {
        const state = State{ .ip = ip, .a = a, .b = b, .c = c };
        if (seen.contains(state)) {
            output.deinit(alloc);
            return null;
        }
        try seen.put(state, {});
        if (ip + 1 >= p.len) return error.TruncatedInstruction;
        const op = p[ip];
        const v = p[ip + 1];
        if ((op == 0 or op == 2 or op == 5 or op == 6 or op == 7) and v == 7) return error.InvalidCombo;
        const combo: u64 = switch (v) {
            0...3 => v,
            4 => a,
            5 => b,
            6 => c,
            else => 0,
        };
        const divided: u64 = if (combo >= 64) 0 else a >> @as(u6, @intCast(combo));
        var next = ip + 2;
        switch (op) {
            0 => a = divided,
            1 => b ^= v,
            2 => b = combo % 8,
            3 => {
                if (a != 0) next = v;
            },
            4 => b ^= c,
            5 => {
                try output.append(alloc, @intCast(combo % 8));
                if (output.items.len > cap) {
                    output.deinit(alloc);
                    return null;
                }
            },
            6 => b = divided,
            7 => c = divided,
            else => return error.InvalidOpcode,
        }
        ip = next;
    }
    return try output.toOwnedSlice(alloc);
}
fn matches(a: std.mem.Allocator, p: []const u8, value: u64, b: u64, c: u64, target: []const u8) !bool {
    const out = try run(a, p, value, b, c, target.len) orelse return false;
    defer a.free(out);
    return std.mem.eql(u8, out, target);
}
fn loopShift(p: []const u8) u6 {
    if (p.len < 2 or !std.mem.eql(u8, p[p.len - 2 ..], &.{ 3, 0 })) return 0;
    var b = false;
    var c = false;
    var shift: u6 = 0;
    var shifts: usize = 0;
    var outputs: usize = 0;
    var i: usize = 0;
    while (i < p.len - 2) : (i += 2) {
        const op = p[i];
        const v = p[i + 1];
        const combo = op == 0 or op == 2 or op == 5 or op == 6 or op == 7;
        if (op == 3 or (combo and ((v == 5 and !b) or (v == 6 and !c))) or (op == 1 and !b) or (op == 4 and !(b and c))) return 0;
        if (op == 0) {
            if (v < 1 or v > 3) return 0;
            shifts += 1;
            shift = @intCast(v);
        }
        if (op == 1 or op == 2 or op == 4 or op == 6) b = true;
        if (op == 7) c = true;
        if (op == 5) outputs += 1;
    }
    return if (shifts == 1 and outputs == 1) shift else 0;
}
fn quine(a: std.mem.Allocator, p: []const u8, b: u64, c: u64) !u64 {
    const shift = loopShift(p);
    var answer: u64 = 1;
    if (shift > 0) {
        // A loses shift bits and B/C have no incoming reads, so upper chunks reproduce suffixes.
        var candidates: std.ArrayList(u64) = .empty;
        defer candidates.deinit(a);
        try candidates.append(a, 0);
        var i = p.len;
        while (i > 0) {
            i -= 1;
            var next: std.ArrayList(u64) = .empty;
            errdefer next.deinit(a);
            for (candidates.items) |high| {
                if (high > @as(u64, std.math.maxInt(u64)) >> shift) continue;
                var low: u64 = 0;
                while (low < @as(u64, 1) << shift) : (low += 1) {
                    const value = (high << shift) | low;
                    if (try matches(a, p, value, b, c, p[i..])) try next.append(a, value);
                }
            }
            if (next.items.len == 0) return error.NoQuineWithinUint64;
            candidates.deinit(a);
            candidates = next;
        }
        answer = std.mem.min(u64, candidates.items);
    } else {
        // shortcut: unusual loops use exhaustive search, add symbolic execution if needed for speed.
        while (!try matches(a, p, answer, b, c, p)) answer = try std.math.add(u64, answer, 1);
    }
    std.debug.assert(try matches(a, p, answer, b, c, p));
    return answer;
}
fn solve(a: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    var regs: [3]u64 = undefined;
    for ([_][]const u8{ "Register A: ", "Register B: ", "Register C: " }, 0..) |name, i| {
        const line = lines.next() orelse return error.InvalidInput;
        if (!std.mem.startsWith(u8, line, name)) return error.InvalidInput;
        regs[i] = try std.fmt.parseInt(u64, line[name.len..], 10);
    }
    const line = lines.next() orelse return error.InvalidInput;
    if (!std.mem.startsWith(u8, line, "Program: ") or lines.next() != null) return error.InvalidInput;
    var p: std.ArrayList(u8) = .empty;
    defer p.deinit(a);
    var tokens = std.mem.splitScalar(u8, line[9..], ',');
    while (tokens.next()) |token| {
        const v = try std.fmt.parseInt(u8, token, 10);
        if (v > 7) return error.InvalidInput;
        try p.append(a, v);
    }
    if (p.items.len % 2 != 0) return error.InvalidInput;
    var i: usize = 0;
    while (i < p.items.len) : (i += 2) {
        const op = p.items[i];
        if ((op == 0 or op == 2 or op == 5 or op == 6 or op == 7) and p.items[i + 1] == 7) return error.InvalidCombo;
    }
    if (part == 2) return std.fmt.allocPrint(a, "{d}", .{try quine(a, p.items, regs[1], regs[2])});
    const output = try run(a, p.items, regs[0], regs[1], regs[2], std.math.maxInt(usize)) orelse return error.NonTerminating;
    defer a.free(output);
    var out: std.ArrayList(u8) = .empty;
    errdefer out.deinit(a);
    for (output, 0..) |v, k| {
        if (k > 0) try out.append(a, ',');
        try out.append(a, '0' + v);
    }
    return out.toOwnedSlice(a);
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try matches(a, &.{ 3, 3, 0, 5, 4, 3, 6, 0 }, 1, 0, 0, &.{1}));
    const sample = try run(a, &.{ 0, 1, 5, 4, 3, 0 }, 729, 0, 0, 20);
    defer if (sample) |v| a.free(v);
    std.debug.assert(sample != null and std.mem.eql(u8, sample.?, &.{ 4, 6, 3, 5, 6, 3, 5, 2, 1, 0 }));
    const all = try run(a, &.{ 6, 1, 7, 2, 4, 0, 1, 3, 2, 5, 5, 5 }, 20, 0, 0, 20);
    defer if (all) |v| a.free(v);
    std.debug.assert(all != null and std.mem.eql(u8, all.?, &.{4}));
    std.debug.assert(try run(a, &.{ 3, 0 }, 1, 0, 0, 20) == null);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(text);
    const answer = try solve(a, text, 1);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
