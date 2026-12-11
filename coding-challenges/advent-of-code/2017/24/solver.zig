const std = @import("std");
pub const Result = struct { strongest: u64 = 0, length: usize = 0, longest: u64 = 0 };
fn visit(components: []const [2]u64, used: []bool, port: u64) Result {
    var result: Result = .{};
    for (components, 0..) |pair, i| {
        const a = pair[0];
        const b = pair[1];
        if (used[i] or (a != port and b != port)) continue;
        used[i] = true;
        const child = visit(components, used, if (a == port) b else a);
        used[i] = false;
        result.strongest = @max(result.strongest, a + b + child.strongest);
        if (child.length + 1 > result.length or (child.length + 1 == result.length and a + b + child.longest > result.longest)) {
            result.length = child.length + 1;
            result.longest = a + b + child.longest;
        }
    }
    return result;
}
pub fn bridges(a: std.mem.Allocator, source: []const u8) !Result {
    var components: std.ArrayList([2]u64) = .empty;
    defer components.deinit(a);
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        var parts = std.mem.splitScalar(u8, std.mem.trim(u8, line, " \t"), '/');
        const left = try std.fmt.parseInt(u64, parts.next() orelse return error.InvalidComponent, 10);
        const right = try std.fmt.parseInt(u64, parts.next() orelse return error.InvalidComponent, 10);
        if (parts.next() != null) return error.InvalidComponent;
        try components.append(a, .{ left, right });
    }
    const used = try a.alloc(bool, components.items.len);
    defer a.free(used);
    @memset(used, false);
    return visit(components.items, used, 0);
}
