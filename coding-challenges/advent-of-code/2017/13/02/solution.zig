const std = @import("std");
const Layer = struct { depth: u64, period: u64, size: u64 };

fn gcd(a: u128, b: u128) u128 {
    return if (b == 0) a else gcd(b, a % b);
}

fn solve(allocator: std.mem.Allocator, source: []const u8, part: u8) !i64 {
    var layers: std.ArrayList(Layer) = .empty;
    defer layers.deinit(allocator);
    var lines = std.mem.tokenizeScalar(u8, source, '\n');
    while (lines.next()) |line| {
        var fields = std.mem.splitSequence(u8, std.mem.trim(u8, line, "\r "), ": ");
        const d = try std.fmt.parseInt(u64, fields.next().?, 10);
        const r = try std.fmt.parseInt(u64, fields.next() orelse return error.InvalidLayer, 10);
        if (r == 0 or r > (1 << 62) or fields.next() != null) return error.InvalidLayer;
        try layers.append(allocator, .{ .depth = d, .period = 2 * (r - 1), .size = r });
    }
    if (part == 1) {
        var sum: u64 = 0;
        for (layers.items) |l| {
            if (l.period == 0 or l.depth % l.period == 0) sum += l.depth * l.size;
        }
        return std.math.cast(i64, sum) orelse error.AnswerOverflow;
    }
    var period: ?u128 = 1;
    for (layers.items) |l| {
        if (l.period == 0) return -1;
        if (period) |p| {
            const product = @mulWithOverflow(p / gcd(p, l.period), @as(u128, l.period));
            period = if (product[1] == 0) product[0] else null;
        }
    }
    var delay: u64 = 0;
    search: while (delay <= std.math.maxInt(i64)) : (delay += 1) {
        if (period != null and delay == period.?) return -1;
        for (layers.items) |l| {
            if ((@as(u128, delay) + l.depth) % l.period == 0) continue :search;
        }
        return @intCast(delay);
    }
    return error.AnswerOverflow;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, "0: 3\n1: 2\n4: 4\n6: 4", 2) == 10);
    std.debug.assert(try solve(init.gpa, "0: 2\n1: 2", 2) == -1);
    std.debug.assert(try solve(init.gpa, "1: 1", 2) == -1);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, source, 2)});
}
