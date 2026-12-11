const std = @import("std");

fn recipesAfter(allocator: std.mem.Allocator, count: usize) ![10]u8 {
    var scores: std.ArrayList(u8) = .empty;
    defer scores.deinit(allocator);
    try scores.appendSlice(allocator, &.{ 3, 7 });
    var a: usize = 0;
    var b: usize = 1;
    while (scores.items.len < count + 10) {
        const total = scores.items[a] + scores.items[b];
        if (total >= 10) try scores.append(allocator, 1);
        try scores.append(allocator, total % 10);
        a = (a + scores.items[a] + 1) % scores.items.len;
        b = (b + scores.items[b] + 1) % scores.items.len;
    }
    var answer: [10]u8 = undefined;
    for (&answer, 0..) |*digit, i| digit.* = '0' + scores.items[count + i];
    return answer;
}
fn solve(allocator: std.mem.Allocator, source: []const u8) ![10]u8 {
    const text = std.mem.trim(u8, source, " \t\r\n");
    if (text.len == 0) return error.ExpectedDigits;
    for (text) |c| if (!std.ascii.isDigit(c)) return error.ExpectedDigits;
    return recipesAfter(allocator, try std.fmt.parseInt(usize, text, 10));
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(std.mem.eql(u8, &(try recipesAfter(a, 0)), "3710101245"));
    std.debug.assert(std.mem.eql(u8, &(try recipesAfter(a, 9)), "5158916779"));
    std.debug.assert(std.mem.eql(u8, &(try recipesAfter(a, 5)), "0124515891"));
    std.debug.assert(std.mem.eql(u8, &(try recipesAfter(a, 2018)), "5941429882"));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .limited(1024));
    defer a.free(input);
    const answer = try solve(a, input);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {s}\n", .{answer});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
