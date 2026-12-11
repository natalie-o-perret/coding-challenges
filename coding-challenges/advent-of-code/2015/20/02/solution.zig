const std = @import("std");

fn parse(input: []const u8) !u64 {
    const text = std.mem.trim(u8, input, &std.ascii.whitespace);
    if (text.len == 0) return error.InvalidTarget;
    for (text) |c| if (!std.ascii.isDigit(c)) return error.InvalidTarget;
    const value = try std.fmt.parseInt(u64, text, 10);
    if (value == 0) return error.InvalidTarget;
    return value;
}

fn sieve(allocator: std.mem.Allocator, limit: usize, factor: u64, cap: usize) ![]u64 {
    const houses = try allocator.alloc(u64, try std.math.add(usize, limit, 1));
    @memset(houses, 0);
    for (1..limit + 1) |elf| {
        const last = if (cap == 0) limit else @min(limit, elf *| cap);
        const gift = factor *| @as(u64, @intCast(elf));
        var house = elf;
        while (house <= last) : (house += elf) houses[house] +|= gift;
    }
    return houses;
}

fn solve(allocator: std.mem.Allocator, target: u64, factor: u64, cap: usize) !usize {
    if (target == 0) return error.InvalidTarget;
    // The house's own elf guarantees a result within this bound.
    const bound = std.math.cast(usize, (target - 1) / factor + 1) orelse return error.TargetTooLarge;
    const houses = try sieve(allocator, bound, factor, cap);
    defer allocator.free(houses);
    for (houses[1..], 1..) |presents, house| if (presents >= target) return house;
    return error.UnreachableSieveBound;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, 150, 10, 0) == 8);
    std.debug.assert(try solve(a, 150, 11, 50) == 8);
    for ([_][2]usize{ .{ 10, 0 }, .{ 11, 50 } }) |config| {
        const factor: u64 = config[0];
        const cap = config[1];
        const houses = try sieve(a, 100, factor, cap);
        defer a.free(houses);
        for (1..101) |house| {
            var expected: u64 = 0;
            for (1..house + 1) |elf| {
                if (house % elf == 0 and (cap == 0 or house / elf <= cap)) expected += factor * elf;
            }
            std.debug.assert(houses[house] == expected);
        }
        for ([_]u64{ 1, factor, factor + 1, 149, 150, 151, 910, 1001 }) |target| {
            var expected: usize = 1;
            while (houses[expected] < target) : (expected += 1) {}
            std.debug.assert(try solve(a, target, factor, cap) == expected);
        }
        if (cap == 50) std.debug.assert(houses[50] == 1023 and houses[51] == 781);
        if (cap == 0) std.debug.assert(houses[36] == 910);
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, try parse(input), 11, 50)});
}
