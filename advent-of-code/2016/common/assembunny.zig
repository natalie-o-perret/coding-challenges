const std = @import("std");
const Allocator = std.mem.Allocator;
const Operand = union(enum) { reg: usize, lit: i64 };
const Op = enum { cpy, inc, dec, jnz, tgl, out };
const Instruction = struct { op: Op, x: Operand, y: ?Operand };
const State = struct { ip: i64, registers: [4]i64, expected: i64, version: usize };
const Outcome = struct { value: i64, clock: bool };

fn operand(text: []const u8) !Operand {
    if (text.len == 1 and text[0] >= 'a' and text[0] <= 'd') return .{ .reg = text[0] - 'a' };
    return .{ .lit = try std.fmt.parseInt(i64, text, 10) };
}
fn register(x: Operand) ?usize {
    return switch (x) {
        .reg => |r| r,
        .lit => null,
    };
}
fn value(r: [4]i64, x: Operand) i64 {
    return switch (x) {
        .reg => |i| r[i],
        .lit => |n| n,
    };
}
fn parse(allocator: Allocator, text: []const u8) ![]Instruction {
    var code: std.ArrayList(Instruction) = .empty;
    var lines = std.mem.tokenizeScalar(u8, text, '\n');
    while (lines.next()) |line| {
        var words = std.mem.tokenizeAny(u8, line, " \t\r");
        const name = words.next() orelse continue;
        const op = std.meta.stringToEnum(Op, name) orelse return error.InvalidInstruction;
        const x = try operand(words.next() orelse return error.MissingOperand);
        const y = if (op == .cpy or op == .jnz) try operand(words.next() orelse return error.MissingOperand) else null;
        if (words.next() != null) return error.TooManyOperands;
        try code.append(allocator, .{ .op = op, .x = x, .y = y });
    }
    if (code.items.len == 0) return error.EmptyProgram;
    return code.toOwnedSlice(allocator);
}
fn jump(i: Instruction, x: Operand, offset: i64) bool {
    return i.op == .jnz and std.meta.eql(i.x, x) and i.y != null and std.meta.eql(i.y.?, Operand{ .lit = offset });
}
fn optimise(code: []Instruction, r: *[4]i64, pc: usize) usize {
    if (pc + 5 < code.len) {
        const p = code[pc];
        const q = code[pc + 1];
        const s = code[pc + 2];
        const t = code[pc + 3];
        const u = code[pc + 4];
        const v = code[pc + 5];
        const a = register(q.x);
        const b = register(s.x);
        const d = register(u.x);
        if (p.op == .cpy and q.op == .inc and s.op == .dec and u.op == .dec and jump(t, s.x, -2) and jump(v, u.x, -5) and p.y != null and std.meta.eql(p.y.?, s.x) and a != null and b != null and d != null and a.? != b.? and a.? != d.? and b.? != d.? and !std.meta.eql(p.x, q.x) and !std.meta.eql(p.x, s.x) and !std.meta.eql(p.x, u.x) and value(r.*, p.x) > 0 and r[d.?] > 0) {
            // Only collapse live, terminating loops whose counters and source do not alias.
            r[a.?] += value(r.*, p.x) * r[d.?];
            r[b.?] = 0;
            r[d.?] = 0;
            return 6;
        }
    }
    if (pc + 2 < code.len) {
        const p = code[pc];
        const q = code[pc + 1];
        const s = code[pc + 2];
        const a = register(p.x);
        const b = register(q.x);
        if (p.op == .inc and q.op == .dec and jump(s, q.x, -2) and a != null and b != null and a.? != b.? and r[b.?] > 0) {
            r[a.?] += r[b.?];
            r[b.?] = 0;
            return 3;
        }
    }
    return 0;
}
fn intern(allocator: Allocator, versions: *std.StringHashMap(usize), code: []Instruction) !usize {
    // Operands never change, so an exact opcode vector identifies the whole live program.
    const key = try allocator.alloc(u8, code.len);
    for (code, key) |instruction, *byte| byte.* = @intFromEnum(instruction.op);
    const entry = try versions.getOrPut(key);
    if (!entry.found_existing) entry.value_ptr.* = versions.count() - 1;
    return entry.value_ptr.*;
}
fn execute(allocator: Allocator, text: []const u8, initial_a: i64, initial_c: i64, clock: bool, fast: bool) !Outcome {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const code = try parse(a, text);
    var r = [4]i64{ initial_a, 0, initial_c, 0 };
    var ip: i64 = 0;
    var emitted: i64 = 0;
    var expected: i64 = 0;
    var seen = std.AutoHashMap(State, i64).init(a);
    var versions = std.StringHashMap(usize).init(a);
    var version = try intern(a, &versions, code);
    while (ip >= 0 and ip < @as(i64, @intCast(code.len))) {
        if (clock) {
            const state = State{ .ip = ip, .registers = r, .expected = expected, .version = version };
            const entry = try seen.getOrPut(state);
            if (entry.found_existing) return .{ .value = r[0], .clock = emitted > entry.value_ptr.* };
            entry.value_ptr.* = emitted;
        }
        const pc: usize = @intCast(ip);
        const skip = if (fast) optimise(code, &r, pc) else 0;
        if (skip > 0) {
            ip += @intCast(skip);
            continue;
        }
        const i = code[pc];
        var offset: i64 = 1;
        switch (i.op) {
            .cpy => if (register(i.y.?)) |j| {
                r[j] = value(r, i.x);
            },
            .inc => if (register(i.x)) |j| {
                r[j] += 1;
            },
            .dec => if (register(i.x)) |j| {
                r[j] -= 1;
            },
            .jnz => if (value(r, i.x) != 0) {
                offset = value(r, i.y.?);
            },
            .tgl => {
                const delta = value(r, i.x);
                if (delta >= -ip and delta < @as(i64, @intCast(code.len)) - ip) {
                    const target = ip + delta;
                    const old = &code[@intCast(target)];
                    old.op = if (old.y == null) (if (old.op == .inc) .dec else .inc) else (if (old.op == .jnz) .cpy else .jnz);
                    version = try intern(a, &versions, code);
                }
            },
            .out => if (clock) {
                if (value(r, i.x) != expected) return .{ .value = r[0], .clock = false };
                expected = 1 - expected;
                emitted += 1;
            },
        }
        if (offset < -ip or offset >= @as(i64, @intCast(code.len)) - ip) return .{ .value = r[0], .clock = false };
        ip += offset;
    }
    return .{ .value = r[0], .clock = false };
}

