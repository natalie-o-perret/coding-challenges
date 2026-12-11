const std = @import("std");
const Frame = struct { children: u64, metadata: u64, values: std.ArrayList(u64) = .empty };
fn header(data: []const u64, index: *usize) !Frame {
    if (data.len - index.* < 2) return error.TruncatedHeader;
    const frame: Frame = .{ .children = data[index.*], .metadata = data[index.* + 1] };
    index.* += 2;
    return frame;
}
pub fn solve(allocator: std.mem.Allocator, source: []const u8) !struct { sum: u64, value: u64 } {
    var data: std.ArrayList(u64) = .empty;
    defer data.deinit(allocator);
    var tokens = std.mem.tokenizeAny(u8, source, " \r\n\t\x0b\x0c");
    while (tokens.next()) |token| {
        for (token) |c| {
            if (!std.ascii.isDigit(c)) return error.InvalidInteger;
        }
        try data.append(allocator, try std.fmt.parseInt(u64, token, 10));
    }
    var index: usize = 0;
    var stack: std.ArrayList(Frame) = .empty;
    defer {
        for (stack.items) |*f| f.values.deinit(allocator);
        stack.deinit(allocator);
    }
    try stack.append(allocator, try header(data.items, &index));
    var total: u64 = 0;
    var value: u64 = 0;
    while (stack.items.len > 0) {
        const frame = &stack.items[stack.items.len - 1];
        if (frame.children > 0) {
            frame.children -= 1;
            const child = try header(data.items, &index);
            try stack.append(allocator, child);
            continue;
        }
        if (frame.metadata > data.items.len - index) return error.TruncatedMetadata;
        value = 0;
        for (data.items[index .. index + @as(usize, @intCast(frame.metadata))]) |n| {
            total = try std.math.add(u64, total, n);
            const add = if (frame.values.items.len == 0) n else if (n > 0 and n <= frame.values.items.len) frame.values.items[@intCast(n - 1)] else 0;
            value = try std.math.add(u64, value, add);
        }
        index += @intCast(frame.metadata);
        frame.values.deinit(allocator);
        _ = stack.pop();
        if (stack.items.len > 0) try stack.items[stack.items.len - 1].values.append(allocator, value);
    }
    if (index != data.items.len) return error.TrailingData;
    return .{ .sum = total, .value = value };
}
pub fn checks(allocator: std.mem.Allocator) !void {
    const sample = try solve(allocator, "2 3 0 3 10 11 12 1 1 0 1 99 2 1 1 2");
    std.debug.assert(sample.sum == 138 and sample.value == 66);
    const refs = try solve(allocator, "1 3 0 1 7 0 1 2");
    std.debug.assert(refs.sum == 10 and refs.value == 7);
    for ([_][]const u8{ "", "0", "0 1", "0 0 1", "-1 0", "0 -1" }) |invalid| {
        std.debug.assert(if (solve(allocator, invalid)) |_| false else |_| true);
    }
}
pub fn main(init: std.process.Init) !void {
    try checks(init.gpa);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const answer = try solve(init.gpa, input);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{answer.value});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
