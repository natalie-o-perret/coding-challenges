const std = @import("std");

fn solve(source: []const u8, part: u8) !u64 {
    var x: i64 = 0;
    var y: i64 = 0;
    var peak: u64 = 0;
    var steps = std.mem.splitScalar(u8, std.mem.trim(u8, source, " \r\n\t"), ',');
    while (steps.next()) |step| {
        if (std.mem.eql(u8, step, "n")) {
            y += 1;
        } else if (std.mem.eql(u8, step, "ne")) {
            x += 1;
        } else if (std.mem.eql(u8, step, "se")) {
            x += 1;
            y -= 1;
        } else if (std.mem.eql(u8, step, "s")) {
            y -= 1;
        } else if (std.mem.eql(u8, step, "sw")) {
            x -= 1;
        } else if (std.mem.eql(u8, step, "nw")) {
            x -= 1;
            y += 1;
        } else return error.InvalidDirection;
        peak = @max(peak, @abs(x), @abs(y), @abs(x + y));
    }
    return if (part == 1) @max(@abs(x), @abs(y), @abs(x + y)) else peak;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve("ne,ne,sw,sw", 1) == 0);
    std.debug.assert(try solve("se,sw,se,sw,sw", 1) == 3);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solve(source, 1)});
}
