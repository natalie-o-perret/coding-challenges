const std = @import("std");
const Op = enum { snd, rcv, set, add, sub, mul, mod, jgz, jnz };
const Operand = union(enum) { reg: usize, literal: i64 };
const Instruction = struct { op: Op, x: Operand, y: Operand };

fn operand(token: []const u8) !Operand {
    if (token.len == 1 and std.ascii.isLower(token[0])) return .{ .reg = token[0] - 'a' };
    const digits = if (token.len > 0 and (token[0] == '+' or token[0] == '-')) token[1..] else token;
    if (digits.len == 0) return error.InvalidOperand;
    for (digits) |c| if (!std.ascii.isDigit(c)) return error.InvalidOperand;
    return .{ .literal = try std.fmt.parseInt(i64, token, 10) };
}

fn parse(a: std.mem.Allocator, source: []const u8) ![]Instruction {
    var output: std.ArrayList(Instruction) = .empty;
    errdefer output.deinit(a);
    var lines = std.mem.tokenizeScalar(u8, source, '\n');
    while (lines.next()) |line| {
        var parts = std.mem.tokenizeAny(u8, line, " \t\r");
        const name = parts.next() orelse continue;
        const op = std.meta.stringToEnum(Op, name) orelse return error.InvalidInstruction;
        const x = try operand(parts.next() orelse return error.MissingOperand);
        const y: Operand = if (op == .snd or op == .rcv) .{ .literal = 0 } else try operand(parts.next() orelse return error.MissingOperand);
        if (parts.next() != null) return error.ExtraOperand;
        switch (op) {
            .set, .add, .sub, .mul, .mod => if (x != .reg) return error.InvalidDestination,
            else => {},
        }
        try output.append(a, .{ .op = op, .x = x, .y = y });
    }
    return output.toOwnedSlice(a);
}

fn value(arg: Operand, registers: *const [26]i64) i64 {
    return switch (arg) {
        .reg => |r| registers[r],
        .literal => |n| n,
    };
}

fn advance(ins: Instruction, registers: *[26]i64, ip: i64) !i64 {
    const x = value(ins.x, registers);
    const y = value(ins.y, registers);
    var step: i64 = 1;
    switch (ins.op) {
        .set => registers[ins.x.reg] = y,
        .add => registers[ins.x.reg] = try std.math.add(i64, x, y),
        .sub => registers[ins.x.reg] = try std.math.sub(i64, x, y),
        .mul => registers[ins.x.reg] = try std.math.mul(i64, x, y),
        .mod => {
            if (y == 0) return error.ModuloByZero;
            registers[ins.x.reg] = if (x == std.math.minInt(i64) and y == -1) 0 else @rem(x, y);
        },
        .jgz => {
            if (x > 0) step = y;
        },
        .jnz => {
            if (x != 0) step = y;
        },
        else => return error.UnexpectedMessageInstruction,
    }
    return std.math.add(i64, ip, step);
}

pub fn recover(a: std.mem.Allocator, source: []const u8) !i64 {
    const program = try parse(a, source);
    defer a.free(program);
    var registers = [_]i64{0} ** 26;
    var ip: i64 = 0;
    var sound: ?i64 = null;
    while (ip >= 0 and ip < program.len) {
        const ins = program[@intCast(ip)];
        switch (ins.op) {
            .snd => {
                sound = value(ins.x, &registers);
                ip = try std.math.add(i64, ip, 1);
            },
            .rcv => {
                if (value(ins.x, &registers) != 0) return sound orelse error.RecoveryBeforeSound;
                ip = try std.math.add(i64, ip, 1);
            },
            else => ip = try advance(ins, &registers, ip),
        }
    }
    return error.NoRecovery;
}

