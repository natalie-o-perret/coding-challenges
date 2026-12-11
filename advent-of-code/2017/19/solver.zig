const std = @import("std");
pub const Result = struct { letters: []const u8, steps: usize };
fn at(rows: []const []const u8, x: i64, y: i64) u8 {
    if (x < 0 or y < 0) return ' ';
    const ix: usize = @intCast(x);
    const iy: usize = @intCast(y);
    if (iy >= rows.len) return ' ';
    const row = rows[iy];
    return if (ix >= row.len) ' ' else row[ix];
}
pub fn trace(a: std.mem.Allocator, source: []const u8) !Result {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(a);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |line| try rows.append(a, std.mem.trimEnd(u8, line, "\r"));
    if (rows.items.len == 0) return error.NoEntrance;
    var entrance: ?usize = null;
    for (rows.items[0], 0..) |c, i| if (c == '|') {
        if (entrance != null) return error.MultipleEntrances;
        entrance = i;
    };
    var x: i64 = @intCast(entrance orelse return error.NoEntrance);
    var y: i64 = 0;
    var dx: i64 = 0;
    var dy: i64 = 1;
    var steps: usize = 0;
    var letters: std.ArrayList(u8) = .empty;
    errdefer letters.deinit(a);
    var seen = std.AutoHashMap([4]i64, void).init(a);
    defer seen.deinit();
    while (at(rows.items, x, y) != ' ') {
        const state = [4]i64{ x, y, dx, dy };
        if (seen.contains(state)) return error.CyclicPath;
        try seen.put(state, {});
        const cell = at(rows.items, x, y);
        if (std.ascii.isAlphabetic(cell)) {
            try letters.append(a, cell);
        } else if (cell == '+') {
            var count: usize = 0;
            var turn: [2]i64 = undefined;
            for ([2][2]i64{ .{ dy, dx }, .{ -dy, -dx } }) |p| if (at(rows.items, x + p[0], y + p[1]) != ' ') {
                count += 1;
                turn = p;
            };
            if (count != 1) return error.AmbiguousJunction;
            dx = turn[0];
            dy = turn[1];
        } else if (cell != '|' and cell != '-') return error.InvalidCell;
        x += dx;
        y += dy;
        steps += 1;
    }
    return .{ .letters = try letters.toOwnedSlice(a), .steps = steps };
}
