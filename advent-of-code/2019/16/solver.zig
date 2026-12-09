const std = @import("std");
fn parse(a: std.mem.Allocator, text: []const u8) ![]u8 {
    const s = std.mem.trim(u8, text, " \r\n\t");
    if (s.len == 0) return error.EmptySignal;
    const p = try a.alloc(u8, s.len);
    for (s, 0..) |c, i| {
        if (c < '0' or c > '9') return error.InvalidSignal;
        p[i] = c - '0';
    }
    return p;
}
fn transform(a: std.mem.Allocator, digits: []const u8, repeats: usize, phases: usize, offset: usize, width: usize) ![]const u8 {
    const size = digits.len * repeats;
    if (repeats == 0 or offset + width > size) return error.InvalidBounds;
    var values = try a.alloc(u8, size - offset);
    defer a.free(values);
    for (values, 0..) |*x, i| x.* = digits[(i + offset) % digits.len];
    for (0..phases) |_| {
        if (offset >= size / 2) {
            var sum: u8 = 0;
            var i = values.len;
            while (i > 0) {
                i -= 1;
                sum = (sum + values[i]) % 10;
                values[i] = sum;
            }
        } else {
            const prefix = try a.alloc(i64, values.len + 1);
            defer a.free(prefix);
            prefix[0] = 0;
            for (values, 0..) |x, i| prefix[i + 1] = prefix[i] + x;
            const next = try a.alloc(u8, values.len);
            for (offset..size) |i| {
                const step = i + 1;
                var sum: i64 = 0;
                var start = i;
                while (start < size) : (start += 4 * step) {
                    sum += prefix[@min(size, start + step) - offset] - prefix[start - offset];
                    const negative = start + 2 * step;
                    if (negative < size) sum -= prefix[@min(size, negative + step) - offset] - prefix[negative - offset];
                }
                next[i - offset] = @intCast(@abs(sum) % 10);
            }
            a.free(values);
            values = next;
        }
    }
    const out = try a.alloc(u8, width);
    for (out, values[0..width]) |*c, n| c.* = n + '0';
    return out;
}
pub fn solve(a: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    const p = try parse(a, text);
    defer a.free(p);
    if (part == 1) return transform(a, p, 1, 100, 0, 8);
    if (p.len < 7) return error.MissingOffset;
    var offset: usize = 0;
    for (p[0..7]) |d| offset = 10 * offset + d;
    return transform(a, p, 10000, 100, offset, 8);
}
pub fn selfTest(a: std.mem.Allocator) !void {
    const p = try parse(a, "12345678");
    defer a.free(p);
    const x = try transform(a, p, 1, 4, 0, 8);
    defer a.free(x);
    const y = try transform(a, p, 1, 1, 4, 4);
    defer a.free(y);
    const z = try transform(a, p, 1, 4, 1, 7);
    defer a.free(z);
    std.debug.assert(std.mem.eql(u8, x, "01029498") and std.mem.eql(u8, y, "6158") and std.mem.eql(u8, z, "1029498"));
}
