const std = @import("std");
const c = @import("common.zig");
const Big = std.math.big.int.Managed;
const Rational = struct {
    n: Big,
    d: Big,
    fn integer(a: c.Allocator, s: []const u8) !Rational {
        var n = try Big.init(a);
        try n.setString(10, s);
        return .{ .n = n, .d = try Big.initSet(a, @as(u8, 1)) };
    }
    fn apply(a: c.Allocator, op: u8, left: Rational, right: Rational) !Rational {
        var n = try Big.init(a);
        var d = try Big.init(a);
        var x = try Big.init(a);
        var y = try Big.init(a);
        switch (op) {
            '+', '-' => {
                try x.mul(&left.n, &right.d);
                try y.mul(&right.n, &left.d);
                if (op == '+') try n.add(&x, &y) else try n.sub(&x, &y);
                try d.mul(&left.d, &right.d);
            },
            '*' => {
                try n.mul(&left.n, &right.n);
                try d.mul(&left.d, &right.d);
            },
            '/' => {
                if (right.n.eqlZero()) return error.DivisionByZero;
                try n.mul(&left.n, &right.d);
                try d.mul(&left.d, &right.n);
            },
            else => return error.InvalidOperator,
        }
        if (!d.isPositive()) {
            d.negate();
            n.negate();
        }
        try x.copy(n.toConst().abs());
        var gcd = try Big.init(a);
        try gcd.gcd(&x, &d);
        var remainder = try Big.init(a);
        try Big.divTrunc(&x, &remainder, &n, &gcd);
        try Big.divTrunc(&y, &remainder, &d, &gcd);
        return .{ .n = x, .d = y };
    }
    fn equal(left: Rational, right: Rational) bool {
        return left.n.eql(right.n) and left.d.eql(right.d);
    }
    fn output(self: Rational, a: c.Allocator) ![]const u8 {
        const n = try self.n.toString(a, 10, .lower);
        if (self.d.toConst().orderAgainstScalar(1) == .eq) return n;
        return std.fmt.allocPrint(a, "{s}/{s}", .{ n, try self.d.toString(a, 10, .lower) });
    }
};
const Node = struct { value: ?Rational = null, left: []const u8 = "", right: []const u8 = "", op: u8 = 0 };
const Evaluator = struct {
    a: c.Allocator,
    nodes: *std.StringHashMap(Node),
    unknown: bool,
    human: ?Rational = null,
    cache: std.StringHashMap(?Rational),
    active: std.StringHashMap(void),
    fn init(a: c.Allocator, nodes: *std.StringHashMap(Node), unknown: bool, human: ?Rational) Evaluator {
        return .{ .a = a, .nodes = nodes, .unknown = unknown, .human = human, .cache = std.StringHashMap(?Rational).init(a), .active = std.StringHashMap(void).init(a) };
    }
    fn evaluate(self: *Evaluator, name: []const u8) anyerror!?Rational {
        if (std.mem.eql(u8, name, "humn")) {
            if (self.unknown) return null;
            if (self.human) |value| return value;
        }
        if (self.cache.get(name)) |value| return value;
        if (self.active.contains(name)) return error.ExpressionCycle;
        const node = self.nodes.get(name) orelse return error.UnknownMonkey;
        try self.active.put(name, {});
        defer {
            _ = self.active.remove(name);
        }
        var value = node.value;
        if (value == null) {
            const left = try self.evaluate(node.left);
            const right = try self.evaluate(node.right);
            if (left != null and right != null) value = try Rational.apply(self.a, node.op, left.?, right.?);
        }
        try self.cache.put(name, value);
        return value;
    }
};
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var nodes = std.StringHashMap(Node).init(a);
    for (try c.lines(a, source)) |line| {
        const colon = std.mem.indexOf(u8, line, ": ") orelse return error.InvalidMonkey;
        const name = line[0..colon];
        if (name.len == 0 or nodes.contains(name)) return error.InvalidMonkey;
        const expr = line[colon + 2 ..];
        var tokens = std.mem.tokenizeScalar(u8, expr, ' ');
        const first = tokens.next() orelse return error.InvalidExpression;
        var node: Node = undefined;
        if (tokens.next()) |op| {
            const right = tokens.next() orelse return error.InvalidExpression;
            if (op.len != 1 or std.mem.indexOfScalar(u8, "+-*/", op[0]) == null or tokens.next() != null) return error.InvalidExpression;
            node = .{ .left = first, .right = right, .op = op[0] };
        } else node = .{ .value = try Rational.integer(a, first) };
        try nodes.put(name, node);
    }
    var eval = Evaluator.init(a, &nodes, part == 2, null);
    if (part == 1) return (try eval.evaluate("root")).?.output(a);
    const root = nodes.get("root") orelse return error.NoRoot;
    if (root.value != null or !nodes.contains("humn")) return error.InvalidRoot;
    const left = try eval.evaluate(root.left);
    const right = try eval.evaluate(root.right);
    if ((left == null) == (right == null)) return error.NonInvertibleEquation;
    var current = if (left == null) root.left else root.right;
    var goal = if (left) |value| value else right.?;
    while (!std.mem.eql(u8, current, "humn")) {
        const node = nodes.get(current) orelse return error.UnknownMonkey;
        if (node.value != null) return error.NonInvertibleEquation;
        const l = try eval.evaluate(node.left);
        const r = try eval.evaluate(node.right);
        if ((l == null) == (r == null)) return error.NonInvertibleEquation;
        if (l == null) {
            const known = r.?;
            if (node.op == '/' and known.n.eqlZero()) return error.DivisionByZero;
            goal = switch (node.op) {
                '+' => try Rational.apply(a, '-', goal, known),
                '-' => try Rational.apply(a, '+', goal, known),
                '*' => try Rational.apply(a, '/', goal, known),
                '/' => try Rational.apply(a, '*', goal, known),
                else => unreachable,
            };
            current = node.left;
        } else {
            const known = l.?;
            goal = switch (node.op) {
                '+' => try Rational.apply(a, '-', goal, known),
                '-' => try Rational.apply(a, '-', known, goal),
                '*' => try Rational.apply(a, '/', goal, known),
                '/' => try Rational.apply(a, '/', known, goal),
                else => unreachable,
            };
            current = node.right;
        }
    }
    if (goal.d.toConst().orderAgainstScalar(1) != .eq) return error.NonIntegerHuman;
    var check = Evaluator.init(a, &nodes, false, goal);
    if (!Rational.equal((try check.evaluate(root.left)).?, (try check.evaluate(root.right)).?)) return error.InvalidCandidate;
    return goal.output(a);
}
pub fn tests(a: c.Allocator) !void {
    const sample = "root: pppw + sjmn\ndbpl: 5\ncczh: sllz + lgvd\nzczc: 2\nptdq: humn - dvpt\ndvpt: 3\nlfqf: 4\nhumn: 5\nljgn: 2\nsjmn: drzm * dbpl\nsllz: 4\npppw: cczh / lfqf\nlgvd: ljgn * ptdq\ndrzm: hmdt - zczc\nhmdt: 32\n";
    try c.expect(a, @This(), sample, 1, "152");
    try c.expect(a, @This(), sample, 2, "301");
    try c.expect(a, @This(), "root: lhs + rhs\nlhs: ten / humn\nrhs: 2\nten: 10\nhumn: 1\n", 2, "5");
    try c.expect(a, @This(), "root: lhs + rhs\nlhs: one / two\nrhs: humn / six\none: 1\ntwo: 2\nsix: 6\nhumn: 0\n", 2, "3");
}