pub fn run(allocator: Allocator, text: []const u8, initial_a: i64, initial_c: i64) !i64 {
    return (try execute(allocator, text, initial_a, initial_c, false, true)).value;
}
pub fn solve(allocator: Allocator, text: []const u8, initial_c: i64) !i64 {
    return run(allocator, text, 0, initial_c);
}
pub fn isClock(allocator: Allocator, text: []const u8, seed: i64) !bool {
    return (try execute(allocator, text, seed, 0, true, true)).clock;
}
pub fn clockSeed(allocator: Allocator, text: []const u8) !i64 {
    var seed: i64 = 1;
    while (!try isClock(allocator, text, seed)) : (seed += 1) {}
    return seed;
}
pub fn selfTest(allocator: Allocator) !void {
    std.debug.assert(try solve(allocator, "cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0) == 42);
    std.debug.assert(try run(allocator, "cpy 2 a\ntgl a\ntgl a\ntgl a\ncpy 1 a\ndec a\ndec a", 0, 0) == 3);
    std.debug.assert(try run(allocator, "cpy 1 2\ninc 2\ninc a", 0, 0) == 1);
    std.debug.assert(try run(allocator, "inc a\ntgl 9223372036854775807\ninc a\njnz 1 9223372036854775807", 0, 0) == 2);
    for ([_][]const u8{
        "cpy 3 b\ncpy 2 d\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
        "cpy 2 b\ncpy 2 d\ncpy b c\ninc b\ndec c\njnz c -2\ndec d\njnz d -5\ncpy b a",
        "cpy 3 b\ncpy 2 d\ntgl 2\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
    }) |code| {
        std.debug.assert((try execute(allocator, code, 0, 0, false, true)).value == (try execute(allocator, code, 0, 0, false, false)).value);
    }
    std.debug.assert(try isClock(allocator, "out 0\nout 1\njnz 1 -2", 1));
    std.debug.assert(!try isClock(allocator, "out 0\nout 1", 1));
    std.debug.assert(!try isClock(allocator, "out 0\nout 1\ntgl -2\njnz 1 -3", 1));
    std.debug.assert(!try isClock(allocator, "jnz 1 0", 1));
    std.debug.assert(!try isClock(allocator, "cpy 100 b\nout 0\nout 1\ndec b\njnz b -3\nout 0\nout 0", 1));
    std.debug.assert(try clockSeed(allocator, "dec a\nout a\ninc a\nout a\njnz 1 -4") == 1);
    std.debug.assert(try clockSeed(allocator, "out 0\nout 1\njnz 1 -2") == 1);
}
