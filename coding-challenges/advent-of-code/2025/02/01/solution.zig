const std = @import("std");

const Interval = struct { low: i128, high: i128 };

fn lessThan(_: void, a: Interval, b: Interval) bool {
    return if (a.low == b.low) a.high < b.high else a.low < b.low;
}

fn mobius(value: usize) i128 {
    var number = value;
    var sign: i128 = 1;
    var prime: usize = 2;
    while (prime * prime <= number) : (prime += 1) {
        if (number % prime != 0) continue;
        number /= prime;
        sign = -sign;
        if (number % prime == 0) return 0;
    }
    return if (number > 1) -sign else sign;
}

fn power10(width: usize) i128 {
    var value: i128 = 1;
    for (0..width) |_| value *= 10;
    return value;
}

fn endpoint(text: []const u8) !i128 {
    if (text.len == 0 or text.len > 18 or text[0] == '0') return error.InvalidId;
    for (text) |c| if (!std.ascii.isDigit(c)) return error.InvalidId;
    return std.fmt.parseInt(i128, text, 10);
}

fn invalidSum(allocator: std.mem.Allocator, source: []const u8, any_repeats: bool) !i128 {
    // shortcut: IDs have at most 18 digits, widen the bound and fixed-width peers for larger IDs.
    var ranges: std.ArrayList(Interval) = .empty;
    defer ranges.deinit(allocator);
    var items = std.mem.splitScalar(u8, std.mem.trim(u8, source, " \r\n\t"), ',');
    while (items.next()) |raw| {
        var ends = std.mem.splitScalar(u8, std.mem.trim(u8, raw, " \r\n\t"), '-');
        const low = try endpoint(ends.next() orelse return error.InvalidRange);
        const high = try endpoint(ends.next() orelse return error.InvalidRange);
        if (ends.next() != null or low > high) return error.InvalidRange;
        try ranges.append(allocator, .{ .low = low, .high = high });
    }
    std.mem.sort(Interval, ranges.items, {}, lessThan);
    var merged: usize = 0;
    for (ranges.items) |range| {
        if (merged > 0 and range.low <= ranges.items[merged - 1].high + 1) {
            ranges.items[merged - 1].high = @max(range.high, ranges.items[merged - 1].high);
        } else {
            ranges.items[merged] = range;
            merged += 1;
        }
    }
    var total: i128 = 0;
    for (ranges.items[0..merged]) |range| {
        for (2..19) |length| {
            for (1..length / 2 + 1) |width| {
                if (length % width != 0 or (!any_repeats and length != 2 * width)) continue;
                // Mobius coefficients deduplicate IDs with several repeating periods.
                const coefficient: i128 = if (any_repeats) -mobius(length / width) else 1;
                const factor = @divTrunc(power10(length) - 1, power10(width) - 1);
                const first = @max(power10(width - 1), @divTrunc(range.low + factor - 1, factor));
                const last = @min(power10(width) - 1, @divTrunc(range.high, factor));
                if (first <= last) total += @divTrunc(coefficient * factor * (first + last) * (last - first + 1), 2);
            }
        }
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try invalidSum(a, "1-120", false) == 495);
    std.debug.assert(try invalidSum(a, "1-120", true) == 606);
    std.debug.assert(try invalidSum(a, "11-22,22-33", true) == 66);
    std.debug.assert(try invalidSum(a, "121212-121212", false) == 0);
    std.debug.assert(try invalidSum(a, "121212-121212", true) == 121212);
    std.debug.assert(try invalidSum(a, "111111-111111", true) == 111111);
    std.debug.assert(try invalidSum(a, "10000-10005", true) == 0);
    std.debug.assert(try invalidSum(a, "999999999999999999-999999999999999999", true) == 999999999999999999);
    try std.testing.expectError(error.InvalidId, invalidSum(a, "01-20", true));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try invalidSum(a, input, false)});
}
