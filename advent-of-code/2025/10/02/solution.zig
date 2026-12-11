const std = @import("std");
const Vector = [60]i64;
const Machine = struct { n: usize, buttons: []u64, target: Vector };
const Subset = struct { state: Vector, cost: i64 };
const Groups = std.AutoHashMap(u64, std.ArrayList(Subset));
const Memo = std.AutoHashMap(Vector, i64);

fn numbers(a: std.mem.Allocator, token: []const u8, left: u8, right: u8) ![]i64 {
    if (token.len < 3 or token[0] != left or token[token.len - 1] != right) return error.InvalidBrackets;
    var values: std.ArrayList(i64) = .empty;
    var items = std.mem.splitScalar(u8, token[1 .. token.len - 1], ',');
    while (items.next()) |item| {
        if (item.len == 0) return error.InvalidNumber;
        for (item) |c| if (!std.ascii.isDigit(c)) return error.InvalidNumber;
        try values.append(a, try std.fmt.parseInt(i64, item, 10));
    }
    return values.items;
}
fn parse(a: std.mem.Allocator, line: []const u8) !Machine {
    var tokens = std.mem.tokenizeAny(u8, line, " \t\r");
    const diagram = tokens.next() orelse return error.InvalidDiagram;
    if (diagram.len < 3 or diagram.len > 62 or diagram[0] != '[' or diagram[diagram.len - 1] != ']') return error.InvalidDiagram;
    for (diagram[1 .. diagram.len - 1]) |c| if (c != '.' and c != '#') return error.InvalidLight;
    const n = diagram.len - 2;
    var buttons: std.ArrayList(u64) = .empty;
    var target: Vector = @splat(0);
    var has_target = false;
    while (tokens.next()) |token| {
        if (token[0] == '{') {
            const values = try numbers(a, token, '{', '}');
            if (values.len != n or tokens.next() != null) return error.InvalidTarget;
            for (values, 0..) |v, i| {
                if (v > 1_000_000_000) return error.TargetBound;
                target[i] = v;
            }
            has_target = true;
            break;
        }
        var button: u64 = 0;
        for (try numbers(a, token, '(', ')')) |i| {
            if (i >= n) return error.InvalidIndex;
            const bit = @as(u64, 1) << @as(u6, @intCast(i));
            if (button & bit != 0) return error.DuplicateIndex;
            button |= bit;
        }
        try buttons.append(a, button);
        if (buttons.items.len > 20) return error.ButtonBound;
    }
    if (!has_target or buttons.items.len == 0) return error.InvalidMachine;
    return .{ .n = n, .buttons = buttons.items, .target = target };
}
fn parity(state: Vector, n: usize) u64 {
    var mask: u64 = 0;
    for (state[0..n], 0..) |v, i| if (@mod(v, 2) == 1) {
        mask |= @as(u64, 1) << @intCast(i);
    };
    return mask;
}
fn search(target: Vector, n: usize, groups: *const Groups, memo: *Memo) anyerror!i64 {
    var zero = true;
    for (target[0..n]) |v| if (v != 0) {
        zero = false;
        break;
    };
    if (zero) return 0;
    if (memo.get(target)) |cached| return cached;
    var best: i64 = -1;
    if (groups.get(parity(target, n))) |options| {
        for (options.items) |s| {
            var next: Vector = @splat(0);
            var feasible = true;
            for (target[0..n], 0..) |t, i| {
                if (s.state[i] > t) {
                    feasible = false;
                    break;
                }
                next[i] = @divTrunc(t - s.state[i], 2);
            }
            if (!feasible) continue;
            const rest = try search(next, n, groups, memo);
            if (rest < 0) continue;
            const candidate = s.cost + 2 * rest;
            if (best < 0 or candidate < best) best = candidate;
        }
    }
    try memo.put(target, best);
    return best;
}
fn minimum(a: std.mem.Allocator, m: Machine) !i64 {
    // shortcut: subsets are exponential in buttons, use another exact search above 20.
    var states = Memo.init(a);
    try states.put(@splat(0), 0);
    for (m.buttons) |button| {
        var old: std.ArrayList(Subset) = .empty;
        var iterator = states.iterator();
        while (iterator.next()) |entry| try old.append(a, .{ .state = entry.key_ptr.*, .cost = entry.value_ptr.* });
        for (old.items) |s| {
            var next = s.state;
            for (0..m.n) |i| if (button & (@as(u64, 1) << @intCast(i)) != 0) {
                next[i] += 1;
            };
            const entry = try states.getOrPut(next);
            if (!entry.found_existing) entry.value_ptr.* = s.cost + 1 else entry.value_ptr.* = @min(entry.value_ptr.*, s.cost + 1);
        }
    }
    var groups = Groups.init(a);
    var iterator = states.iterator();
    while (iterator.next()) |entry| {
        const bucket = try groups.getOrPut(parity(entry.key_ptr.*, m.n));
        if (!bucket.found_existing) bucket.value_ptr.* = .empty;
        try bucket.value_ptr.append(a, .{ .state = entry.key_ptr.*, .cost = entry.value_ptr.* });
    }
    var memo = Memo.init(a);
    return search(m.target, m.n, &groups, &memo);
}
fn solve(backing: std.mem.Allocator, source: []const u8) !i64 {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, " \t\r\n"), '\n');
    var total: i64 = 0;
    var count: usize = 0;
    while (lines.next()) |line| {
        var arena = std.heap.ArenaAllocator.init(backing);
        defer arena.deinit();
        const a = arena.allocator();
        const result = try minimum(a, try parse(a, line));
        if (result < 0) return error.InfeasibleMachine;
        total += result;
        count += 1;
        if (count > 10000) return error.MachineCountBound;
    }
    return total;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}") == 33);
    std.debug.assert(try solve(a, "[##] (0) (1) (0,1) {1000000000,1000000000}") == 1000000000);
    std.debug.assert(try solve(a, "[.] (0) (0) {0}") == 0);
    std.debug.assert(try solve(a, "[#] (0) (0) (0) {7}") == 7);
    if (solve(a, "[##] (0,1) {1,2}")) |_| return error.AssertionFailed else |err| std.debug.assert(err == error.InfeasibleMachine);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .limited(16 * 1024 * 1024));
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
