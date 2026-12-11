const std = @import("std");
fn trim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}

fn display(a: std.mem.Allocator, s: []const u8, w: usize, h: usize) ![]bool {
    const p = try a.alloc(bool, w * h);
    @memset(p, false);
    var lines = std.mem.splitScalar(u8, trim(s), '\n');
    while (lines.next()) |raw| {
        const l = trim(raw);
        if (std.mem.startsWith(u8, l, "rect ")) {
            var n = std.mem.splitScalar(u8, l[5..], 'x');
            const x = try number(n.next() orelse return error.InvalidRect);
            const y = try number(n.next() orelse return error.InvalidRect);
            if (n.next() != null or x > w or y > h) return error.InvalidRect;
            for (0..y) |yy| {
                for (0..x) |xx| {
                    p[yy * w + xx] = true;
                }
            }
        } else {
            var words = std.mem.tokenizeScalar(u8, l, ' ');
            if (!std.mem.eql(u8, words.next() orelse "", "rotate")) return error.InvalidInstruction;
            const axis = words.next() orelse return error.InvalidInstruction;
            const arg = words.next() orelse return error.InvalidInstruction;
            if (arg.len < 3 or arg[1] != '=') return error.InvalidInstruction;
            const pos = try number(arg[2..]);
            if (!std.mem.eql(u8, words.next() orelse "", "by")) return error.InvalidInstruction;
            const shift = try number(words.next() orelse return error.InvalidInstruction);
            if (words.next() != null) return error.InvalidInstruction;
            const old = try a.dupe(bool, p);
            defer a.free(old);
            if (std.mem.eql(u8, axis, "row") and arg[0] == 'y') {
                if (pos >= h) return error.InvalidRow;
                for (0..w) |x| {
                    p[pos * w + (x + shift % w) % w] = old[pos * w + x];
                }
            } else if (std.mem.eql(u8, axis, "column") and arg[0] == 'x') {
                if (pos >= w) return error.InvalidColumn;
                for (0..h) |y| {
                    p[((y + shift % h) % h) * w + pos] = old[y * w + pos];
                }
            } else return error.InvalidInstruction;
        }
    }
    return p;
}

fn solve(a: std.mem.Allocator, s: []const u8, part: u8) ![]const u8 {
    const p = try display(a, s, 50, 6);
    defer a.free(p);
    if (part == 1) {
        var n: usize = 0;
        for (p) |b| {
            if (b) n += 1;
        }
        return std.fmt.allocPrint(a, "{d}", .{n});
    }
    const out = try a.alloc(u8, 305);
    var i: usize = 0;
    for (0..6) |y| {
        if (y > 0) {
            out[i] = '\n';
            i += 1;
        }
        for (0..50) |x| {
            out[i] = if (p[y * 50 + x]) '#' else '.';
            i += 1;
        }
    }
    return out;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1", 2);
    defer a.free(sample);
    const expected = [_][]const u8{ "6", "....#.#...........................................\n#.#...............................................\n.#................................................\n.#................................................\n..................................................\n.................................................." };
    std.debug.assert(std.mem.eql(u8, sample, expected[2 - 1]));
    const small = try display(a, "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1", 7, 3);
    defer a.free(small);
    const expected_small = [_][]const u8{ ".#..#.#", "#.#....", ".#....." };
    for (expected_small, 0..) |row, y| {
        for (row, 0..) |c, x| {
            std.debug.assert(small[y * 7 + x] == (c == '#'));
        }
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    const answer = try solve(a, input, 2);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
