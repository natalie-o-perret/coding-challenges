const std = @import("std");
pub fn solve(_: std.mem.Allocator, source: []const u8, part: u8) !i128 {
    var x: i128 = 0;
    var y: i128 = 0;
    var dx: i128 = if (part == 1) 1 else 10;
    var dy: i128 = if (part == 1) 0 else 1;
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const s = std.mem.trimEnd(u8, raw, "\r");
        if (s.len < 2) return error.InvalidInstruction;
        for (s[1..]) |c| if (!std.ascii.isDigit(c)) return error.InvalidMagnitude;
        const n = try std.fmt.parseInt(i128, s[1..], 10);
        switch (s[0]) {
            'L', 'R' => {
                if (@mod(n, 90) != 0) return error.InvalidRotation;
                const turns = @mod(if (s[0] == 'L') @divTrunc(n, 90) else -@divTrunc(n, 90), 4);
                var i: i128 = 0;
                while (i < turns) : (i += 1) {
                    const old = dx;
                    dx = try std.math.sub(i128, 0, dy);
                    dy = old;
                }
            },
            'F' => {
                x = try std.math.add(i128, x, try std.math.mul(i128, n, dx));
                y = try std.math.add(i128, y, try std.math.mul(i128, n, dy));
            },
            'N', 'S', 'E', 'W' => {
                const amount = if (s[0] == 'S' or s[0] == 'W') -n else n;
                if (part == 1) {
                    if (s[0] == 'E' or s[0] == 'W') x = try std.math.add(i128, x, amount) else y = try std.math.add(i128, y, amount);
                } else {
                    if (s[0] == 'E' or s[0] == 'W') dx = try std.math.add(i128, dx, amount) else dy = try std.math.add(i128, dy, amount);
                }
            },
            else => return error.InvalidOperation,
        }
    }
    return std.math.add(i128, @intCast(@abs(x)), @intCast(@abs(y)));
}
pub fn check(a: std.mem.Allocator) !void {
    const s = "F10\nN3\nF7\nR90\nF11";
    std.debug.assert(try solve(a, s, 1) == 25);
    std.debug.assert(try solve(a, s, 2) == 286);
    std.debug.assert(try solve(a, "L450\nF2", 1) == 2);
}
