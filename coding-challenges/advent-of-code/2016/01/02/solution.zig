const std = @import("std");
fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}

fn solve(a: std.mem.Allocator, s: []const u8, part: u8) ![]const u8 {
    var x: i64 = 0;
    var y: i64 = 0;
    var direction: usize = 0;
    var first: ?u64 = null;
    var seen = std.AutoHashMap([2]i64, void).init(a);
    defer seen.deinit();
    try seen.put(.{ 0, 0 }, {});
    var tokens = std.mem.splitScalar(u8, trim(s), ',');
    while (tokens.next()) |raw| {
        const t = trim(raw);
        if (t.len < 2) return error.InvalidTurn;
        direction = switch (t[0]) {
            'R' => (direction + 1) % 4,
            'L' => (direction + 3) % 4,
            else => return error.InvalidTurn,
        };
        const n = try number(t[1..]);
        const dx = [4]i64{ 0, 1, 0, -1 };
        const dy = [4]i64{ 1, 0, -1, 0 };
        for (0..n) |_| {
            x += dx[direction];
            y += dy[direction];
            const p = [2]i64{ x, y };
            if (seen.contains(p) and first == null) first = @abs(x) + @abs(y);
            try seen.put(p, {});
        }
    }
    return std.fmt.allocPrint(a, "{d}", .{if (part == 1) @abs(x) + @abs(y) else first orelse return error.NoRepeat});
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "R8, R4, R4, R8", 2);
    defer a.free(sample);
    const expected = [_][]const u8{ "8", "4" };
    std.debug.assert(std.mem.eql(u8, sample, expected[2 - 1]));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input, 2);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
