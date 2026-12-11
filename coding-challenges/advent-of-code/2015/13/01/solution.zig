const std = @import("std");

fn maximum(weights: []const i64, order: []usize, depth: usize) i64 {
    const n = order.len;
    if (depth == n) {
        var score: i64 = 0;
        for (order, 0..) |a, i| {
            const b = order[(i + 1) % n];
            score += weights[a * n + b] + weights[b * n + a];
        }
        return score;
    }
    var best: i64 = std.math.minInt(i64);
    for (depth..n) |i| {
        std.mem.swap(usize, &order[depth], &order[i]);
        best = @max(best, maximum(weights, order, depth + 1));
        std.mem.swap(usize, &order[depth], &order[i]);
    }
    return best;
}

fn validName(name: []const u8) bool {
    if (name.len == 0) return false;
    for (name) |letter| {
        if (!std.ascii.isAlphabetic(letter)) return false;
    }
    return true;
}

fn guestIndex(guests: *std.StringHashMap(usize), name: []const u8) !usize {
    const entry = try guests.getOrPut(name);
    if (!entry.found_existing) entry.value_ptr.* = guests.count() - 1;
    return entry.value_ptr.*;
}

fn solve(parent: std.mem.Allocator, source: []const u8, include_self: bool) !i64 {
    var arena = std.heap.ArenaAllocator.init(parent);
    defer arena.deinit();
    const allocator = arena.allocator();
    var guests = std.StringHashMap(usize).init(allocator);
    const Edge = struct { a: usize, b: usize, value: i64 };
    var edges: std.ArrayList(Edge) = .empty;
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len == 0) continue;
        var words = std.mem.tokenizeAny(u8, line, " \t");
        var fields: [11][]const u8 = undefined;
        for (&fields) |*field| field.* = words.next() orelse return error.InvalidStatement;
        if (words.next() != null or !std.mem.eql(u8, fields[1], "would")) return error.InvalidStatement;
        const middle = [_][]const u8{ "happiness", "units", "by", "sitting", "next", "to" };
        for (middle, 4..) |word, i| {
            if (!std.mem.eql(u8, fields[i], word)) return error.InvalidStatement;
        }
        if (!std.mem.endsWith(u8, fields[10], ".")) return error.InvalidStatement;
        const from = fields[0];
        const to = fields[10][0 .. fields[10].len - 1];
        if (!validName(from) or !validName(to) or std.mem.eql(u8, from, to)) return error.InvalidGuest;
        if (fields[3].len == 0) return error.InvalidAmount;
        for (fields[3]) |digit| {
            if (!std.ascii.isDigit(digit)) return error.InvalidAmount;
        }
        const amount = try std.fmt.parseInt(i64, fields[3], 10);
        const value = if (std.mem.eql(u8, fields[2], "gain")) amount else if (std.mem.eql(u8, fields[2], "lose")) -amount else return error.InvalidSign;
        try edges.append(allocator, .{ .a = try guestIndex(&guests, from), .b = try guestIndex(&guests, to), .value = value });
    }
    const original = guests.count();
    if (original < 2) return error.NotEnoughGuests;
    const n = original + @as(usize, if (include_self) 1 else 0);
    const weights = try allocator.alloc(i64, n * n);
    @memset(weights, 0);
    const seen = try allocator.alloc(bool, original * original);
    @memset(seen, false);
    for (edges.items) |edge| {
        const key = edge.a * original + edge.b;
        if (seen[key]) return error.DuplicateStatement;
        seen[key] = true;
        weights[edge.a * n + edge.b] = edge.value;
    }
    for (0..original) |a| {
        for (0..original) |b| {
            if (a != b and !seen[a * original + b]) return error.MissingStatement;
        }
    }
    const order = try allocator.alloc(usize, n);
    for (order, 0..) |*guest, i| guest.* = i;
    return maximum(weights, order, 1);
}

const sample =
    \\Alice would gain 54 happiness units by sitting next to Bob.
    \\Alice would lose 79 happiness units by sitting next to Carol.
    \\Alice would lose 2 happiness units by sitting next to David.
    \\Bob would gain 83 happiness units by sitting next to Alice.
    \\Bob would lose 7 happiness units by sitting next to Carol.
    \\Bob would lose 63 happiness units by sitting next to David.
    \\Carol would lose 62 happiness units by sitting next to Alice.
    \\Carol would gain 60 happiness units by sitting next to Bob.
    \\Carol would gain 55 happiness units by sitting next to David.
    \\David would gain 46 happiness units by sitting next to Alice.
    \\David would lose 7 happiness units by sitting next to Bob.
    \\David would gain 41 happiness units by sitting next to Carol.
;

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, sample, false) == 330);
    std.debug.assert(try solve(init.gpa, sample, true) == 286);
    var order = [_]usize{ 0, 1, 2 };
    const negative = [_]i64{ 0, -1, -1, -1, 0, -1, -1, -1, 0 };
    std.debug.assert(maximum(&negative, &order, 1) == -6);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(16 * 1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input, false)});
}
