const std = @import("std");

fn solve(source: []const u8) !i128 {
    var tokens = std.mem.tokenizeAny(u8, source, " \t\r\n");
    var total: i128 = 0;
    var count: usize = 0;
    while (tokens.next()) |token| {
        total = try std.math.add(i128, total, try std.fmt.parseInt(i128, token, 10));
        count += 1;
    }
    if (count == 0) return error.EmptyInput;
    return total;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve("+1\n-2\n+3\n+1") == 3);
    std.debug.assert(try solve("-4\n+4") == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(input)});
}
