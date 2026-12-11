const std = @import("std");
const md5 = @import("year").md5;
const Hash = struct { triple: ?u4 = null, mask: u16 = 0 };
fn digest(salt: []const u8, index: usize, rounds: usize) !Hash {
    var buffer: [4096]u8 = undefined;
    const first = try std.fmt.bufPrint(&buffer, "{s}{d}", .{ salt, index });
    var value = md5.hex(first);
    for (1..rounds) |_| value = md5.hex(&value);
    var h: Hash = .{};
    for (0..30) |i| {
        if (value[i] != value[i + 1] or value[i] != value[i + 2]) continue;
        const c: u4 = @intCast(std.mem.indexOfScalar(u8, "0123456789abcdef", value[i]).?);
        if (h.triple == null) h.triple = c;
        if (i + 4 < value.len and value[i] == value[i + 3] and value[i] == value[i + 4]) h.mask |= @as(u16, 1) << c;
    }
    return h;
}
fn add(counts: *[16]i32, mask: u16, delta: i32) void {
    for (counts, 0..) |*n, c| {
        if (mask & (@as(u16, 1) << @intCast(c)) != 0) n.* += delta;
    }
}
fn solve(source: []const u8, rounds: usize, needed: usize) !usize {
    const salt = std.mem.trim(u8, source, " \r\n\t");
    if (salt.len == 0 or rounds == 0 or needed == 0) return error.InvalidParameters;
    var window: [1001]Hash = undefined;
    var counts = [_]i32{0} ** 16;
    for (&window, 0..) |*h, i| {
        h.* = try digest(salt, i, rounds);
        if (i > 0) add(&counts, h.mask, 1);
    }
    var found: usize = 0;
    var i: usize = 0;
    while (true) : (i += 1) {
        if (window[i % 1001].triple) |c| {
            if (counts[c] > 0) {
                found += 1;
                if (found == needed) return i;
            }
        }
        add(&counts, window[(i + 1) % 1001].mask, -1);
        window[i % 1001] = try digest(salt, i + 1001, rounds);
        add(&counts, window[i % 1001].mask, 1);
    }
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve("abc", 1, 1) == 39);
    std.debug.assert(try solve("abc", 2017, 1) == 10);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    const cwd = try std.Io.Dir.cwd().realPathFileAlloc(init.io, ".", init.gpa);
    defer init.gpa.free(cwd);
    var buffer: [128]u8 = undefined;
    try std.Io.File.stdout().writeStreamingAll(init.io, try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try solve(text, if (std.mem.eql(u8, std.fs.path.basename(cwd), "02")) 2017 else 1, 64)}));
}
