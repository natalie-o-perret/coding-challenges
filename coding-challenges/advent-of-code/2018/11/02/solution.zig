const std = @import("std");
const Square = struct { x: usize, y: usize, size: usize };

fn bestSquare(allocator: std.mem.Allocator, serial: i64, maximum: usize) !Square {
    if (serial < 0) return error.InvalidSerial;
    const sat = try allocator.alloc(i32, 301 * 301);
    defer allocator.free(sat);
    @memset(sat, 0);
    for (1..301) |y| {
        for (1..301) |x| {
            const rack: i64 = @intCast(x + 10);
            const power: i32 = @intCast(@mod(@divTrunc((rack * @as(i64, @intCast(y)) + serial) * rack, 100), 10) - 5);
            const i = y * 301 + x;
            sat[i] = power + sat[i - 301] + sat[i - 1] - sat[i - 302];
        }
    }
    var best: i32 = std.math.minInt(i32);
    var answer: Square = undefined;
    const start: usize = if (maximum == 3) 3 else 1;
    for (start..maximum + 1) |size| {
        for (size..301) |y| {
            for (size..301) |x| {
                const i = y * 301 + x;
                const power = sat[i] - sat[i - size * 301] - sat[i - size] + sat[i - size * 302];
                if (power > best) {
                    best = power;
                    answer = .{ .x = x - size + 1, .y = y - size + 1, .size = size };
                }
            }
        }
    }
    return answer;
}
fn solve(allocator: std.mem.Allocator, source: []const u8) !Square {
    return bestSquare(allocator, try std.fmt.parseInt(i64, std.mem.trim(u8, source, " \t\r\n"), 10), 300);
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(std.meta.eql(try solve(a, "18"), Square{ .x = 90, .y = 269, .size = 16 }));
    std.debug.assert(std.meta.eql(try solve(a, "42"), Square{ .x = 232, .y = 251, .size = 12 }));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .limited(1024));
    defer a.free(input);
    const answer = try solve(a, input);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d},{d},{d}\n", .{ answer.x, answer.y, answer.size });
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
