const std = @import("std");
const State = std.AutoHashMap(i128, void);
const Rules = [32]bool;
const Parsed = struct { state: State, rules: Rules };
fn mask(text: []const u8) !usize {
    var n: usize = 0;
    for (text) |c| {
        if (c != '.' and c != '#') return error.InvalidPlant;
        n = n * 2 + @intFromBool(c == '#');
    }
    return n;
}
fn parse(alloc: std.mem.Allocator, text: []const u8) !Parsed {
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    const first = lines.next() orelse return error.MissingInitial;
    if (!std.mem.startsWith(u8, first, "initial state: ") or first.len <= 15) return error.InvalidInitial;
    var state = State.init(alloc);
    errdefer state.deinit();
    for (first[15..], 0..) |c, i| {
        if (c != '.' and c != '#') return error.InvalidPlant;
        if (c == '#') try state.put(@intCast(i), {});
    }
    var rules: Rules = @splat(false);
    var seen: Rules = @splat(false);
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t");
        if (line.len == 0) continue;
        if (line.len != 10 or !std.mem.eql(u8, line[5..9], " => ")) return error.InvalidRule;
        const key = try mask(line[0..5]);
        if (seen[key]) return error.DuplicateRule;
        seen[key] = true;
        if (line[9] != '.' and line[9] != '#') return error.InvalidPlant;
        rules[key] = line[9] == '#';
    }
    if (rules[0]) return error.InfiniteBackground;
    return .{ .state = state, .rules = rules };
}
const Seen = struct { generation: i128, origin: i128 };
fn less(_: void, a: i128, b: i128) bool {
    return a < b;
}
fn grow(alloc: std.mem.Allocator, initial: State, rules: Rules, target: i128) !i128 {
    var state = try initial.clone();
    defer state.deinit();
    var arena = std.heap.ArenaAllocator.init(alloc);
    defer arena.deinit();
    var seen = std.StringHashMap(Seen).init(arena.allocator());
    var generation: i128 = 0;
    while (generation < target and state.count() > 0) {
        var xs: std.ArrayList(i128) = .empty;
        defer xs.deinit(alloc);
        var it = state.keyIterator();
        while (it.next()) |x| try xs.append(alloc, x.*);
        std.mem.sort(i128, xs.items, {}, less);
        const origin = xs.items[0];
        var key: std.ArrayList(u8) = .empty;
        defer key.deinit(alloc);
        for (xs.items) |x| try key.print(alloc, "{d},", .{x - origin});
        if (seen.get(key.items)) |old| {
            const count = @divTrunc(target - generation, generation - old.generation);
            if (count > 0) {
                var moved = State.init(alloc);
                for (xs.items) |x| try moved.put(x + count * (origin - old.origin), {});
                state.deinit();
                state = moved;
                generation += count * (generation - old.generation);
                seen.clearRetainingCapacity();
                continue;
            }
        }
        try seen.put(try arena.allocator().dupe(u8, key.items), .{ .generation = generation, .origin = origin });
        var next = State.init(alloc);
        var i = origin - 2;
        while (i <= xs.items[xs.items.len - 1] + 2) : (i += 1) {
            var n: usize = 0;
            var d: i128 = -2;
            while (d <= 2) : (d += 1) n = n * 2 + @intFromBool(state.contains(i + d));
            if (rules[n]) try next.put(i, {});
        }
        state.deinit();
        state = next;
        generation += 1;
    }
    var sum: i128 = 0;
    var it = state.keyIterator();
    while (it.next()) |x| sum += x.*;
    return sum;
}
pub fn main(init: std.process.Init) !void {
    const alloc = init.gpa;
    var seed = State.init(alloc);
    defer seed.deinit();
    try seed.put(0, {});
    var rules: Rules = @splat(false);
    rules[8] = true;
    std.debug.assert(try grow(alloc, seed, rules, 50_000_000_000) == 50_000_000_000);
    rules = @splat(false);
    rules[4] = true;
    rules[2] = true;
    rules[6] = true;
    std.debug.assert(try grow(alloc, seed, rules, 20) == -10);
    std.debug.assert(try grow(alloc, seed, rules, 50_000_000_000) == -25_000_000_000);
    rules = @splat(false);
    std.debug.assert(try grow(alloc, seed, rules, 20) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", alloc, .unlimited);
    defer alloc.free(input);
    var parsed = try parse(alloc, input);
    defer parsed.state.deinit();
    const answer = try grow(alloc, parsed.state, parsed.rules, 50_000_000_000);
    var buffer: [128]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    try stdout.interface.print("Zig: {d}\n", .{answer});
    try stdout.interface.flush();
}
