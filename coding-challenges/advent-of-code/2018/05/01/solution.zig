const std = @import("std");
fn solve(a: std.mem.Allocator, source: []const u8) !usize {
    var stack: std.array_list.Managed(u8) = .init(a);
    defer stack.deinit();
    for (std.mem.trim(u8, source, &std.ascii.whitespace)) |c| {
        if (!std.ascii.isAlphabetic(c)) return error.InvalidPolymer;
        if (stack.items.len > 0 and (stack.items[stack.items.len - 1] ^ c) == 32) {
            _ = stack.pop();
        } else try stack.append(c);
    }
    return stack.items.len;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "dabAcCaCBAcCcaDA") == 10);
    std.debug.assert(try solve(a, "abBA") == 0);
    std.debug.assert(try solve(a, "aabAAB") == 6);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
