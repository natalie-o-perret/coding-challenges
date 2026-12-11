const std = @import("std");
fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}

const md5 = @import("year").md5;
fn password(a: std.mem.Allocator, door: []const u8, part: u8, zeros: usize, size: usize) ![]const u8 {
    const out = try a.alloc(u8, size);
    @memset(out, 0);
    var filled: usize = 0;
    var index: u64 = 0;
    const buffer = try a.alloc(u8, door.len + 20);
    defer a.free(buffer);
    while (filled < size) : (index += 1) {
        const candidate = try std.fmt.bufPrint(buffer, "{s}{d}", .{ door, index });
        const h = md5.hex(candidate);
        var valid = true;
        for (h[0..zeros]) |c| {
            if (c != '0') valid = false;
        }
        if (!valid) continue;
        if (part == 1) {
            out[filled] = h[zeros];
            filled += 1;
        } else if (h[zeros] >= '0' and h[zeros] <= '9') {
            const p: usize = h[zeros] - '0';
            if (p < size and out[p] == 0) {
                out[p] = h[zeros + 1];
                filled += 1;
            }
        }
    }
    return out;
}

fn solve(a: std.mem.Allocator, s: []const u8, part: u8) ![]const u8 {
    const door = trim(s);
    if (door.len == 0) return error.InvalidDoor;
    for (door) |c| {
        if (std.ascii.isWhitespace(c)) return error.InvalidDoor;
    }
    return password(a, door, part, 5, 8);
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const t1 = try password(a, "abc", 1, 1, 2);
    defer a.free(t1);
    const t2 = try password(a, "abc", 2, 1, 2);
    defer a.free(t2);
    std.debug.assert(std.mem.eql(u8, t1, "89") and std.mem.eql(u8, t2, "30"));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input, 2);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
