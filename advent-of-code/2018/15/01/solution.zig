const std = @import("std");
const Unit = struct { pos: usize, kind: u8, hp: i64 = 200 };
const Map = struct { width: usize, grid: []u8, units: []Unit };

fn parse(a: std.mem.Allocator, source: []const u8) !Map {
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    var grid: std.ArrayList(u8) = .empty;
    var units: std.ArrayList(Unit) = .empty;
    var width: usize = 0;
    var height: usize = 0;
    while (lines.next()) |raw| {
        const row = std.mem.trimEnd(u8, raw, "\r");
        if (height == 0) width = row.len;
        if (width < 3 or row.len != width) return error.InvalidMap;
        for (row, 0..) |c, x| {
            if (std.mem.indexOfScalar(u8, "#.EG", c) == null) return error.InvalidMap;
            if ((height == 0 or x == 0 or x == width - 1) and c != '#') return error.MapMustBeEnclosed;
            if (c == 'E' or c == 'G') try units.append(a, .{ .pos = grid.items.len + x, .kind = c });
        }
        try grid.appendSlice(a, row);
        height += 1;
    }
    if (height < 3 or units.items.len == 0) return error.InvalidMap;
    for (grid.items[grid.items.len - width ..]) |c| if (c != '#') return error.MapMustBeEnclosed;
    return .{ .width = width, .grid = try grid.toOwnedSlice(a), .units = try units.toOwnedSlice(a) };
}

fn neighbours(p: usize, w: usize) [4]usize {
    return .{ p - w, p - 1, p + 1, p + w };
}

fn adjacent(p: usize, q: usize, w: usize) bool {
    for (neighbours(p, w)) |n| if (n == q) return true;
    return false;
}

fn battle(allocator: std.mem.Allocator, source: []const u8, power: i64, protect: bool) !?i64 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const map = try parse(a, source);
    const units = map.units;
    const order = try a.alloc(usize, units.len);
    const occupied = try a.alloc(bool, map.grid.len);
    const targets = try a.alloc(bool, map.grid.len);
    const distance = try a.alloc(i64, map.grid.len);
    const first = try a.alloc(usize, map.grid.len);
    const queue = try a.alloc(usize, map.grid.len);
    const state = try a.alloc(i64, 2 * units.len);
    var seen = std.StringHashMap(void).init(a);
    var rounds: i64 = 0;
    while (true) : (rounds += 1) {
        for (units, 0..) |u, i| {
            state[2 * i] = @intCast(u.pos);
            state[2 * i + 1] = u.hp;
            order[i] = i;
        }
        const bytes = std.mem.sliceAsBytes(state);
        if (seen.contains(bytes)) return null;
        try seen.put(try a.dupe(u8, bytes), {});
        std.mem.sort(usize, order, units, struct {
            fn less(us: []Unit, i: usize, j: usize) bool {
                return us[i].pos < us[j].pos;
            }
        }.less);
        for (order) |i| {
            if (units[i].hp <= 0) continue;
            var has_enemy = false;
            var near = false;
            for (units) |u| {
                if (u.hp > 0 and u.kind != units[i].kind) {
                    has_enemy = true;
                    near = near or adjacent(units[i].pos, u.pos, map.width);
                }
            }
            if (!has_enemy) {
                var total: i64 = 0;
                for (units) |u| total += @max(0, u.hp);
                return rounds * total;
            }
            if (!near) {
                @memset(occupied, false);
                @memset(targets, false);
                @memset(distance, -1);
                for (units, 0..) |u, j| if (j != i and u.hp > 0) {
                    occupied[u.pos] = true;
                };
                for (units) |u| {
                    if (u.hp > 0 and u.kind != units[i].kind) {
                        for (neighbours(u.pos, map.width)) |n| {
                            if (map.grid[n] != '#' and !occupied[n]) targets[n] = true;
                        }
                    }
                }
                var head: usize = 0;
                var tail: usize = 1;
                queue[0] = units[i].pos;
                distance[units[i].pos] = 0;
                while (head < tail) : (head += 1) {
                    const p = queue[head];
                    for (neighbours(p, map.width)) |n| {
                        if (map.grid[n] != '#' and !occupied[n] and distance[n] < 0) {
                            distance[n] = distance[p] + 1;
                            first[n] = if (distance[p] == 0) n else first[p];
                            queue[tail] = n;
                            tail += 1;
                        }
                    }
                }
                var target: ?usize = null;
                for (targets, 0..) |t, p| {
                    if (t and distance[p] >= 0) {
                        if (target == null or distance[p] < distance[target.?]) target = p;
                    }
                }
                if (target) |p| units[i].pos = first[p];
            }
            var victim: ?usize = null;
            for (units, 0..) |u, j| {
                if (u.hp > 0 and u.kind != units[i].kind and adjacent(units[i].pos, u.pos, map.width)) {
                    if (victim == null or u.hp < units[victim.?].hp or (u.hp == units[victim.?].hp and u.pos < units[victim.?].pos)) victim = j;
                }
            }
            if (victim) |j| {
                units[j].hp -= if (units[i].kind == 'E') power else 3;
                if (protect and units[j].kind == 'E' and units[j].hp <= 0) return null;
            }
        }
    }
}

fn solve(a: std.mem.Allocator, source: []const u8, part2: bool) !i64 {
    if (!part2) return try battle(a, source, 3, false) orelse error.Stalemate;
    if (std.mem.indexOfScalar(u8, source, 'E') == null) return error.NoElves;
    // Above 200 every elf attack already kills in one hit.
    var power: i64 = 3;
    while (power <= 200) : (power += 1) {
        if (try battle(a, source, power, true)) |answer| return answer;
    }
    return error.NoCasualtyFreeElfVictory;
}

pub fn main(init: std.process.Init) !void {
    const sample = "#######\n#.G...#\n#...EG#\n#.#.#G#\n#..G#E#\n#.....#\n#######";
    std.debug.assert(try solve(init.gpa, sample, false) == 27730);
    std.debug.assert(try solve(init.gpa, sample, true) == 4988);
    std.debug.assert(try solve(init.gpa, "#####\n#EG.#\n#####", false) == 134);
    std.debug.assert(try solve(init.gpa, "#####\n#EG.#\n#####", true) == 134);
    std.debug.assert(try battle(init.gpa, "#####\n#E#G#\n#####", 3, false) == null);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try solve(init.gpa, source, false)});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
