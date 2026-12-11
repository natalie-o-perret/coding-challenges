const std = @import("std");
const Instruction = struct { op: enum { acc, jmp, nop }, n: i64 };
const Run = struct { done: bool, acc: i64, pc: i64 };
fn run(a: std.mem.Allocator, code: []const Instruction, flip: ?usize) !Run {
    const seen = try a.alloc(bool, code.len);
    defer a.free(seen);
    @memset(seen, false);
    var pc: i64 = 0;
    var acc: i64 = 0;
    while (pc >= 0 and pc < code.len) {
        const i: usize = @intCast(pc);
        if (seen[i]) break;
        seen[i] = true;
        var op = code[i].op;
        const n = code[i].n;
        if (flip == i) op = if (op == .jmp) .nop else .jmp;
        if (op == .acc) acc = std.math.add(i64, acc, n) catch return .{ .done = false, .acc = acc, .pc = -1 };
        pc = std.math.add(i64, pc, if (op == .jmp) n else 1) catch return .{ .done = false, .acc = acc, .pc = -1 };
    }
    return .{ .done = pc == code.len, .acc = acc, .pc = pc };
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part: usize) !i64 {
    var code: std.ArrayList(Instruction) = .empty;
    defer code.deinit(a);
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len < 6 or line[3] != ' ' or (line[4] != '+' and line[4] != '-')) return error.InvalidInstruction;
        for (line[5..]) |c| if (!std.ascii.isDigit(c)) return error.InvalidInstruction;
        const op = std.meta.stringToEnum(@FieldType(Instruction, "op"), line[0..3]) orelse return error.InvalidInstruction;
        try code.append(a, .{ .op = op, .n = try std.fmt.parseInt(i64, line[4..], 10) });
    }
    if (part == 1) {
        const r = try run(a, code.items, null);
        if (r.pc < 0 or r.pc > code.items.len) return error.InvalidProgramCounter;
        return r.acc;
    }
    for (code.items, 0..) |op, i| if (op.op != .acc) {
        const r = try run(a, code.items, i);
        if (r.done) return r.acc;
    };
    return error.NoRepair;
}
