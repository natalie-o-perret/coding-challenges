const std = @import("std");
fn solve(a: std.mem.Allocator, source: []const u8) !usize {
    var bots: std.ArrayList([4]i128) = .empty;
    defer bots.deinit(a);
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        if (!std.mem.startsWith(u8, line, "pos=<")) return error.InvalidBot;
        const split = std.mem.indexOf(u8, line, ">, r=") orelse return error.InvalidBot;
        var fields = std.mem.splitScalar(u8, line[5..split], ',');
        var b: [4]i128 = undefined;
        for (0..3) |k| b[k] = try std.fmt.parseInt(i128, fields.next() orelse return error.InvalidBot, 10);
        if (fields.next() != null) return error.InvalidBot;
        b[3] = try std.fmt.parseInt(i128, line[split + 5 ..], 10);
        if (b[3] < 0) return error.InvalidRadius;
        try bots.append(a, b);
    }
    if (bots.items.len == 0) return error.NoBots;
    var best = bots.items[0];
    for (bots.items) |b| {
        if (b[3] > best[3]) best = b;
    }
    var count: usize = 0;
    for (bots.items) |b| {
        var distance: u128 = 0;
        for (0..3) |k| distance += @abs(b[k] - best[k]);
        if (distance <= @as(u128, @intCast(best[3]))) count += 1;
    }
    return count;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0") == 2);
    std.debug.assert(try solve(a, "pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0") == 2);
    std.debug.assert(try solve(a, "pos=<5,0,0>, r=0\npos=<2,0,0>, r=0") == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
