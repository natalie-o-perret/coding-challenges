const std = @import("std");

fn validInput(text: []const u8) bool {
    if (text.len == 0) return false;
    for (text) |digit| {
        if (!std.ascii.isDigit(digit)) return false;
    }
    return true;
}

fn lookAndSay(allocator: std.mem.Allocator, text: []const u8) ![]u8 {
    var output: std.ArrayList(u8) = .empty;
    errdefer output.deinit(allocator);
    var start: usize = 0;
    while (start < text.len) {
        var end = start + 1;
        while (end < text.len and text[end] == text[start]) : (end += 1) {}
        try output.print(allocator, "{d}{c}", .{ end - start, text[start] });
        start = end;
    }
    return output.toOwnedSlice(allocator);
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const tests = [_][2][]const u8{
        .{ "1", "11" },
        .{ "11", "21" },
        .{ "21", "1211" },
        .{ "1211", "111221" },
        .{ "111221", "312211" },
        .{ "", "" },
        .{ "111111111111", "121" },
    };
    for (tests) |example| {
        const actual = try lookAndSay(allocator, example[0]);
        defer allocator.free(actual);
        std.debug.assert(std.mem.eql(u8, actual, example[1]));
    }
    std.debug.assert(validInput("0123456789"));
    std.debug.assert(!validInput(""));
    std.debug.assert(!validInput("12x"));
    std.debug.assert(!validInput("\u{0661}"));

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .unlimited);
    defer allocator.free(input);
    const seed = std.mem.trim(u8, input, &std.ascii.whitespace);
    if (!validInput(seed)) return error.InvalidInput;
    var sequence = try allocator.dupe(u8, seed);
    defer allocator.free(sequence);
    for (0..50) |_| {
        const next = try lookAndSay(allocator, sequence);
        allocator.free(sequence);
        sequence = next;
    }

    var buffer: [128]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    try stdout.interface.print("Zig: {d}\n", .{sequence.len});
    try stdout.interface.flush();
}
