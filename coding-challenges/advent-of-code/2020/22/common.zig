const std = @import("std");
const Game = struct { winner: u8, deck: []const u32 };
fn game(outer: std.mem.Allocator, first: []const u32, second: []const u32, recursive: bool) anyerror!Game {
    var arena = std.heap.ArenaAllocator.init(outer);
    defer arena.deinit();
    const a = arena.allocator();
    var left: std.ArrayList(u32) = .empty;
    var right: std.ArrayList(u32) = .empty;
    try left.appendSlice(a, first);
    try right.appendSlice(a, second);
    var seen = std.StringHashMap(void).init(a);
    while (left.items.len != 0 and right.items.len != 0) {
        const state = try std.fmt.allocPrint(a, "{any}/{any}", .{ left.items, right.items });
        if (seen.contains(state)) {
            if (!recursive) return error.NonterminatingCombat;
            return .{ .winner = 1, .deck = try outer.dupe(u32, left.items) };
        }
        try seen.put(state, {});
        const x = left.orderedRemove(0);
        const y = right.orderedRemove(0);
        const winner = if (recursive and x <= left.items.len and y <= right.items.len) blk: {
            const sub = try game(a, left.items[0..x], right.items[0..y], true);
            break :blk sub.winner;
        } else if (x > y) @as(u8, 1) else @as(u8, 2);
        if (winner == 1) try left.appendSlice(a, &.{ x, y }) else try right.appendSlice(a, &.{ y, x });
    }
    return if (right.items.len == 0) .{ .winner = 1, .deck = try outer.dupe(u32, left.items) } else .{ .winner = 2, .deck = try outer.dupe(u32, right.items) };
}
pub fn solve(outer: std.mem.Allocator, source: []const u8, part: u8) ![]const u8 {
    var arena = std.heap.ArenaAllocator.init(outer);
    defer arena.deinit();
    const a = arena.allocator();
    const normalized = try std.mem.replaceOwned(u8, a, source, "\r\n", "\n");
    var blocks = std.mem.splitSequence(u8, std.mem.trim(u8, normalized, "\r\n "), "\n\n");
    var decks: [2][]const u32 = undefined;
    var seen = std.AutoHashMap(u32, void).init(a);
    for (0..2) |player| {
        const block = blocks.next() orelse return error.MissingPlayer;
        var lines = std.mem.splitScalar(u8, block, '\n');
        const expected = if (player == 0) "Player 1:" else "Player 2:";
        if (!std.mem.eql(u8, lines.next().?, expected)) return error.InvalidPlayer;
        var deck: std.ArrayList(u32) = .empty;
        while (lines.next()) |s| {
            if (s.len == 0) return error.EmptyCard;
            for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidCard;
            const n = try std.fmt.parseInt(u32, s, 10);
            if (n == 0 or seen.contains(n)) return error.InvalidCard;
            try seen.put(n, {});
            try deck.append(a, n);
        }
        if (deck.items.len == 0) return error.EmptyDeck;
        decks[player] = try deck.toOwnedSlice(a);
    }
    if (blocks.next() != null) return error.ExtraPlayer;
    const result = try game(a, decks[0], decks[1], part == 2);
    var score: u128 = 0;
    for (result.deck, 0..) |card, i| score = try std.math.add(u128, score, try std.math.mul(u128, card, result.deck.len - i));
    return std.fmt.allocPrint(outer, "{d}", .{score});
}
pub fn check(a: std.mem.Allocator) !void {
    const text = "Player 1:\n9\n2\n6\n3\n1\n\nPlayer 2:\n5\n8\n4\n7\n10";
    std.debug.assert(std.mem.eql(u8, try solve(a, text, 1), "306"));
    std.debug.assert(std.mem.eql(u8, try solve(a, text, 2), "291"));
    std.debug.assert((try game(a, &.{ 43, 19 }, &.{ 2, 29, 14 }, true)).winner == 1);
}
