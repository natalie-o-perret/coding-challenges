const std = @import("std");

fn power(p: []const usize, index: usize, rounds: usize) usize {
    var length: usize = 1;
    var node = p[index];
    while (node != index) {
        length += 1;
        node = p[node];
    }
    node = index;
    for (0..rounds % length) |_| node = p[node];
    return node;
}
fn dance(allocator: std.mem.Allocator, source: []const u8, size: usize, rounds: usize) ![]u8 {
    if (size == 0 or size > 26) return error.InvalidSize;
    var positions: [26]usize = undefined;
    var labels: [26]usize = undefined;
    for (0..size) |i| {
        positions[i] = i;
        labels[i] = i;
    }
    var moves = std.mem.splitScalar(u8, std.mem.trim(u8, source, " \r\n\t"), ',');
    while (moves.next()) |m| {
        if (m.len < 2) return error.InvalidMove;
        switch (m[0]) {
            's' => {
                const shift = (try std.fmt.parseInt(usize, m[1..], 10)) % size;
                const copy = positions;
                for (0..size) |i| positions[(i + shift) % size] = copy[i];
            },
            'x' => {
                var args = std.mem.splitScalar(u8, m[1..], '/');
                const a = try std.fmt.parseInt(usize, args.next().?, 10);
                const b = try std.fmt.parseInt(usize, args.next() orelse return error.InvalidMove, 10);
                if (a >= size or b >= size or args.next() != null) return error.InvalidMove;
                std.mem.swap(usize, &positions[a], &positions[b]);
            },
            'p' => {
                if (m.len != 4 or m[2] != '/' or m[1] < 'a' or m[3] < 'a') return error.InvalidMove;
                const a = m[1] - 'a';
                const b = m[3] - 'a';
                if (a >= size or b >= size) return error.InvalidMove;
                for (labels[0..size]) |*n| {
                    if (n.* == a) {
                        n.* = b;
                    } else if (n.* == b) {
                        n.* = a;
                    }
                }
            },
            else => return error.InvalidMove,
        }
    }
    const result = try allocator.alloc(u8, size);
    for (result, 0..) |*c, i| c.* = 'a' + @as(u8, @intCast(power(labels[0..size], power(positions[0..size], i, rounds), rounds)));
    return result;
}
fn solve(allocator: std.mem.Allocator, source: []const u8, part: u8) ![]u8 {
    return dance(allocator, source, 16, if (part == 1) 1 else 1000000000);
}
pub fn main(init: std.process.Init) !void {
    for ([_]usize{ 1, 2, 1000000000 }, [_][]const u8{ "baedc", "ceadb", "abcde" }) |rounds, expected| {
        const answer = try dance(init.gpa, "s1,x3/4,pe/b", 5, rounds);
        defer init.gpa.free(answer);
        std.debug.assert(std.mem.eql(u8, answer, expected));
    }
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    const answer = try solve(init.gpa, source, 1);
    defer init.gpa.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
