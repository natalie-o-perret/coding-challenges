const std = @import("std");
fn spinlock(a: std.mem.Allocator, step: usize, count: usize) !usize {
    var buffer: std.ArrayList(usize) = .empty;
    defer buffer.deinit(a);
    try buffer.append(a, 0);
    var position: usize = 0;
    for (1..count + 1) |value| {
        position = (position + step % buffer.items.len) % buffer.items.len + 1;
        try buffer.insert(a, position, value);
    }
    return buffer.items[(position + 1) % buffer.items.len];
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try spinlock(init.gpa, 3, 2017) == 638);
    std.debug.assert(try spinlock(init.gpa, 0, 3) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const step = try std.fmt.parseInt(usize, std.mem.trim(u8, input, &std.ascii.whitespace), 10);
    std.debug.print("Zig: {d}\n", .{try spinlock(init.gpa, step, 2017)});
}
