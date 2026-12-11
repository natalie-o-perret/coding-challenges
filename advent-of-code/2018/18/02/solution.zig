const std = @import("std");
fn solve(gpa: std.mem.Allocator, source: []const u8, minutes: usize) !usize {
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    const a = arena.allocator();
    var rows: std.ArrayList([]const u8) = .empty;
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |r| try rows.append(a, std.mem.trimEnd(u8, r, "\r"));
    const w = rows.items[0].len;
    const h = rows.items.len;
    if (w == 0) return error.InvalidGrid;
    var state = try a.alloc(u8, w * h);
    for (rows.items, 0..) |r, y| {
        if (r.len != w) return error.InvalidGrid;
        for (r, 0..) |c, x| {
            if (std.mem.indexOfScalar(u8, ".|#", c) == null) return error.InvalidGrid;
            state[y * w + x] = c;
        }
    }
    var seen = std.StringHashMap(usize).init(a);
    var t: usize = 0;
    while (t < minutes) {
        if (seen.get(state)) |old| {
            const period = t - old;
            const skip = (minutes - t) / period;
            if (skip > 0) {
                t += skip * period;
                continue;
            }
        }
        try seen.put(state, t);
        const next = try a.dupe(u8, state);
        for (0..h) |y| {
            for (0..w) |x| {
                var trees: usize = 0;
                var yards: usize = 0;
                for (y - @intFromBool(y > 0)..@min(h, y + 2)) |ny| {
                    for (x - @intFromBool(x > 0)..@min(w, x + 2)) |nx| {
                        if (nx != x or ny != y) {
                            trees += @intFromBool(state[ny * w + nx] == '|');
                            yards += @intFromBool(state[ny * w + nx] == '#');
                        }
                    }
                }
                const c = state[y * w + x];
                next[y * w + x] = if (c == '.' and trees >= 3) '|' else if (c == '|' and yards >= 3) '#' else if (c == '#' and (trees == 0 or yards == 0)) '.' else c;
            }
        }
        state = next;
        t += 1;
    }
    return std.mem.count(u8, state, "|") * std.mem.count(u8, state, "#");
}
pub fn main(init: std.process.Init) !void {
    const sample = ".#.#...|#.\n.....#|##|\n.|..|...#.\n..|#.....#\n#.#|||#|#|\n...#.||...\n.|....|...\n||...#|.#|\n|.||||..|.\n...#.|..|.";
    const cycle = "#....|..|.|.\n..|.#.#||...\n..#|.|..|#|#\n#..##|||.#|.\n...|#|||#...\n|||#||##|#..\n#....|.||###\n|||||||##.#|\n.#|.|.#.|###\n.|.|.#.|#...\n....|.||..||\n.|##.#||.|||";
    std.debug.assert(try solve(init.gpa, sample, 10) == 1147);
    std.debug.assert(try solve(init.gpa, cycle, 10) == 160);
    std.debug.assert(try solve(init.gpa, cycle, 1000000000) == 360);
    std.debug.assert(try solve(init.gpa, ".|\n#.", 1000000000) == 0);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, source, 1000000000)});
}
