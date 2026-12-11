const std = @import("std");

fn literalOverhead(literal: []const u8) !usize {
    if (literal.len < 2 or literal[0] != '"' or literal[literal.len - 1] != '"') return error.InvalidLiteral;
    var overhead: usize = 2;
    var i: usize = 1;
    while (i < literal.len - 1) {
        if (literal[i] == '"' or literal[i] < 32) return error.InvalidLiteral;
        if (literal[i] != '\\') {
            i += 1;
        } else if (i + 1 < literal.len - 1 and (literal[i + 1] == '\\' or literal[i + 1] == '"')) {
            overhead += 1;
            i += 2;
        } else if (i + 3 < literal.len - 1 and literal[i + 1] == 'x' and std.ascii.isHex(literal[i + 2]) and std.ascii.isHex(literal[i + 3])) {
            overhead += 3;
            i += 4;
        } else return error.InvalidLiteral;
    }
    return overhead;
}

pub fn main(init: std.process.Init) !void {
    var sample: usize = 0;
    for ([_][]const u8{ "\"\"", "\"abc\"", "\"aaa\\\"aaa\"", "\"\\x27\"" }) |line| sample += try literalOverhead(line);
    std.debug.assert(sample == 12);
    std.debug.assert(try literalOverhead("\"\\\\\"") == 3);
    std.debug.assert(try literalOverhead("\"é🙂\"") == 2);
    for ([_][]const u8{ "", "\"", "abc", "\"\\q\"", "\"\\x0\"", "\"\\xgg\"", "\"a\"b\"", "\"\\\"", "\"\t\"" }) |invalid| {
        std.debug.assert(if (literalOverhead(invalid)) |_| false else |err| err == error.InvalidLiteral);
    }

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);
    var answer: usize = 0;
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        if (line.len == 0 and lines.peek() == null) break;
        answer += try literalOverhead(std.mem.trimEnd(u8, line, "\r"));
    }
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{answer});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
