const std = @import("std");
const Key = struct { value: u128, steps: u32 };
fn stones(a: std.mem.Allocator, memo: *std.AutoHashMap(Key, u128), v: u128, n: u32) anyerror!u128 {
    if (n == 0) return 1;
    const key = Key{ .value = v, .steps = n };
    if (memo.get(key)) |answer| return answer;
    var buffer: [40]u8 = undefined;
    const text = try std.fmt.bufPrint(&buffer, "{d}", .{v});
    const answer = if (v == 0) try stones(a, memo, 1, n - 1) else if (text.len % 2 == 0)
        try stones(a, memo, try std.fmt.parseInt(u128, text[0 .. text.len / 2], 10), n - 1) + try stones(a, memo, try std.fmt.parseInt(u128, text[text.len / 2 ..], 10), n - 1)
    else
        try stones(a, memo, try std.math.mul(u128, v, 2024), n - 1);
    try memo.put(key, answer);
    return answer;
}
pub fn solve(a: std.mem.Allocator, source: []const u8, n: u32) !u128 {
    var memo = std.AutoHashMap(Key, u128).init(a);
    defer memo.deinit();
    var words = std.mem.tokenizeAny(u8, source, " \r\n\t");
    var total: u128 = 0;
    var count: usize = 0;
    while (words.next()) |text| {
        for (text) |c| {
            if (c < '0' or c > '9') return error.InvalidStone;
        }
        total = try std.math.add(u128, total, try stones(a, &memo, try std.fmt.parseInt(u128, text, 10), n));
        count += 1;
    }
    if (count == 0) return error.InvalidStone;
    return total;
}
pub fn run(init: std.process.Init, steps: u32) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "125 17", 25) == 55312);
    std.debug.assert(try solve(a, "125 17", 75) == 65601038650482);
    std.debug.assert(try solve(a, "1000", 1) == 2);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, steps)});
}
