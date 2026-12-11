const std = @import("std");
fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}

fn solve(a: std.mem.Allocator, s: []const u8, part: u8) ![]const u8 {
    var count: usize = 0;
    var lines = std.mem.splitScalar(u8, trim(s), '\n');
    while (lines.next()) |raw| {
        const line = trim(raw);
        var outside = false;
        var inside = false;
        var in_bracket = false;
        var start: usize = 0;
        var abas = [_]bool{false} ** 676;
        var babs = [_]bool{false} ** 676;
        for (0..line.len + 1) |i| {
            if (i < line.len and line[i] != '[' and line[i] != ']') {
                if (line[i] < 'a' or line[i] > 'z') return error.InvalidAddress;
                continue;
            }
            if (i == start) return error.InvalidAddress;
            const c = line[start..i];
            if (c.len >= 4) {
                for (0..c.len - 3) |j| {
                    if (c[j] == c[j + 3] and c[j + 1] == c[j + 2] and c[j] != c[j + 1]) {
                        if (in_bracket) inside = true else outside = true;
                    }
                }
            }
            if (c.len >= 3) {
                for (0..c.len - 2) |j| {
                    if (c[j] == c[j + 2] and c[j] != c[j + 1]) {
                        if (in_bracket) babs[@as(usize, c[j + 1] - 'a') * 26 + c[j] - 'a'] = true else abas[@as(usize, c[j] - 'a') * 26 + c[j + 1] - 'a'] = true;
                    }
                }
            }
            if (i < line.len) {
                if (line[i] != (if (in_bracket) @as(u8, ']') else '[')) return error.InvalidAddress;
                in_bracket = !in_bracket;
                start = i + 1;
            }
        }
        if (in_bracket) return error.InvalidAddress;
        var ssl = false;
        for (abas, babs) |aa, bb| {
            if (aa and bb) ssl = true;
        }
        if (if (part == 1) outside and !inside else ssl) count += 1;
    }
    return std.fmt.allocPrint(a, "{d}", .{count});
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "abba[mnop]qrst\nabcd[bddb]xyyx\naaaa[qwer]tyui\nioxxoj[asdfgh]zxcvbn\naba[bab]xyz\nxyx[xyx]xyx\naaa[kek]eke\nzazbz[bzb]cdb", 2);
    defer a.free(sample);
    const expected = [_][]const u8{ "2", "3" };
    std.debug.assert(std.mem.eql(u8, sample, expected[2 - 1]));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input, 2);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
