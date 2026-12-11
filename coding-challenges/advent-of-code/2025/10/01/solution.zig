const std = @import("std");
const Machine = struct { lights: u64, buttons: []u64 };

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
    const n = diagram.len - 2;
    var lights: u64 = 0;
    for (diagram[1 .. diagram.len - 1], 0..) |c, i| {
        if (c == '#') lights |= @as(u64, 1) << @intCast(i) else if (c != '.') return error.InvalidLight;
    }
    var buttons: std.ArrayList(u64) = .empty;
    var has_target = false;
    while (tokens.next()) |token| {
        if (token[0] == '{') {
            const target = try numbers(a, token, '{', '}');
            if (target.len != n or tokens.next() != null) return error.InvalidTarget;
            for (target) |v| if (v > 1_000_000_000) return error.TargetBound;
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
    return .{ .lights = lights, .buttons = buttons.items };
}

fn subsets(buttons: []const u64, goal: u64, state: u64, cost: i64, best: *i64) void {
    if (best.* >= 0 and cost >= best.*) return;
    if (buttons.len == 0) {
        if (state == goal) best.* = cost;
        return;
    }
    subsets(buttons[1..], goal, state, cost, best);
    subsets(buttons[1..], goal, state ^ buttons[0], cost + 1, best);
}

fn solve(backing: std.mem.Allocator, source: []const u8) !i64 {
    var arena = std.heap.ArenaAllocator.init(backing);
    defer arena.deinit();
    const a = arena.allocator();
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, " \t\r\n"), '\n');
    var total: i64 = 0;
    var count: usize = 0;
    while (lines.next()) |line| {
        const m = try parse(a, line);
        var best: i64 = -1;
        // shortcut: exact subset enumeration is exponential, switch searches above 20 buttons.
        subsets(m.buttons, m.lights, 0, 0, &best);
        if (best < 0) return error.InfeasibleMachine;
        total += best;
        count += 1;
        if (count > 10000) return error.MachineCountBound;
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}") == 7);
    std.debug.assert(try solve(a, "[#] (0) (0) (0) {7}") == 1);
    std.debug.assert(try solve(a, "[.] (0) {0}") == 0);
    if (solve(a, "[.#] (0) {0,0}")) |_| return error.AssertionFailed else |err| std.debug.assert(err == error.InfeasibleMachine);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .limited(16 * 1024 * 1024));
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
