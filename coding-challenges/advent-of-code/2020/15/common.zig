const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, turn: usize) !usize {
    if (turn == 0 or turn >= std.math.maxInt(i32)) return error.InvalidTurn;
    var start: std.ArrayList(usize) = .empty;
    defer start.deinit(a);
    var fields = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), ',');
    while (fields.next()) |s| {
        if (s.len == 0) return error.InvalidNumber;
        for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidNumber;
        const n = try std.fmt.parseInt(u31, s, 10);
        if (n == std.math.maxInt(i32)) return error.InvalidNumber;
        try start.append(a, n);
    }
    if (turn <= start.items.len) return start.items[turn - 1];
    const last = try a.alloc(u32, turn);
    defer a.free(last);
    @memset(last, 0);
    var overflow = std.AutoHashMap(usize, u32).init(a);
    defer overflow.deinit();
    for (start.items[0 .. start.items.len - 1], 1..) |n, i| {
        if (n < turn) {
            last[n] = @intCast(i);
        } else try overflow.put(n, @intCast(i));
    }
    var n = start.items[start.items.len - 1];
    for (start.items.len..turn) |i| {
        const previous = if (n < turn) last[n] else overflow.get(n) orelse 0;
        if (n < turn) {
            last[n] = @intCast(i);
        } else try overflow.put(n, @intCast(i));
        n = if (previous == 0) 0 else i - previous;
    }
    return n;
}
pub fn check(a: std.mem.Allocator) !void {
    std.debug.assert(try solve(a, "0,3,6", 2020) == 436);
    std.debug.assert(try solve(a, "1,3,2", 2020) == 1);
    std.debug.assert(try solve(a, "1,2,1", 4) == 2);
    std.debug.assert(try solve(a, "99999,0", 3) == 0);
}
