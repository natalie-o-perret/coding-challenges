const std = @import("std");

fn numbers(a: std.mem.Allocator, s: []const u8, delims: []const u8) ![]i128 {
    var out: std.ArrayList(i128) = .empty;
    errdefer out.deinit(a);
    var it = std.mem.tokenizeAny(u8, s, delims);
    while (it.next()) |n| try out.append(a, try std.fmt.parseInt(i64, n, 10));
    return out.toOwnedSlice(a);
}
fn safe(ns: []const i128, skip: ?usize) bool {
    for ([_]i128{ -1, 1 }) |sign| {
        var previous: ?i128 = null;
        var ok = true;
        for (ns, 0..) |n, i| {
            if (skip == i) continue;
            if (previous) |p| {
                const d = (n - p) * sign;
                if (d < 1 or d > 3) {
                    ok = false;
                    break;
                }
            }
            previous = n;
        }
        if (ok) return true;
    }
    return false;
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part2: bool) !i128 {
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    var total: i128 = 0;
    while (lines.next()) |line| {
        const ns = try numbers(a, line, " \t");
        defer a.free(ns);
        var ok = safe(ns, null);
        if (!ok and part2) {
            for (0..ns.len) |i| {
                if (safe(ns, i)) {
                    ok = true;
                    break;
                }
            }
        }
        if (ok) total += 1;
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", false) == 2);
    std.debug.assert(try solve(a, "1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", true) == 5);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
