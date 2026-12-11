const std = @import("std");
fn solve(a: std.mem.Allocator, source: []const u8, rows: usize) !u64 {
    const text = std.mem.trim(u8, source, &std.ascii.whitespace);
    if (text.len == 0) return error.InvalidRow;
    var row = try a.alloc(u64, (text.len + 63) / 64);
    defer a.free(row);
    var next = try a.alloc(u64, row.len);
    defer a.free(next);
    @memset(row, 0);
    for (text, 0..) |c, i| {
        if (c != '.' and c != '^') return error.InvalidTile;
        if (c == '^') row[i / 64] |= @as(u64, 1) << @as(u6, @intCast(i % 64));
    }
    const mask = @as(u64, std.math.maxInt(u64)) >> @as(u6, @intCast((64 - text.len % 64) % 64));
    var safe: u64 = 0;
    for (0..rows) |_| {
        safe += text.len;
        for (row) |word| safe -= @popCount(word);
        for (row, 0..) |word, i| {
            const left = (word << 1) | (if (i > 0) row[i - 1] >> 63 else @as(u64, 0));
            const right = (word >> 1) | (if (i + 1 < row.len) row[i + 1] << 63 else @as(u64, 0));
            next[i] = left ^ right;
        }
        next[next.len - 1] &= mask;
        std.mem.swap([]u64, &row, &next);
    }
    return safe;
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, ".^^.^.^^^^", 10) == 38);
    std.debug.assert(try solve(init.gpa, "^", 2) == 1);
    std.debug.assert(try solve(init.gpa, "^" ++ "." ** 63 ++ "^", 2) == 126);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input, 400000)});
}
