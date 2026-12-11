const std = @import("std");
const Image = struct { n: usize, cells: [81]bool = [_]bool{false} ** 81 };
fn pattern(text: []const u8) !Image {
    var rows = std.mem.splitScalar(u8, text, '/');
    var result: Image = .{ .n = 0 };
    var y: usize = 0;
    while (rows.next()) |row| {
        if (y == 0) {
            result.n = row.len;
            if (result.n < 2 or result.n > 4) return error.InvalidPattern;
        }
        if (row.len != result.n or y >= result.n) return error.InvalidPattern;
        for (row, 0..) |c, x| {
            if (c != '.' and c != '#') return error.InvalidPixel;
            result.cells[y * result.n + x] = c == '#';
        }
        y += 1;
    }
    if (y != result.n) return error.InvalidPattern;
    return result;
}
fn key(image: Image) u32 {
    var bits: u32 = 0;
    for (image.cells[0 .. image.n * image.n], 0..) |pixel, i| if (pixel) {
        bits |= @as(u32, 1) << @intCast(i);
    };
    return bits | (@as(u32, @intCast(image.n)) << 16);
}
const Rules = std.AutoHashMap(u32, Image);
fn enhance(image: Image, rules: *const Rules) !Image {
    const b: usize = if (image.n % 2 == 0) 2 else 3;
    var output: Image = .{ .n = image.n / b * (b + 1) };
    if (output.n > 9) return error.ImageTooLarge;
    var y: usize = 0;
    while (y < image.n) : (y += b) {
        var x: usize = 0;
        while (x < image.n) : (x += b) {
            var block: Image = .{ .n = b };
            for (0..b) |dy| for (0..b) |dx| {
                block.cells[dy * b + dx] = image.cells[(y + dy) * image.n + x + dx];
            };
            const replacement = rules.get(key(block)) orelse return error.MissingRule;
            for (0..b + 1) |dy| for (0..b + 1) |dx| {
                output.cells[(y / b * (b + 1) + dy) * output.n + x / b * (b + 1) + dx] = replacement.cells[dy * (b + 1) + dx];
            };
        }
    }
    return output;
}
fn visit(a: std.mem.Allocator, image: Image, remaining: usize, rules: *const Rules, cache: *std.AutoHashMap(u64, u64)) anyerror!u64 {
    const cache_key = @as(u64, key(image)) | (@as(u64, @intCast(remaining)) << 32);
    if (cache.get(cache_key)) |answer| return answer;
    var expanded = image;
    for (0..@min(remaining, 3)) |_| expanded = try enhance(expanded, rules);
    var answer: u64 = 0;
    if (remaining <= 3) {
        for (expanded.cells[0 .. expanded.n * expanded.n]) |pixel| if (pixel) {
            answer += 1;
        };
    } else {
        var y: usize = 0;
        while (y < 9) : (y += 3) {
            var x: usize = 0;
            while (x < 9) : (x += 3) {
                var block: Image = .{ .n = 3 };
                for (0..3) |dy| for (0..3) |dx| {
                    block.cells[dy * 3 + dx] = expanded.cells[(y + dy) * 9 + x + dx];
                };
                answer += try visit(a, block, remaining - 3, rules, cache);
            }
        }
    }
    try cache.put(cache_key, answer);
    return answer;
}
pub fn countPixels(a: std.mem.Allocator, source: []const u8, iterations: usize) !u64 {
    var rules = Rules.init(a);
    defer rules.deinit();
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        var parts = std.mem.splitSequence(u8, line, " => ");
        var image = try pattern(parts.next() orelse return error.InvalidRule);
        const output = try pattern(parts.next() orelse return error.InvalidRule);
        if (parts.next() != null or image.n > 3 or output.n != image.n + 1) return error.InvalidRule;
        for (0..4) |_| {
            var flipped: Image = .{ .n = image.n };
            for (0..image.n) |y| for (0..image.n) |x| {
                flipped.cells[y * image.n + x] = image.cells[y * image.n + image.n - 1 - x];
            };
            for ([2]Image{ image, flipped }) |variant| {
                const k = key(variant);
                if (rules.get(k)) |previous| {
                    if (!std.meta.eql(previous, output)) return error.ConflictingSymmetry;
                }
                try rules.put(k, output);
            }
            var rotated: Image = .{ .n = image.n };
            for (0..image.n) |y| for (0..image.n) |x| {
                rotated.cells[y * image.n + x] = image.cells[(image.n - 1 - x) * image.n + y];
            };
            image = rotated;
        }
    }
    var cache = std.AutoHashMap(u64, u64).init(a);
    defer cache.deinit();
    return visit(a, try pattern(".#./..#/###"), iterations, &rules, &cache);
}
