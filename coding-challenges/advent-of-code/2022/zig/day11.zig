const std = @import("std");
const c = @import("common.zig");
const Big = std.math.big.int.Managed;
const Worry = struct { big: ?Big = null, residues: []u64 = &.{} };
const Monkey = struct {
    items: std.ArrayList(Worry) = .empty,
    op: u8,
    old: bool,
    operand: Big,
    operand_residues: []u64 = &.{},
    divisor: u64,
    yes: usize,
    no: usize,
    inspections: u64 = 0,
};
fn lastNumber(line: []const u8) !u64 {
    const space = std.mem.lastIndexOfScalar(u8, line, ' ') orelse return error.InvalidTest;
    return std.fmt.parseInt(u64, line[space + 1 ..], 10);
}
pub fn business(a: c.Allocator, source: []const u8, rounds: usize, relief: bool) !u128 {
    const ls = try c.lines(a, source);
    var ms: std.ArrayList(Monkey) = .empty;
    var i: usize = 0;
    while (i < ls.len) {
        if (ls[i].len == 0) {
            i += 1;
            continue;
        }
        if (i + 5 >= ls.len) return error.IncompleteMonkey;
        const id = try c.ints(a, ls[i]);
        if (id.len != 1 or id[0] != ms.items.len) return error.InvalidMonkeyId;
        const operation = std.mem.trim(u8, ls[i + 2], " ");
        if (!std.mem.startsWith(u8, operation, "Operation: new = old ") or operation.len < 23) return error.InvalidOperation;
        const op = operation[21];
        if ((op != '+' and op != '*') or operation[22] != ' ') return error.InvalidOperation;
        const operand = operation[23..];
        const divisor = try lastNumber(ls[i + 3]);
        const yes = try c.ints(a, ls[i + 4]);
        const no = try c.ints(a, ls[i + 5]);
        if (divisor == 0 or yes.len != 1 or no.len != 1 or yes[0] < 0 or no[0] < 0) return error.InvalidTest;
        var m = Monkey{ .op = op, .old = std.mem.eql(u8, operand, "old"), .operand = try Big.initSet(std.heap.page_allocator, @as(u8, 0)), .divisor = divisor, .yes = @intCast(yes[0]), .no = @intCast(no[0]) };
        if (!m.old) {
            try m.operand.setString(10, operand);
            if (!m.operand.isPositive()) return error.NegativeOperand;
        }
        const colon = std.mem.indexOfScalar(u8, ls[i + 1], ':') orelse return error.InvalidItems;
        var items = std.mem.tokenizeAny(u8, ls[i + 1][colon + 1 ..], ", ");
        while (items.next()) |value| {
            var big = try Big.init(std.heap.page_allocator);
            errdefer big.deinit();
            try big.setString(10, value);
            if (!big.isPositive()) return error.NegativeWorry;
            try m.items.append(a, .{ .big = big });
        }
        try ms.append(a, m);
        i += 6;
    }
    if (ms.items.len < 2) return error.NotEnoughMonkeys;
    defer for (ms.items) |m| {
        var operand = m.operand;
        operand.deinit();
        for (m.items.items) |item| if (item.big) |v| {
            var value = v;
            value.deinit();
        };
    };
    for (ms.items) |*m| {
        if (m.yes >= ms.items.len or m.no >= ms.items.len) return error.InvalidTarget;
        if (!relief) {
            m.operand_residues = try a.alloc(u64, ms.items.len);
            for (ms.items, m.operand_residues) |other, *r| r.* = try residue(m.operand, other.divisor);
            for (m.items.items) |*item| {
                item.residues = try a.alloc(u64, ms.items.len);
                for (ms.items, item.residues) |other, *r| r.* = try residue(item.big.?, other.divisor);
                item.big.?.deinit();
                item.big = null;
            }
        }
    }
    var three = try Big.initSet(std.heap.page_allocator, @as(u8, 3));
    defer three.deinit();
    for (0..rounds) |_| for (0..ms.items.len) |mi| {
        var cursor: usize = 0;
        while (cursor < ms.items[mi].items.items.len) : (cursor += 1) {
            var item = ms.items[mi].items.items[cursor];
            ms.items[mi].items.items[cursor].big = null;
            const m = &ms.items[mi];
            m.inspections += 1;
            var divisible = false;
            if (relief) {
                var rhs = if (m.old) try item.big.?.clone() else try m.operand.clone();
                defer rhs.deinit();
                var changed = try Big.init(std.heap.page_allocator);
                defer changed.deinit();
                if (m.op == '+') try changed.add(&item.big.?, &rhs) else try changed.mul(&item.big.?, &rhs);
                var remainder = try Big.init(std.heap.page_allocator);
                defer remainder.deinit();
                try Big.divFloor(&item.big.?, &remainder, &changed, &three);
                var divisor = try Big.initSet(std.heap.page_allocator, m.divisor);
                defer divisor.deinit();
                try Big.divFloor(&changed, &remainder, &item.big.?, &divisor);
                divisible = remainder.toConst().orderAgainstScalar(0) == .eq;
            } else {
                for (ms.items, item.residues, 0..) |other, *r, ri| {
                    const right: u128 = if (m.old) r.* else m.operand_residues[ri];
                    r.* = @intCast((if (m.op == '+') @as(u128, r.*) + right else @as(u128, r.*) * right) % other.divisor);
                }
                divisible = item.residues[mi] == 0;
            }
            const target = if (divisible) m.yes else m.no;
            try ms.items[target].items.append(a, item);
        }
        ms.items[mi].items.clearRetainingCapacity();
    };
    var first: u64 = 0;
    var second: u64 = 0;
    for (ms.items) |m| {
        if (m.inspections >= first) {
            second = first;
            first = m.inspections;
        } else second = @max(second, m.inspections);
    }
    return @as(u128, first) * second;
}
fn residue(value: Big, modulus: u64) !u64 {
    var divisor = try Big.initSet(std.heap.page_allocator, modulus);
    defer divisor.deinit();
    var quotient = try Big.init(std.heap.page_allocator);
    defer quotient.deinit();
    var remainder = try Big.init(std.heap.page_allocator);
    defer remainder.deinit();
    try Big.divTrunc(&quotient, &remainder, &value, &divisor);
    return remainder.toInt(u64);
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    return c.answer(a, try business(a, source, if (part == 1) 20 else 10000, part == 1));
}
pub fn tests(a: c.Allocator) !void {
    const sample = "Monkey 0:\n  Starting items: 79, 98\n  Operation: new = old * 19\n  Test: divisible by 23\n    If true: throw to monkey 2\n    If false: throw to monkey 3\n\nMonkey 1:\n  Starting items: 54, 65, 75, 74\n  Operation: new = old + 6\n  Test: divisible by 19\n    If true: throw to monkey 2\n    If false: throw to monkey 0\n\nMonkey 2:\n  Starting items: 79, 60, 97\n  Operation: new = old * old\n  Test: divisible by 13\n    If true: throw to monkey 1\n    If false: throw to monkey 3\n\nMonkey 3:\n  Starting items: 74\n  Operation: new = old + 3\n  Test: divisible by 17\n    If true: throw to monkey 0\n    If false: throw to monkey 1\n";
    std.debug.assert(try business(a, sample, 20, true) == 10605);
    std.debug.assert(try business(a, sample, 10000, false) == 2713310158);
    const self = "Monkey 0:\n  Starting items: 0\n  Operation: new = old + 1\n  Test: divisible by 2\n    If true: throw to monkey 1\n    If false: throw to monkey 0\n\nMonkey 1:\n  Starting items:\n  Operation: new = old + 0\n  Test: divisible by 1\n    If true: throw to monkey 0\n    If false: throw to monkey 0\n";
    std.debug.assert(try business(a, self, 1, false) == 2);
    const large = "Monkey 0:\n Starting items: 18446744073709551615\n Operation: new = old * old\n Test: divisible by 3\n If true: throw to monkey 1\n If false: throw to monkey 2\n\nMonkey 1:\n Starting items: 1\n Operation: new = old + 0\n Test: divisible by 1\n If true: throw to monkey 2\n If false: throw to monkey 2\n\nMonkey 2:\n Starting items:\n Operation: new = old + 0\n Test: divisible by 1\n If true: throw to monkey 0\n If false: throw to monkey 0\n";
    std.debug.assert(try business(a, large, 1, false) == 4);
}
