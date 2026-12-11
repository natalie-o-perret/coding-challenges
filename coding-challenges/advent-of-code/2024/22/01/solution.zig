const std = @import("std");
fn step(n0: u64) u64 {
    var n = (n0 ^ (n0 << 6)) & 16777215;
    n = (n ^ (n >> 5)) & 16777215;
    return (n ^ (n << 11)) & 16777215;
}
fn solve(a: std.mem.Allocator, text: []const u8, part: u8) !u64 {
    const totals = try a.alloc(u64, 130321);
    defer a.free(totals);
    @memset(totals, 0);
    const seen = try a.alloc(bool, 130321);
    defer a.free(seen);
    var tokens = std.mem.tokenizeAny(u8, text, "\r\n \t");
    var sum: u64 = 0;
    while (tokens.next()) |token| {
        var n = try std.fmt.parseInt(u64, token, 10);
        var prev: i32 = @intCast(n % 10);
        var key: usize = 0;
        @memset(seen, false);
        for (0..2000) |i| {
            n = step(n);
            const price: i32 = @intCast(n % 10);
            key = (key % 6859) * 19 + @as(usize, @intCast(price - prev + 9));
            prev = price;
            if (i >= 3 and !seen[key]) {
                seen[key] = true;
                totals[key] += @intCast(price);
            }
        }
        sum += n;
    }
    return if (part == 1) sum else std.mem.max(u64, totals);
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(step(123) == 15887950);
    std.debug.assert(try solve(a, "1\n10\n100\n2024", 1) == 37327623);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(text);
    std.debug.print("Zig: {d}\n", .{try solve(a, text, 1)});
}
