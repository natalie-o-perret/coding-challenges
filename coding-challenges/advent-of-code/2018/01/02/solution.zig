const std = @import("std");
const Row = struct { residue: i128, value: i128, index: usize };

fn less(_: void, a: Row, b: Row) bool {
    if (a.residue != b.residue) return a.residue < b.residue;
    if (a.value != b.value) return a.value < b.value;
    return a.index < b.index;
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !?i128 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var prefixes: std.ArrayList(i128) = .empty;
    var tokens = std.mem.tokenizeAny(u8, source, " \t\r\n");
    var total: i128 = 0;
    var seen = std.AutoHashMap(i128, void).init(a);
    try seen.put(0, {});
    var first_repeat: ?i128 = null;
    while (tokens.next()) |token| {
        try prefixes.append(a, total);
        total = try std.math.add(i128, total, try std.fmt.parseInt(i128, token, 10));
        if (seen.contains(total) and first_repeat == null) first_repeat = total;
        try seen.put(total, {});
    }
    if (prefixes.items.len == 0) return error.EmptyInput;
    if (total == 0) return first_repeat;
    const direction: i128 = if (total > 0) 1 else -1;
    const step = try std.math.mul(i128, total, direction);
    // Only neighbouring prefix levels in a residue can give the earliest repeat.
    const rows = try a.alloc(Row, prefixes.items.len);
    for (prefixes.items, 0..) |p, i| {
        const value = try std.math.mul(i128, p, direction);
        rows[i] = .{ .residue = @mod(value, step), .value = value, .index = i };
    }
    std.mem.sort(Row, rows, {}, less);
    var previous: ?Row = null;
    var best_time: ?i128 = null;
    var answer: ?i128 = null;
    for (rows) |row| {
        if (previous) |old| {
            if (old.residue == row.residue) {
                const delta = try std.math.sub(i128, row.value, old.value);
                const time = if (delta == 0) @as(i128, @intCast(row.index)) else try std.math.add(i128, try std.math.mul(i128, @divExact(delta, step), @intCast(rows.len)), @intCast(old.index));
                if (best_time == null or time < best_time.?) {
                    best_time = time;
                    answer = try std.math.mul(i128, row.value, direction);
                }
                if (delta == 0) continue;
            }
        }
        previous = row;
    }
    return answer;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert((try solve(a, "+1\n-2\n+3\n+1")).? == 2);
    std.debug.assert((try solve(a, "+3\n+3\n+4\n-2\n-4")).? == 10);
    std.debug.assert((try solve(a, "-3\n-3\n-4\n+2\n+4")).? == -10);
    std.debug.assert((try solve(a, "+1\n-1")).? == 0);
    std.debug.assert(try solve(a, "+1") == null);
    std.debug.assert((try solve(a, "+1000000000\n-999999999")).? == 1000000000);
    std.debug.assert((try solve(a, "-1000000000\n+999999999")).? == -1000000000);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{(try solve(a, input)) orelse return error.NoRepeatedFrequency});
}
