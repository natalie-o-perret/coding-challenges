const std = @import("std");
fn afterZero(step: usize, count: usize) usize {
    var position: usize = 0;
    var answer: usize = 0;
    for (1..count + 1) |value| {
        position = (position + step % value) % value + 1;
        if (position == 1) answer = value;
    }
    return answer;
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(afterZero(3, 9) == 9);
    std.debug.assert(afterZero(0, 9) == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const step = try std.fmt.parseInt(usize, std.mem.trim(u8, input, &std.ascii.whitespace), 10);
    std.debug.print("Zig: {d}\n", .{afterZero(step, 50000000)});
}
