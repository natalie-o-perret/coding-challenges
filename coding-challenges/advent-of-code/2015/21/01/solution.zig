const std = @import("std");

fn wins(hp: i64, damage: i64, armour: i64, boss: [3]i64) bool {
    const hit = @max(1, damage - boss[2]);
    const boss_hit = @max(1, boss[1] - armour);
    return @divTrunc(boss[0] + hit - 1, hit) <= @divTrunc(hp + boss_hit - 1, boss_hit);
}

fn solve(source: []const u8, losing: bool) !i64 {
    var boss: [3]i64 = .{ -1, -1, -1 };
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        const colon = std.mem.indexOfScalar(u8, line, ':') orelse return error.InvalidStat;
        const key = std.mem.trim(u8, line[0..colon], &std.ascii.whitespace);
        const value = try std.fmt.parseInt(i64, std.mem.trim(u8, line[colon + 1 ..], &std.ascii.whitespace), 10);
        const index: usize = if (std.mem.eql(u8, key, "Hit Points")) 0 else if (std.mem.eql(u8, key, "Damage")) 1 else if (std.mem.eql(u8, key, "Armor")) 2 else return error.InvalidStat;
        boss[index] = value;
    }
    if (boss[0] <= 0 or boss[1] < 0 or boss[2] < 0) return error.InvalidBoss;
    const weapons = [_][3]i64{ .{ 8, 4, 0 }, .{ 10, 5, 0 }, .{ 25, 6, 0 }, .{ 40, 7, 0 }, .{ 74, 8, 0 } };
    const suits = [_][3]i64{ .{ 0, 0, 0 }, .{ 13, 0, 1 }, .{ 31, 0, 2 }, .{ 53, 0, 3 }, .{ 75, 0, 4 }, .{ 102, 0, 5 } };
    const rings = [_][3]i64{ .{ 0, 0, 0 }, .{ 25, 1, 0 }, .{ 50, 2, 0 }, .{ 100, 3, 0 }, .{ 20, 0, 1 }, .{ 40, 0, 2 }, .{ 80, 0, 3 } };
    var best: ?i64 = null;
    for (weapons) |w| {
        for (suits) |a| {
            for (rings, 0..) |r, i| {
                var j: usize = if (i == 0) 0 else i + 1;
                while (j < rings.len) : (j += 1) {
                    const s = rings[j];
                    if (wins(100, w[1] + a[1] + r[1] + s[1], w[2] + a[2] + r[2] + s[2], boss) != losing) {
                        const cost = w[0] + a[0] + r[0] + s[0];
                        if (best == null or (losing and cost > best.?) or (!losing and cost < best.?)) best = cost;
                    }
                }
            }
        }
    }
    return best orelse error.NoLoadout;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(wins(8, 5, 5, .{ 12, 7, 2 }));
    std.debug.assert(wins(100, 1, 100, .{ 100, 1, 100 }));
    std.debug.assert(!wins(100, 1, 100, .{ 101, 1, 100 }));
    std.debug.assert(try solve("Hit Points: 104\nDamage: 8\nArmor: 1\n", false) == 78);
    std.debug.assert(try solve("Hit Points: 104\nDamage: 8\nArmor: 1\n", true) == 148);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(input, false)});
}
