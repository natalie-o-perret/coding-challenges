const std = @import("std");

fn recipesBefore(allocator: std.mem.Allocator, text: []const u8) !usize {
    if (text.len == 0) return error.ExpectedDigits;
    const target = try allocator.alloc(u8, text.len);
    defer allocator.free(target);
    for (text, target) |c, *digit| {
        if (!std.ascii.isDigit(c)) return error.ExpectedDigits;
        digit.* = c - '0';
    }
    var scores: std.ArrayList(u8) = .empty;
    defer scores.deinit(allocator);
    try scores.appendSlice(allocator, &.{ 3, 7 });
    if (std.mem.indexOf(u8, scores.items, target)) |i| return i;
    var a: usize = 0;
    var b: usize = 1;
    while (true) {
        const total = scores.items[a] + scores.items[b];
        if (total >= 10) {
            try scores.append(allocator, 1);
            if (std.mem.endsWith(u8, scores.items, target)) return scores.items.len - target.len;
        }
        try scores.append(allocator, total % 10);
        if (std.mem.endsWith(u8, scores.items, target)) return scores.items.len - target.len;
        a = (a + scores.items[a] + 1) % scores.items.len;
        b = (b + scores.items[b] + 1) % scores.items.len;
    }
}
fn solve(allocator: std.mem.Allocator, source: []const u8) !usize {
    return recipesBefore(allocator, std.mem.trim(u8, source, " \t\r\n"));
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const texts = [_][]const u8{ "3", "7", "37", "1", "10", "51589", "01245", "59414" };
    const expected = [_]usize{ 0, 1, 0, 2, 2, 9, 5, 2018 };
    for (texts, expected) |text, value| std.debug.assert(try solve(a, text) == value);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .limited(1024));
    defer a.free(input);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try solve(a, input)});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
