const std = @import("std");
const Key = struct { c: u8, x: i32, y: i32 };
const commands = "A^v<>";
const Table = [128][128]u64;
const inf: u64 = std.math.maxInt(u64) / 4;
fn costs(a: std.mem.Allocator, pad: []const Key, lower: *const Table) !Table {
    var result: Table = std.mem.zeroes(Table);
    const d = try a.alloc(u64, pad.len * 5);
    defer a.free(d);
    const used = try a.alloc(bool, d.len);
    defer a.free(used);
    for (pad, 0..) |source_key, source| {
        @memset(d, inf);
        @memset(used, false);
        d[source * 5] = 0;
        for (0..d.len) |_| {
            var state: usize = 0;
            var best = inf + 1;
            for (d, 0..) |v, i| {
                if (!used[i] and v < best) {
                    best = v;
                    state = i;
                }
            }
            used[state] = true;
            const p = state / 5;
            const last = state % 5;
            for ([_]Key{ .{ .c = '^', .x = 0, .y = -1 }, .{ .c = 'v', .x = 0, .y = 1 }, .{ .c = '<', .x = -1, .y = 0 }, .{ .c = '>', .x = 1, .y = 0 } }) |move| {
                for (pad, 0..) |k, q| {
                    if (k.x == pad[p].x + move.x and k.y == pad[p].y + move.y) {
                        const v = q * 5 + std.mem.indexOfScalar(u8, commands, move.c).?;
                        d[v] = @min(d[v], d[state] + lower[commands[last]][move.c]);
                    }
                }
            }
        }
        for (pad, 0..) |k, target| {
            var best = inf;
            for (commands, 0..) |c, i| {
                best = @min(best, d[target * 5 + i] + lower[c]['A']);
            }
            result[source_key.c][k.c] = best;
        }
    }
    return result;
}
fn makePad(a: std.mem.Allocator, rows: []const []const u8) ![]Key {
    var keys: std.ArrayList(Key) = .empty;
    for (rows, 0..) |row, y| {
        for (row, 0..) |c, x| {
            if (c != ' ') try keys.append(a, .{ .c = c, .x = @intCast(x), .y = @intCast(y) });
        }
    }
    return keys.toOwnedSlice(a);
}
fn solve(a: std.mem.Allocator, text: []const u8, depth: usize) !u64 {
    const dir = try makePad(a, &.{ " ^A", "<v>" });
    defer a.free(dir);
    const num = try makePad(a, &.{ "789", "456", "123", " 0A" });
    defer a.free(num);
    var lower: Table = undefined;
    for (&lower) |*row| {
        @memset(row, 1);
    }
    for (0..depth) |_| {
        lower = try costs(a, dir, &lower);
    }
    const numeric = try costs(a, num, &lower);
    var total: u64 = 0;
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |code| {
        if (code.len < 2 or code[code.len - 1] != 'A') return error.InvalidCode;
        for (code[0 .. code.len - 1]) |c| {
            if (c < '0' or c > '9') return error.InvalidCode;
        }
        const value = try std.fmt.parseInt(u64, code[0 .. code.len - 1], 10);
        var previous: u8 = 'A';
        var n: u64 = 0;
        for (code) |c| {
            n += numeric[previous][c];
            previous = c;
        }
        total += value * n;
    }
    return total;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "029A", 25) == 2379451789590);
    std.debug.assert(try solve(a, "029A\n980A\n179A\n456A\n379A", 25) == 154115708116294);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(text);
    std.debug.print("Zig: {d}\n", .{try solve(a, text, 25)});
}
