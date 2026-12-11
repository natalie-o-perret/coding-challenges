const std = @import("std");
const knot = @import("year").knot;

fn regionCount(cells: *[16384]bool) usize {
    var pending: [16384]usize = undefined;
    var groups: usize = 0;
    for (0..16384) |first| {
        if (!cells[first]) continue;
        groups += 1;
        pending[0] = first;
        cells[first] = false;
        var length: usize = 1;
        while (length > 0) {
            length -= 1;
            const n = pending[length];
            const neighbours = [_]?usize{
                if (n >= 128) n - 128 else null,
                if (n < 16256) n + 128 else null,
                if (n % 128 > 0) n - 1 else null,
                if (n % 128 < 127) n + 1 else null,
            };
            for (neighbours) |other| {
                if (other) |m| {
                    if (cells[m]) {
                        cells[m] = false;
                        pending[length] = m;
                        length += 1;
                    }
                }
            }
        }
    }
    return groups;
}

fn solve(allocator: std.mem.Allocator, source: []const u8, part: u8) !usize {
    const key = std.mem.trimEnd(u8, source, "\r\n");
    if (key.len == 0 or std.mem.indexOfAny(u8, key, "\r\n") != null) return error.InvalidKey;
    var cells = [_]bool{false} ** 16384;
    var used: usize = 0;
    for (0..128) |y| {
        const row = try std.fmt.allocPrint(allocator, "{s}-{d}", .{ key, y });
        defer allocator.free(row);
        const hash = try knot.hash(allocator, row);
        for (hash, 0..) |byte, i| {
            for (0..8) |bit| {
                if (byte & (@as(u8, 128) >> @as(u3, @intCast(bit))) != 0) {
                    cells[y * 128 + i * 8 + bit] = true;
                    used += 1;
                }
            }
        }
    }
    return if (part == 1) used else regionCount(&cells);
}
pub fn main(init: std.process.Init) !void {
    var cells = [_]bool{false} ** 16384;
    for ([_]usize{ 0, 1, 129, 258 }) |n| cells[n] = true;
    std.debug.assert(regionCount(&cells) == 2);
    cells[127] = true;
    cells[128] = true;
    std.debug.assert(regionCount(&cells) == 2);
    std.debug.assert(try solve(init.gpa, "flqrgnkx", 2) == 1242);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, source, 2)});
}
