const std = @import("std");
const Op = enum { hlf, tpl, inc, jmp, jie, jio };
const Instruction = struct { op: Op, reg: usize = 0, offset: i64 = 0 };

fn register(name: []const u8) !usize {
    if (std.mem.eql(u8, name, "a")) return 0;
    if (std.mem.eql(u8, name, "b")) return 1;
    return error.InvalidRegister;
}

// shortcut: registers fit u64 for this puzzle, use bignums for wider programs.
fn execute(allocator: std.mem.Allocator, source: []const u8, initial_a: u64) ![2]u64 {
    var program: std.ArrayList(Instruction) = .empty;
    defer program.deinit(allocator);
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        var parts = std.mem.tokenizeAny(u8, line, " \t,");
        const name = parts.next() orelse continue;
        const op = std.meta.stringToEnum(Op, name) orelse return error.InvalidInstruction;
        const arg = parts.next() orelse return error.MissingArgument;
        var ins: Instruction = .{ .op = op };
        switch (op) {
            .hlf, .tpl, .inc => ins.reg = try register(arg),
            .jmp => ins.offset = try std.fmt.parseInt(i64, arg, 10),
            .jie, .jio => {
                ins.reg = try register(arg);
                ins.offset = try std.fmt.parseInt(i64, parts.next() orelse return error.MissingOffset, 10);
            },
        }
        if (parts.next() != null) return error.ExtraArgument;
        try program.append(allocator, ins);
    }
    var registers = [2]u64{ initial_a, 0 };
    var ip: i64 = 0;
    while (ip >= 0 and ip < program.items.len) {
        const ins = program.items[@intCast(ip)];
        const r = &registers[ins.reg];
        var step: i64 = 1;
        switch (ins.op) {
            .hlf => r.* /= 2,
            .tpl => r.* = try std.math.mul(u64, r.*, 3),
            .inc => r.* = try std.math.add(u64, r.*, 1),
            .jmp => step = ins.offset,
            .jie => {
                if (r.* % 2 == 0) step = ins.offset;
            },
            .jio => {
                if (r.* == 1) step = ins.offset;
            },
        }
        ip = try std.math.add(i64, ip, step);
    }
    return registers;
}

fn check(allocator: std.mem.Allocator, source: []const u8, initial: u64, expected: [2]u64) !void {
    const result = try execute(allocator, source, initial);
    std.debug.assert(std.mem.eql(u64, &result, &expected));
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    try check(a, "inc a\njio a, +2\ntpl a\ninc a\n", 0, .{ 2, 0 });
    try check(a, "inc a\ntpl a\ninc a\nhlf a\njio a, +2\njmp -2\ninc b\n", 0, .{ 1, 1 });
    try check(a, "jie a, +2\ninc b\ninc b\n", 0, .{ 0, 1 });
    try check(a, "jie a, +2\ninc b\ninc b\n", 1, .{ 1, 2 });
    try check(a, "jmp -1\ninc b\n", 0, .{ 0, 0 });
    try check(a, "jio a, +2\ninc b\ninc b\n", 0, .{ 0, 2 });
    try check(a, "jio a, +2\ninc b\ninc b\n", 1, .{ 1, 1 });
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const result = try execute(a, input, 0);
    std.debug.print("Zig: {d}\n", .{result[1]});
}