pub fn duet(a: std.mem.Allocator, source: []const u8) !i64 {
    const program = try parse(a, source);
    defer a.free(program);
    for (program) |ins| if (ins.op == .rcv and ins.x != .reg) return error.InvalidDestination;
    var registers = [_][26]i64{[_]i64{0} ** 26} ** 2;
    registers[1]['p' - 'a'] = 1;
    var queues = [_]std.ArrayList(i64){ .empty, .empty };
    defer for (&queues) |*queue| queue.deinit(a);
    var heads = [_]usize{ 0, 0 };
    var ips = [_]i64{ 0, 0 };
    var sent = [_]i64{ 0, 0 };
    while (true) {
        var progress = false;
        for (0..2) |p| {
            const ip = ips[p];
            if (ip < 0 or ip >= program.len) continue;
            const ins = program[@intCast(ip)];
            switch (ins.op) {
                .rcv => {
                    if (heads[p] == queues[p].items.len) continue;
                    registers[p][ins.x.reg] = queues[p].items[heads[p]];
                    heads[p] += 1;
                    if (heads[p] == queues[p].items.len) {
                        queues[p].clearRetainingCapacity();
                        heads[p] = 0;
                    }
                    ips[p] = try std.math.add(i64, ip, 1);
                },
                .snd => {
                    try queues[1 - p].append(a, value(ins.x, &registers[p]));
                    sent[p] = try std.math.add(i64, sent[p], 1);
                    ips[p] = try std.math.add(i64, ip, 1);
                },
                else => ips[p] = try advance(ins, &registers[p], ip),
            }
            progress = true;
        }
        if (!progress) return sent[1];
    }
}

fn execute(program: []const Instruction, initial: i64) !struct { count: i64, h: i64 } {
    for (program) |ins| if (ins.op == .snd or ins.op == .rcv) return error.MessageInCoprocessor;
    var registers = [_]i64{0} ** 26;
    registers[0] = initial;
    var ip: i64 = 0;
    var count: i64 = 0;
    while (ip >= 0 and ip < program.len) {
        const ins = program[@intCast(ip)];
        if (ins.op == .mul) count = try std.math.add(i64, count, 1);
        ip = try advance(ins, &registers, ip);
    }
    return .{ .count = count, .h = registers['h' - 'a'] };
}

pub fn mulCount(a: std.mem.Allocator, source: []const u8) !i64 {
    const program = try parse(a, source);
    defer a.free(program);
    return (try execute(program, 0)).count;
}

const template =
    \\set b 0
    \\set c b
    \\jnz a 2
    \\jnz 1 5
    \\mul b 0
    \\sub b 0
    \\set c b
    \\sub c 0
    \\set f 1
    \\set d 2
    \\set e 2
    \\set g d
    \\mul g e
    \\sub g b
    \\jnz g 2
    \\set f 0
    \\sub e -1
    \\set g e
    \\sub g b
    \\jnz g -8
    \\sub d -1
    \\set g d
    \\sub g b
    \\jnz g -13
    \\jnz f 2
    \\sub h -1
    \\set g b
    \\sub g c
    \\jnz g 2
    \\jnz 1 3
    \\sub b 0
    \\jnz 1 -23
;

fn composite(n: i64) bool {
    var d: i64 = 2;
    while (d <= @divTrunc(n, d)) : (d += 1) if (@rem(n, d) == 0) return true;
    return false;
}

pub fn coprocessor(a: std.mem.Allocator, source: []const u8) !i64 {
    const program = try parse(a, source);
    defer a.free(program);
    const expected = try parse(a, template);
    defer a.free(expected);
    var matches = program.len == expected.len;
    if (matches) for (program, expected, 0..) |ins, check, i| {
        const varying = i == 0 or i == 4 or i == 5 or i == 7 or i == 30;
        if (ins.op != check.op or !std.meta.eql(ins.x, check.x) or (if (varying) ins.y != .literal else !std.meta.eql(ins.y, check.y))) {
            matches = false;
            break;
        }
    };
    // Negation can overflow even when the program exits before the increment.
    if (matches and program[30].y.literal != std.math.minInt(i64)) {
        const start = try std.math.sub(i64, try std.math.mul(i64, program[0].y.literal, program[4].y.literal), program[5].y.literal);
        const end = try std.math.sub(i64, start, program[7].y.literal);
        const step = try std.math.sub(i64, 0, program[30].y.literal);
        // The entire template and terminating bounds prove the factor-loop rewrite.
        if (start >= 3 and end >= start and step > 0 and @rem(end - start, step) == 0) {
            var n = start;
            var count: i64 = 0;
            while (true) {
                if (composite(n)) count = try std.math.add(i64, count, 1);
                if (n == end) return count;
                n = try std.math.add(i64, n, step);
            }
        }
    }
    return (try execute(program, 1)).h;
}
