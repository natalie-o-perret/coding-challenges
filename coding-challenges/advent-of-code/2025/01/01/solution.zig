const std = @import("std");

fn password(source: []const u8, clicks: bool) !i64 {
    var position: i64 = 50;
    var total: i64 = 0;
    const text = std.mem.trimEnd(u8, source, "\r\n");
    if (text.len == 0) return 0;
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len < 2 or (line[0] != 'L' and line[0] != 'R')) return error.InvalidRotation;
        for (line[1..]) |c| if (!std.ascii.isDigit(c)) return error.InvalidDistance;
        const distance = try std.fmt.parseInt(i64, line[1..], 10);
        const remainder = @mod(distance, 100);
        const extra = if (line[0] == 'R') position + remainder >= 100 else position > 0 and remainder >= position;
        const crossings = @divTrunc(distance, 100) + @as(i64, @intFromBool(extra));
        position = @mod(position + (if (line[0] == 'R') remainder else -remainder) + 100, 100);
        total = try std.math.add(i64, total, if (clicks) crossings else @intFromBool(position == 0));
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const example = "L50\nL100\nR200\nL0\nR1\nL101\nR1000";
    std.debug.assert(try password(example, false) == 6);
    std.debug.assert(try password(example, true) == 16);
    std.debug.assert(try password("L50\nL0\nR0\nL1\nR1", true) == 2);
    std.debug.assert(try password("R1050", true) == 11);
    std.debug.assert(try password("L1050", true) == 11);
    std.debug.assert(try password("", true) == 0);
    try std.testing.expectError(error.InvalidRotation, password("X12", true));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try password(input, false)});
}
