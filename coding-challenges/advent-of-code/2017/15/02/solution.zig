const std = @import("std");

fn judge(first: u64, second: u64, pairs: usize, ma: u64, mb: u64) usize {
    var a = first;
    var b = second;
    var matches: usize = 0;
    for (0..pairs) |_| {
        while (true) {
            a = a * 16807 % 2147483647;
            if (a % ma == 0) break;
        }
        while (true) {
            b = b * 48271 % 2147483647;
            if (b % mb == 0) break;
        }
        if (a & 65535 == b & 65535) matches += 1;
    }
    return matches;
}
fn solve(source: []const u8, part: u8) !usize {
    var seeds: [2]u64 = undefined;
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    for (&seeds, 0..) |*seed, i| {
        const line = std.mem.trimEnd(u8, lines.next() orelse return error.InvalidSeeds, "\r");
        const prefix = if (i == 0) "Generator A starts with " else "Generator B starts with ";
        if (!std.mem.startsWith(u8, line, prefix)) return error.InvalidSeeds;
        seed.* = try std.fmt.parseInt(u64, line[prefix.len..], 10);
        if (seed.* == 0 or seed.* >= 2147483647) return error.InvalidSeeds;
    }
    if (lines.next() != null) return error.InvalidSeeds;
    return if (part == 1) judge(seeds[0], seeds[1], 40000000, 1, 1) else judge(seeds[0], seeds[1], 5000000, 4, 8);
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(judge(65, 8921, 5, 1, 1) == 1);
    std.debug.assert(judge(65, 8921, 1056, 4, 8) == 1);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solve(source, 2)});
}
