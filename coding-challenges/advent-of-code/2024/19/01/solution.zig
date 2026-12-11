const std = @import("std");
fn solve(a: std.mem.Allocator, text: []const u8, part: u8) !u64 {
    var blocks = std.mem.splitSequence(u8, std.mem.trim(u8, text, "\r\n "), "\n\n");
    const head = blocks.next() orelse return error.InvalidInput;
    var lines = std.mem.tokenizeAny(u8, blocks.next() orelse return error.InvalidInput, "\r\n");
    var total: u64 = 0;
    while (lines.next()) |d| {
        const dp = try a.alloc(u64, d.len + 1);
        defer a.free(dp);
        @memset(dp, 0);
        dp[0] = 1;
        for (1..dp.len) |i| {
            var towels = std.mem.splitSequence(u8, head, ", ");
            while (towels.next()) |t| {
                if (t.len == 0) return error.InvalidInput;
                if (i >= t.len and std.mem.eql(u8, d[i - t.len .. i], t)) dp[i] += dp[i - t.len];
            }
        }
        total += if (part == 1) @intFromBool(dp[d.len] > 0) else dp[d.len];
    }
    return total;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "a, aa\n\naaa\nb", 1) == 1);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(text);
    std.debug.print("Zig: {d}\n", .{try solve(a, text, 1)});
}
