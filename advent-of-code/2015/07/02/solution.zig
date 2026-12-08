const std = @import("std");

const Operand = union(enum) { literal: u16, wire: []const u8 };
const Operation = enum { assign, invert, bit_and, bit_or, left_shift, right_shift };
const Expression = struct { operation: Operation, left: Operand, right: Operand = .{ .literal = 0 } };
const Circuit = std.StringHashMap(Expression);

fn isWire(value: []const u8) bool {
    if (value.len == 0) return false;
    for (value) |c| if (!std.ascii.isLower(c)) return false;
    return true;
}

fn operand(value: []const u8) !Operand {
    if (isWire(value)) return .{ .wire = value };
    if (value.len == 0) return error.InvalidOperand;
    for (value) |c| if (!std.ascii.isDigit(c)) return error.InvalidOperand;
    return .{ .literal = try std.fmt.parseInt(u16, value, 10) };
}

fn parse(allocator: std.mem.Allocator, source: []const u8) !Circuit {
    var circuit = Circuit.init(allocator);
    errdefer circuit.deinit();
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |line| {
        var words = std.mem.tokenizeAny(u8, line, &std.ascii.whitespace);
        var tokens: [5][]const u8 = undefined;
        var count: usize = 0;
        while (words.next()) |word| {
            if (count == tokens.len) return error.InvalidInstruction;
            tokens[count] = word;
            count += 1;
        }
        if (count == 0) continue;
        if (count < 3 or !std.mem.eql(u8, tokens[count - 2], "->") or !isWire(tokens[count - 1])) return error.InvalidInstruction;
        const wire = tokens[count - 1];
        const expression: Expression = switch (count) {
            3 => .{ .operation = .assign, .left = try operand(tokens[0]) },
            4 => blk: {
                if (!std.mem.eql(u8, tokens[0], "NOT")) return error.InvalidInstruction;
                break :blk .{ .operation = .invert, .left = try operand(tokens[1]) };
            },
            5 => blk: {
                const operation: Operation = if (std.mem.eql(u8, tokens[1], "AND")) .bit_and else if (std.mem.eql(u8, tokens[1], "OR")) .bit_or else if (std.mem.eql(u8, tokens[1], "LSHIFT")) .left_shift else if (std.mem.eql(u8, tokens[1], "RSHIFT")) .right_shift else return error.InvalidInstruction;
                break :blk .{ .operation = operation, .left = try operand(tokens[0]), .right = try operand(tokens[2]) };
            },
            else => return error.InvalidInstruction,
        };
        if (circuit.contains(wire)) return error.DuplicateWire;
        try circuit.put(wire, expression);
    }
    return circuit;
}

const Resolver = struct {
    circuit: *const Circuit,
    cache: std.StringHashMap(u16),
    visiting: std.StringHashMap(void),

    fn value(self: *Resolver, item: Operand) anyerror!u16 {
        return switch (item) {
            .literal => |literal| literal,
            .wire => |wire| self.resolve(wire),
        };
    }

    fn resolve(self: *Resolver, wire: []const u8) anyerror!u16 {
        if (self.cache.get(wire)) |cached| return cached;
        const expression = self.circuit.get(wire) orelse return error.MissingWire;
        if (self.visiting.contains(wire)) return error.CircuitCycle;
        try self.visiting.put(wire, {});
        const left = try self.value(expression.left);
        const right = try self.value(expression.right);
        const result: u16 = switch (expression.operation) {
            .assign => left,
            .invert => ~left,
            .bit_and => left & right,
            .bit_or => left | right,
            .left_shift => if (right >= 16) 0 else left << @intCast(right),
            .right_shift => if (right >= 16) 0 else left >> @intCast(right),
        };
        _ = self.visiting.remove(wire);
        try self.cache.put(wire, result);
        return result;
    }
};

fn evaluate(allocator: std.mem.Allocator, circuit: *const Circuit) !std.StringHashMap(u16) {
    var resolver = Resolver{ .circuit = circuit, .cache = std.StringHashMap(u16).init(allocator), .visiting = std.StringHashMap(void).init(allocator) };
    errdefer resolver.cache.deinit();
    defer resolver.visiting.deinit();
    var wires = circuit.keyIterator();
    while (wires.next()) |wire| _ = try resolver.resolve(wire.*);
    return resolver.cache;
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !u16 {
    var circuit = try parse(allocator, source);
    defer circuit.deinit();
    const first = blk: {
        var values = try evaluate(allocator, &circuit);
        defer values.deinit();
        break :blk values.get("a") orelse return error.MissingWire;
    };
    try circuit.put("b", .{ .operation = .assign, .left = .{ .literal = first } });
    var values = try evaluate(allocator, &circuit);
    defer values.deinit();
    return values.get("a") orelse error.MissingWire;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    var sample = try parse(allocator, "123 -> x\n456 -> y\nx AND y -> d\nx OR y -> e\nx LSHIFT 2 -> f\ny RSHIFT 2 -> g\nNOT x -> h\nNOT y -> i");
    defer sample.deinit();
    var values = try evaluate(allocator, &sample);
    defer values.deinit();
    for ([_][]const u8{ "d", "e", "f", "g", "h", "i" }, [_]u16{ 72, 507, 492, 114, 65412, 65079 }) |wire, expected| std.debug.assert(values.get(wire).? == expected);
    std.debug.assert(try solve(allocator, "b LSHIFT 1 -> a\n1 -> b") == 4);
    std.debug.assert(try solve(allocator, "65535 LSHIFT 1 -> a") == 65534);
    std.debug.assert(try solve(allocator, "1 LSHIFT 16 -> a") == 0);
    std.debug.assert(try solve(allocator, "NOT 65535 -> a") == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .limited(1024 * 1024));
    defer allocator.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(allocator, input)});
}
