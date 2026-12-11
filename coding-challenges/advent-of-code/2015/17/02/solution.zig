const std = @import("std");
const Counts = struct { total: u64, minimum: u64 };

fn visit(capacities: []const usize, remaining: usize, used: usize, counts: []u64) void {
    if (capacities.len == 0) {
        if (remaining == 0) counts[used] += 1;
        return;
    }
    visit(capacities[1..], remaining, used, counts);
    if (capacities[0] <= remaining) visit(capacities[1..], remaining - capacities[0], used + 1, counts);
}

fn solve(allocator: std.mem.Allocator, source: []const u8, target: usize) !Counts {
    var capacities: std.ArrayList(usize) = .empty;
    defer capacities.deinit(allocator);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len == 0) continue;
        try capacities.append(allocator, try std.fmt.parseInt(usize, line, 10));
    }
    const counts = try allocator.alloc(u64, capacities.items.len + 1);
    defer allocator.free(counts);
    @memset(counts, 0);
    visit(capacities.items, target, 0, counts);
    var result: Counts = .{ .total = 0, .minimum = 0 };
    for (counts) |count| {
        result.total += count;
        if (result.minimum == 0 and count > 0) result.minimum = count;
    }
    return result;
}

pub fn main(init: std.process.Init) !void {
    const Test = struct { source: []const u8, target: usize, total: u64, minimum: u64 };
    for ([_]Test{
        .{ .source = "20\n15\n10\n5\n5", .target = 25, .total = 4, .minimum = 3 },
        .{ .source = "100\n50\n50\n75\n75\n150", .target = 150, .total = 4, .minimum = 1 },
        .{ .source = "5\n5", .target = 5, .total = 2, .minimum = 2 },
        .{ .source = "5", .target = 6, .total = 0, .minimum = 0 },
        .{ .source = "", .target = 0, .total = 1, .minimum = 1 },
        .{ .source = "0", .target = 0, .total = 2, .minimum = 1 },
    }) |test_case| {
        const got = try solve(init.gpa, test_case.source, test_case.target);
        std.debug.assert(got.total == test_case.total and got.minimum == test_case.minimum);
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{(try solve(init.gpa, input, 150)).minimum});
}
