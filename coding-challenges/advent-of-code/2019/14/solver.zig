const std = @import("std");
const Ingredient = struct { name: []const u8, count: u128 };
const Reaction = struct { amount: u128, inputs: []Ingredient };
const Reactions = std.StringHashMap(Reaction);
fn chemical(term: []const u8) !Ingredient {
    var words = std.mem.tokenizeAny(u8, term, " \t\r");
    const n = try std.fmt.parseInt(u128, words.next() orelse return error.InvalidChemical, 10);
    const name = words.next() orelse return error.InvalidChemical;
    if (n == 0 or words.next() != null) return error.InvalidChemical;
    for (name) |c| if (c < 'A' or c > 'Z') return error.InvalidChemical;
    return .{ .name = name, .count = n };
}
fn visit(r: Reactions, name: []const u8, active: *std.StringHashMap(void), done: *std.StringHashMap(void)) anyerror!void {
    if (std.mem.eql(u8, name, "ORE") or done.contains(name)) return;
    if (active.contains(name)) return error.CyclicReaction;
    const rx = r.get(name) orelse return error.MissingReaction;
    try active.put(name, {});
    for (rx.inputs) |i| try visit(r, i.name, active, done);
    _ = active.remove(name);
    try done.put(name, {});
}
fn parse(a: std.mem.Allocator, text: []const u8) !Reactions {
    var r = Reactions.init(a);
    var lines = std.mem.tokenizeAny(u8, text, "\n\r");
    while (lines.next()) |line| {
        var sides = std.mem.splitSequence(u8, line, " => ");
        const left = sides.next() orelse return error.InvalidReaction;
        const out = try chemical(sides.next() orelse return error.InvalidReaction);
        if (sides.next() != null or r.contains(out.name) or std.mem.eql(u8, out.name, "ORE")) return error.InvalidReaction;
        var inputs: std.ArrayList(Ingredient) = .empty;
        var terms = std.mem.splitSequence(u8, left, ", ");
        while (terms.next()) |term| try inputs.append(a, try chemical(term));
        try r.put(out.name, .{ .amount = out.count, .inputs = try inputs.toOwnedSlice(a) });
    }
    var active = std.StringHashMap(void).init(a);
    defer active.deinit();
    var done = std.StringHashMap(void).init(a);
    defer done.deinit();
    try visit(r, "FUEL", &active, &done);
    return r;
}
fn deinit(a: std.mem.Allocator, r: *Reactions) void {
    var it = r.valueIterator();
    while (it.next()) |rx| a.free(rx.inputs);
    r.deinit();
}
fn need(r: Reactions, surplus: *std.StringHashMap(u128), name: []const u8, quantity: u128) anyerror!u128 {
    if (std.mem.eql(u8, name, "ORE")) return quantity;
    const available = surplus.get(name) orelse 0;
    const used = @min(available, quantity);
    const amount = quantity - used;
    const rx = r.get(name).?;
    const batches = amount / rx.amount + @intFromBool(amount % rx.amount != 0);
    try surplus.put(name, available - used + batches * rx.amount - amount);
    var total: u128 = 0;
    for (rx.inputs) |i| total += try need(r, surplus, i.name, i.count * batches);
    return total;
}
fn ore(a: std.mem.Allocator, r: Reactions, fuel: u128) !u128 {
    var surplus = std.StringHashMap(u128).init(a);
    defer surplus.deinit();
    return need(r, &surplus, "FUEL", fuel);
}
fn maximumFuel(a: std.mem.Allocator, r: Reactions, budget: u128) !u128 {
    var low: u128 = 0;
    var high: u128 = 1;
    while (try ore(a, r, high) <= budget) high *= 2;
    while (low + 1 < high) {
        const mid = low + (high - low) / 2;
        if (try ore(a, r, mid) <= budget) low = mid else high = mid;
    }
    return low;
}
pub fn solve(a: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    var r = try parse(a, text);
    defer deinit(a, &r);
    return std.fmt.allocPrint(a, "{d}", .{if (part == 1) try ore(a, r, 1) else try maximumFuel(a, r, 1000000000000)});
}
pub fn selfTest(a: std.mem.Allocator) !void {
    var r = try parse(a, "10 ORE => 10 A\n1 ORE => 1 B\n7 A, 1 B => 1 C\n7 A, 1 C => 1 D\n7 A, 1 D => 1 E\n7 A, 1 E => 1 FUEL");
    defer deinit(a, &r);
    var s = try parse(a, "3 ORE => 2 A\n3 A => 1 FUEL");
    defer deinit(a, &s);
    std.debug.assert(try ore(a, r, 1) == 31 and try ore(a, r, 2) == 62);
    std.debug.assert(try ore(a, s, 2) == 9 and try maximumFuel(a, s, 9) == 2 and try maximumFuel(a, s, 0) == 0);
}
