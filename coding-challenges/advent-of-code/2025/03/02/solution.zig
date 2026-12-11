const std = @import("std");

fn maxJoltage(bank: []const u8, width: usize) !i64 {
    if (width == 0 or width > 12 or bank.len < width) return error.InvalidBank;
    for (bank) |c| if (c < '1' or c > '9') return error.InvalidBank;
    var start: usize = 0;
    var value: i64 = 0;
    var remaining = width;
    while (remaining > 0) : (remaining -= 1) {
        var best = start;
        for (start + 1..bank.len - remaining + 1) |index| {
            if (bank[index] > bank[best]) best = index;
        }
        value = value * 10 + bank[best] - '0';
        start = best + 1;
    }
    return value;
}

fn totalJoltage(source: []const u8, width: usize) !i64 {
    var total: i64 = 0;
    var banks = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (banks.next()) |bank| {
        total = try std.math.add(i64, total, try maxJoltage(std.mem.trimEnd(u8, bank, "\r"), width));
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try maxJoltage("123456789123", 2) == 93);
    std.debug.assert(try maxJoltage("9123456789123", 12) == 923456789123);
    std.debug.assert(try maxJoltage("111111111119", 12) == 111111111119);
    std.debug.assert(try maxJoltage("999999999999", 12) == 999999999999);
    const example = "123456789123\n9123456789123\n111111111119";
    std.debug.assert(try totalJoltage(example, 2) == 211);
    std.debug.assert(try totalJoltage(example, 12) == 1158024689365);
    try std.testing.expectError(error.InvalidBank, maxJoltage("123", 12));
    try std.testing.expectError(error.InvalidBank, maxJoltage("102", 2));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try totalJoltage(input, 12)});
}
