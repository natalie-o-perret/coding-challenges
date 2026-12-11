const std = @import("std");
fn parity(seed: []const u8, lengths: []const usize, level: usize, count: usize) u8 {
    if (level == 0) {
        var p: u8 = 0;
        for (seed[0..count]) |b| {
            p ^= b - '0';
        }
        return p;
    }
    const n = lengths[level - 1];
    if (count <= n) return parity(seed, lengths, level - 1, count);
    const rest = count - n - 1;
    return parity(seed, lengths, level - 1, n - rest) ^ @as(u8, @intCast(rest % 2));
}
fn solve(allocator: std.mem.Allocator, text: []const u8, size: usize) ![]u8 {
    const seed = std.mem.trim(u8, text, " \r\n\t");
    if (seed.len == 0 or size == 0) return error.InvalidSeed;
    for (seed) |b| {
        if (b != '0' and b != '1') return error.InvalidSeed;
    }
    var lengths: std.ArrayList(usize) = .empty;
    defer lengths.deinit(allocator);
    try lengths.append(allocator, seed.len);
    while (lengths.items[lengths.items.len - 1] < size) try lengths.append(allocator, 2 * lengths.items[lengths.items.len - 1] + 1);
    const block = @as(usize, 1) << @intCast(@ctz(size));
    const answer = try allocator.alloc(u8, size / block);
    for (answer, 0..) |*b, i| {
        b.* = '0' + (parity(seed, lengths.items, lengths.items.len - 1, i * block) ^ parity(seed, lengths.items, lengths.items.len - 1, (i + 1) * block) ^ @as(u8, if (block > 1) 1 else 0));
    }
    return answer;
}
pub fn main(init: std.process.Init) !void {
    const example = try solve(init.gpa, "10000", 20);
    defer init.gpa.free(example);
    std.debug.assert(std.mem.eql(u8, example, "01100"));
    const odd = try solve(init.gpa, "1", 3);
    defer init.gpa.free(odd);
    std.debug.assert(std.mem.eql(u8, odd, "100"));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const cwd = try std.Io.Dir.cwd().realPathFileAlloc(init.io, ".", init.gpa);
    defer init.gpa.free(cwd);
    const answer = try solve(init.gpa, input, if (std.mem.eql(u8, std.fs.path.basename(cwd), "02")) 35651584 else 272);
    defer init.gpa.free(answer);
    const output = try std.fmt.allocPrint(init.gpa, "Zig: {s}\n", .{answer});
    defer init.gpa.free(output);
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
