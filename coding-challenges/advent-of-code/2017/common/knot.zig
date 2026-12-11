const std = @import("std");

pub fn sparse(a: std.mem.Allocator, lengths: []const usize, size: usize, rounds: usize) ![]usize {
    if (size == 0) return error.InvalidSize;
    for (lengths) |n| if (n > size) return error.InvalidLength;
    const values = try a.alloc(usize, size);
    for (values, 0..) |*value, i| value.* = i;
    var position: usize = 0;
    var skip: usize = 0;
    for (0..rounds) |_| {
        for (lengths) |length| {
            for (0..length / 2) |i| {
                std.mem.swap(usize, &values[(position + i) % size], &values[(position + length - 1 - i) % size]);
            }
            position = (position + length + skip) % size;
            skip = (skip + 1) % size;
        }
    }
    return values;
}

pub fn hash(a: std.mem.Allocator, text: []const u8) ![16]u8 {
    const lengths = try a.alloc(usize, text.len + 5);
    defer a.free(lengths);
    for (text, 0..) |b, i| lengths[i] = b;
    @memcpy(lengths[text.len..], &[_]usize{ 17, 31, 73, 47, 23 });
    const values = try sparse(a, lengths, 256, 64);
    defer a.free(values);
    var output = [_]u8{0} ** 16;
    for (values, 0..) |n, i| output[i / 16] ^= @intCast(n);
    return output;
}
