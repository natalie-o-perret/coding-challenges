const std = @import("std");

fn calculateFloor(source: []const u8) i32 {
    var floor: i32 = 0;
    for (source) |character| {
        switch (character) {
            '(' => floor += 1,
            ')' => floor -= 1,
            else => {},
        }
    }
    return floor;
}

pub fn main(init: std.process.Init) !void {
    // Test cases with assertions
    std.debug.assert(calculateFloor("(())") == 0);
    std.debug.assert(calculateFloor("()()") == 0);
    std.debug.assert(calculateFloor("(((") == 3);
    std.debug.assert(calculateFloor("(()(()(") == 3);
    std.debug.assert(calculateFloor("))(((((") == 3);
    std.debug.assert(calculateFloor("())") == -1);
    std.debug.assert(calculateFloor("))(") == -1);
    std.debug.assert(calculateFloor(")))") == -3);
    std.debug.assert(calculateFloor(")())())") == -3);

    // Calculate and print the answer
    const allocator = init.gpa;

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .limited(1024 * 1024));
    defer allocator.free(input);

    std.debug.print("Zig: {d}\n", .{calculateFloor(input)});
}
