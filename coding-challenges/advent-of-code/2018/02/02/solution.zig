const std = @import("std");

fn solve(allocator: std.mem.Allocator, source: []const u8) ![]const u8 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var seen = std.StringHashMap(u8).init(a);
    var validation_tokens = std.mem.tokenizeAny(u8, source, " \t\r\n");
    while (validation_tokens.next()) |identifier| {
        for (identifier) |c| {
            if (c < 'a' or c > 'z') return error.InvalidId;
        }
    }
    var tokens = std.mem.tokenizeAny(u8, source, " \t\r\n");
    while (tokens.next()) |identifier| {
        for (identifier, 0..) |c, i| {
            const common = try std.mem.concat(a, u8, &.{ identifier[0..i], identifier[i + 1 ..] });
            const key = try std.fmt.allocPrint(a, "{d}:{s}", .{ i, common });
            if (seen.get(key)) |old| {
                if (old != c) return allocator.dupe(u8, common);
            }
            try seen.put(key, c);
        }
    }
    return error.NoMatchingPair;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const examples = [_]struct { []const u8, []const u8 }{
        .{ "abcde fghij klmno pqrst fguij axcye wvxyz", "fgij" },
        .{ "abc abc axc", "ac" },
        .{ "ab ba abc fghij fguij", "fgij" },
    };
    for (examples) |example| {
        const actual = try solve(a, example[0]);
        defer a.free(actual);
        std.debug.assert(std.mem.eql(u8, actual, example[1]));
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
