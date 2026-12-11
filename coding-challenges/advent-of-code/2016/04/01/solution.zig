const std = @import("std");
fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}

fn solve(a: std.mem.Allocator, s: []const u8, part: u8) ![]const u8 {
    var total: u64 = 0;
    var found: ?u64 = null;
    var lines = std.mem.splitScalar(u8, trim(s), '\n');
    while (lines.next()) |raw| {
        const line = trim(raw);
        const bracket = std.mem.indexOfScalar(u8, line, '[') orelse return error.InvalidRoom;
        if (line.len != bracket + 7 or line[line.len - 1] != ']') return error.InvalidRoom;
        const dash = std.mem.lastIndexOfScalar(u8, line[0..bracket], '-') orelse return error.InvalidRoom;
        const name = line[0..dash];
        const sector = try number(line[dash + 1 .. bracket]);
        var counts = [_]usize{0} ** 26;
        for (name) |c| {
            if (c == '-') continue;
            if (c < 'a' or c > 'z') return error.InvalidRoom;
            counts[c - 'a'] += 1;
        }
        var expected = [_]u8{0} ** 5;
        for (&expected) |*c| {
            var best: ?usize = null;
            for (counts, 0..) |n, i| {
                if (n > 0 and (best == null or n > counts[best.?])) best = i;
            }
            const b = best orelse break;
            c.* = @as(u8, @intCast(b)) + 'a';
            counts[b] = 0;
        }
        if (!std.mem.eql(u8, &expected, line[bracket + 1 .. bracket + 6])) continue;
        total += sector;
        const decoded = try a.alloc(u8, name.len);
        defer a.free(decoded);
        for (name, 0..) |c, i| {
            decoded[i] = if (c == '-') ' ' else @as(u8, @intCast((c - 'a' + sector % 26) % 26)) + 'a';
        }
        if (std.mem.eql(u8, decoded, "northpole object storage")) found = sector;
    }
    return std.fmt.allocPrint(a, "{d}", .{if (part == 1) total else found orelse return error.MissingRoom});
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "aaaaa-bbb-z-y-x-123[abxyz]\na-b-c-d-e-f-g-h-987[abcde]\nnot-a-real-room-404[oarel]\ntotally-real-room-200[decoy]\nmnqsgonkd-naidbs-rsnqzfd-1[ndsqa]", 1);
    defer a.free(sample);
    const expected = [_][]const u8{ "1515", "1" };
    std.debug.assert(std.mem.eql(u8, sample, expected[1 - 1]));
    const decoy = try solve(a, "aaaaa-1[abcde]", 1);
    defer a.free(decoy);
    std.debug.assert(std.mem.eql(u8, decoy, "0"));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input, 1);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
