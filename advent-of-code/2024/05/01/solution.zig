const std = @import("std");

fn index(ns: []const i128, n: i128) ?usize {
    for (ns, 0..) |v, i| {
        if (v == n) return i;
    }
    return null;
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part2: bool) !i128 {
    var edges: std.ArrayList([2]i128) = .empty;
    defer edges.deinit(a);
    var lines = std.mem.splitScalar(u8, source, '\n');
    var updates = false;
    var total: i128 = 0;
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, "\r \t");
        if (line.len == 0) {
            updates = true;
            continue;
        }
        var parsed: std.ArrayList(i128) = .empty;
        defer parsed.deinit(a);
        var tokens = std.mem.splitScalar(u8, line, if (updates) ',' else '|');
        while (tokens.next()) |n| try parsed.append(a, try std.fmt.parseInt(i64, n, 10));
        const ns = parsed.items;
        if (!updates) {
            if (ns.len != 2) return error.InvalidRule;
            try edges.append(a, .{ ns[0], ns[1] });
            continue;
        }
        if (ns.len % 2 != 1) return error.InvalidUpdate;
        for (ns, 0..) |n, i| {
            if (index(ns, n).? != i) return error.DuplicatePage;
        }
        var valid = true;
        for (edges.items) |e| {
            if (index(ns, e[0])) |i| {
                if (index(ns, e[1])) |j| {
                    if (i >= j) valid = false;
                }
            }
        }
        if (valid and !part2) total += ns[ns.len / 2];
        if (!valid and part2) {
            var pending: std.ArrayList(i128) = .empty;
            defer pending.deinit(a);
            try pending.appendSlice(a, ns);
            var ordered: std.ArrayList(i128) = .empty;
            defer ordered.deinit(a);
            while (pending.items.len > 0) {
                var ready: ?usize = null;
                for (pending.items, 0..) |v, i| {
                    var ok = true;
                    for (edges.items) |e| {
                        if (e[1] == v and index(pending.items, e[0]) != null) {
                            ok = false;
                            break;
                        }
                    }
                    if (ok) {
                        ready = i;
                        break;
                    }
                }
                const i = ready orelse return error.CyclicRules;
                try ordered.append(a, pending.orderedRemove(i));
            }
            total += ordered.items[ns.len / 2];
        }
    }
    if (!updates) return error.MissingUpdates;
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", false) == 2);
    std.debug.assert(try solve(a, "1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", true) == 4);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, false)});
}
