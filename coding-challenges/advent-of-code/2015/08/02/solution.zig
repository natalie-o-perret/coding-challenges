const std = @import("std");

fn encodingOverhead(literal: []const u8) usize {
    var overhead: usize = 2;
    for (literal) |c| {
        if (c == '"' or c == '\\') overhead += 1;
    }
    return overhead;
}

pub fn main(init: std.process.Init) !void {
    var sample: usize = 0;
    for ([_][]const u8{ "\"\"", "\"abc\"", "\"aaa\\\"aaa\"", "\"\\x27\"" }) |line| sample += encodingOverhead(line);
    std.debug.assert(sample == 19);
    std.debug.assert(encodingOverhead("\"\\\\\"") == 6);
    std.debug.assert(encodingOverhead("\"é🙂\"") == 4);
    std.debug.assert(encodingOverhead("") == 2);

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);
    var answer: usize = 0;
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        if (line.len == 0 and lines.peek() == null) break;
        answer += encodingOverhead(std.mem.trimEnd(u8, line, "\r"));
    }
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{answer});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
