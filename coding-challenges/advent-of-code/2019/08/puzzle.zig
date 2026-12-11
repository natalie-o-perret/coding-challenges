const std = @import("std");
const Allocator = std.mem.Allocator;
fn count(layer: []const u8, pixel: u8) usize {
    return std.mem.count(u8, layer, &.{pixel});
}
pub fn decode(a: Allocator, source: []const u8, width: usize, height: usize, part: u8) ![]const u8 {
    const text = std.mem.trim(u8, source, " \r\n\t");
    const size = width * height;
    if (text.len == 0 or text.len % size != 0) return error.InvalidImage;
    for (text) |c| {
        if (c < '0' or c > '9') return error.InvalidImage;
    }
    if (part == 1) {
        var best = text[0..size];
        var i = size;
        while (i < text.len) : (i += size) {
            const layer = text[i .. i + size];
            if (count(layer, '0') < count(best, '0')) best = layer;
        }
        return std.fmt.allocPrint(a, "{d}", .{count(best, '1') * count(best, '2')});
    }
    const image = try a.alloc(u8, size + height - 1);
    errdefer a.free(image);
    for (0..height) |y| {
        if (y > 0) image[y * (width + 1) - 1] = '\n';
        for (0..width) |x| {
            var pixel: u8 = '2';
            var i = y * width + x;
            while (i < text.len) : (i += size) {
                if (text[i] != '2') {
                    pixel = text[i];
                    break;
                }
            }
            image[y * (width + 1) + x] = switch (pixel) {
                '1' => '#',
                '0', '2' => ' ',
                else => return error.InvalidVisiblePixel,
            };
        }
    }
    return image;
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return decode(a, text, 25, 6, part);
}
pub fn check(a: Allocator) !void {
    const checksum = try decode(a, "123456789012", 3, 2, 1);
    defer a.free(checksum);
    std.debug.assert(std.mem.eql(u8, checksum, "1"));
    const image = try decode(a, "0222112222120000", 2, 2, 2);
    defer a.free(image);
    std.debug.assert(std.mem.eql(u8, image, " #\n# "));
}
