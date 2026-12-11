const std = @import("std");
fn solve(a: std.mem.Allocator, source: []const u8) !usize {
    const polymer = std.mem.trim(u8, source, &std.ascii.whitespace);
    for (polymer) |c| if (!std.ascii.isAlphabetic(c)) {
        return error.InvalidPolymer;
    };
    var stack: std.array_list.Managed(u8) = .init(a);
    defer stack.deinit();
    var best = polymer.len;
    for ('a'..'z' + 1) |skip| {
        stack.clearRetainingCapacity();
        for (polymer) |c| {
            if (std.ascii.toLower(c) == skip) continue;
            if (stack.items.len > 0 and (stack.items[stack.items.len - 1] ^ c) == 32) {
                _ = stack.pop();
            } else try stack.append(c);
        }
        best = @min(best, stack.items.len);
    }
    return best;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "dabAcCaCBAcCcaDA") == 4);
    std.debug.assert(try solve(a, "abBA") == 0);
    std.debug.assert(try solve(a, "aabAAB") == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
