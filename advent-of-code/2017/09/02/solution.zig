const std = @import("std");

fn solve(source: []const u8, part: u8) !usize {
    var depth: usize = 0;
    var score: usize = 0;
    var garbage: usize = 0;
    var inside = false;
    var cancel = false;
    for (std.mem.trim(u8, source, " \r\n\t")) |c| {
        if (cancel) {
            cancel = false;
        } else if (inside) {
            switch (c) {
                '!' => cancel = true,
                '>' => inside = false,
                else => garbage += 1,
            }
        } else switch (c) {
            '<' => inside = true,
            '{' => {
                depth += 1;
                score += depth;
            },
            '}' => {
                if (depth == 0) return error.InvalidStream;
                depth -= 1;
            },
            ',' => {},
            else => return error.InvalidStream,
        }
    }
    if (depth != 0 or inside or cancel) return error.InvalidStream;
    return if (part == 1) score else garbage;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 2) == 8);
    std.debug.assert(try solve("<{o\"i!a,<{i<a>", 2) == 10);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solve(source, 2)});
}
