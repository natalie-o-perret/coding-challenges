const std = @import("std");

fn highScore(allocator: std.mem.Allocator, players: usize, last: usize) !u64 {
    if (players == 0) return error.InvalidGame;
    const before = try allocator.alloc(usize, last + 1);
    defer allocator.free(before);
    const after = try allocator.alloc(usize, last + 1);
    defer allocator.free(after);
    const scores = try allocator.alloc(u64, players);
    defer allocator.free(scores);
    @memset(before, 0);
    @memset(after, 0);
    @memset(scores, 0);
    var current: usize = 0;
    for (1..last + 1) |marble| {
        if (marble % 23 != 0) {
            const left = after[current];
            const right = after[left];
            before[marble] = left;
            after[marble] = right;
            after[left] = marble;
            before[right] = marble;
            current = marble;
        } else {
            for (0..7) |_| current = before[current];
            scores[(marble - 1) % players] += marble + current;
            after[before[current]] = after[current];
            before[after[current]] = before[current];
            current = after[current];
        }
    }
    var best: u64 = 0;
    for (scores) |score| best = @max(best, score);
    return best;
}
fn solve(allocator: std.mem.Allocator, source: []const u8) !u64 {
    var words = std.mem.tokenizeAny(u8, source, " \t\r\n");
    const players = try std.fmt.parseInt(usize, words.next() orelse return error.InvalidGame, 10);
    for ([_][]const u8{ "players;", "last", "marble", "is", "worth" }) |word| {
        if (!std.mem.eql(u8, words.next() orelse return error.InvalidGame, word)) return error.InvalidGame;
    }
    const last = try std.fmt.parseInt(usize, words.next() orelse return error.InvalidGame, 10);
    if (!std.mem.eql(u8, words.next() orelse return error.InvalidGame, "points") or words.next() != null) return error.InvalidGame;
    return highScore(allocator, players, last * 100);
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try highScore(a, 9, 25) == 32);
    std.debug.assert(try highScore(a, 10, 1618) == 8317);
    std.debug.assert(try highScore(a, 13, 7999) == 146373);
    std.debug.assert(try solve(a, "9 players; last marble is worth 25 points") == 22563);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .limited(1024));
    defer a.free(input);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try solve(a, input)});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
