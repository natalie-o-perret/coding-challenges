const std = @import("std");
pub fn solve(a: std.mem.Allocator, source: []const u8, whole: bool) !u64 {
    const text = std.mem.trim(u8, source, " \r\n\t");
    if (text.len == 0) return error.InvalidDisk;
    var disk: std.ArrayList(i64) = .empty;
    defer disk.deinit(a);
    for (text, 0..) |c, i| {
        if (c < '0' or c > '9') return error.InvalidDisk;
        for (0..c - '0') |_| try disk.append(a, if (i % 2 == 0) @intCast(i / 2) else -1);
    }
    const d = disk.items;
    if (whole) {
        var id = (text.len + 1) / 2;
        while (id > 0) {
            id -= 1;
            const size = text[2 * id] - '0';
            if (size == 0) continue;
            const file: i64 = @intCast(id);
            const start = std.mem.indexOfScalar(i64, d, file).?;
            var p: usize = 0;
            while (p < start) {
                if (d[p] != -1) {
                    p += 1;
                    continue;
                }
                var end = p;
                while (end < start and d[end] == -1) : (end += 1) {}
                if (end - p >= size) {
                    @memset(d[p..][0..size], file);
                    @memset(d[start..][0..size], -1);
                    break;
                }
                p = end;
            }
        }
    } else {
        var left: usize = 0;
        var right = d.len;
        while (left < right) {
            if (d[left] >= 0) {
                left += 1;
            } else if (d[right - 1] < 0) {
                right -= 1;
            } else {
                d[left] = d[right - 1];
                d[right - 1] = -1;
            }
        }
    }
    var total: u64 = 0;
    for (d, 0..) |id, i| {
        if (id >= 0) {
            total += @as(u64, @intCast(i)) * @as(u64, @intCast(id));
        }
    }
    return total;
}
pub fn run(init: std.process.Init, whole: bool) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "2333133121414131402", false) == 1928);
    std.debug.assert(try solve(a, "2333133121414131402", true) == 2858);
    std.debug.assert(try solve(a, "12023", true) == 12);
    std.debug.assert(try solve(a, "0", false) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, whole)});
}
