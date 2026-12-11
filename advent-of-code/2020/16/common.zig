const std = @import("std");
const Rule = struct {
    name: []const u8,
    bounds: [4]u64,
    fn accepts(r: Rule, n: u64) bool {
        return (r.bounds[0] <= n and n <= r.bounds[1]) or (r.bounds[2] <= n and n <= r.bounds[3]);
    }
};
fn number(s: []const u8) !u64 {
    if (s.len == 0) return error.InvalidInteger;
    for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidInteger;
    return std.fmt.parseInt(u64, s, 10);
}
fn ticket(a: std.mem.Allocator, s: []const u8, width: usize) ![]u64 {
    const t = try a.alloc(u64, width);
    errdefer a.free(t);
    var fields = std.mem.splitScalar(u8, std.mem.trimEnd(u8, s, "\r"), ',');
    for (t) |*n| n.* = try number(fields.next() orelse return error.WidthMismatch);
    if (fields.next() != null) return error.WidthMismatch;
    return t;
}
fn search(c: []const bool, n: usize, mapping: []usize, used: []bool, done: usize, count: *usize, answer: []usize) void {
    if (count.* > 1) return;
    if (done == n) {
        count.* += 1;
        @memcpy(answer, mapping);
        return;
    }
    var col: usize = 0;
    var best = n + 1;
    for (0..n) |i| {
        if (mapping[i] != n) continue;
        var options: usize = 0;
        for (0..n) |r| {
            if (c[i * n + r] and !used[r]) options += 1;
        }
        if (options < best) {
            col = i;
            best = options;
        }
    }
    for (0..n) |r| {
        if (c[col * n + r] and !used[r]) {
            mapping[col] = r;
            used[r] = true;
            search(c, n, mapping, used, done + 1, count, answer);
            used[r] = false;
            mapping[col] = n;
        }
    }
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part: u8) !u128 {
    const normalized = try std.mem.replaceOwned(u8, a, source, "\r\n", "\n");
    defer a.free(normalized);
    var sections = std.mem.splitSequence(u8, std.mem.trim(u8, normalized, "\r\n"), "\n\n");
    const rules_text = sections.next() orelse return error.InvalidSections;
    const own_text = sections.next() orelse return error.InvalidSections;
    const nearby_text = sections.next() orelse return error.InvalidSections;
    if (sections.next() != null) return error.InvalidSections;
    var rules: std.ArrayList(Rule) = .empty;
    defer rules.deinit(a);
    var lines = std.mem.splitScalar(u8, rules_text, '\n');
    while (lines.next()) |line| {
        const colon = std.mem.indexOf(u8, line, ": ") orelse return error.InvalidRule;
        const name = line[0..colon];
        if (name.len == 0) return error.InvalidRule;
        for (name) |c| if (c != ' ' and !std.ascii.isLower(c)) return error.InvalidRule;
        for (rules.items) |r| if (std.mem.eql(u8, r.name, name)) return error.DuplicateRule;
        var ranges = std.mem.splitSequence(u8, line[colon + 2 ..], " or ");
        var bounds: [4]u64 = undefined;
        for (0..2) |i| {
            const range = ranges.next() orelse return error.InvalidRule;
            var ends = std.mem.splitScalar(u8, range, '-');
            bounds[i * 2] = try number(ends.next() orelse return error.InvalidRule);
            bounds[i * 2 + 1] = try number(ends.next() orelse return error.InvalidRule);
            if (ends.next() != null or bounds[i * 2] > bounds[i * 2 + 1]) return error.InvalidBounds;
        }
        if (ranges.next() != null) return error.InvalidRule;
        try rules.append(a, .{ .name = name, .bounds = bounds });
    }
    const n = rules.items.len;
    var own = std.mem.splitScalar(u8, own_text, '\n');
    if (!std.mem.eql(u8, own.next() orelse "", "your ticket:")) return error.InvalidHeader;
    const mine = try ticket(a, own.next() orelse return error.InvalidTicket, n);
    defer a.free(mine);
    if (own.next() != null) return error.InvalidTicket;
    const candidates = try a.alloc(bool, n * n);
    defer a.free(candidates);
    @memset(candidates, true);
    for (0..n) |col| for (rules.items, 0..) |r, i| {
        if (!r.accepts(mine[col])) candidates[col * n + i] = false;
    };
    var nearby = std.mem.splitScalar(u8, nearby_text, '\n');
    if (!std.mem.eql(u8, nearby.next() orelse "", "nearby tickets:")) return error.InvalidHeader;
    var total: u128 = 0;
    while (nearby.next()) |line| {
        const t = try ticket(a, line, n);
        defer a.free(t);
        var valid = true;
        for (t) |v| {
            var ok = false;
            for (rules.items) |r| {
                if (r.accepts(v)) ok = true;
            }
            if (!ok) {
                valid = false;
                total = try std.math.add(u128, total, v);
            }
        }
        if (valid) {
            for (0..n) |col| for (rules.items, 0..) |r, i| {
                if (!r.accepts(t[col])) candidates[col * n + i] = false;
            };
        }
    }
    if (part == 1) return total;
    const mapping = try a.alloc(usize, n);
    defer a.free(mapping);
    @memset(mapping, n);
    const used = try a.alloc(bool, n);
    defer a.free(used);
    @memset(used, false);
    const answer = try a.alloc(usize, n);
    defer a.free(answer);
    var count: usize = 0;
    search(candidates, n, mapping, used, 0, &count, answer);
    if (count != 1) return error.ImpossibleOrAmbiguous;
    var product: u128 = 1;
    for (answer, 0..) |r, col| if (std.mem.startsWith(u8, rules.items[r].name, "departure")) {
        product = try std.math.mul(u128, product, mine[col]);
    };
    return product;
}
pub fn check(a: std.mem.Allocator) !void {
    const s = "departure class: 0-1 or 4-19\nrow: 0-5 or 8-19\nseat: 0-13 or 16-19\n\nyour ticket:\n11,12,13\n\nnearby tickets:\n3,9,18\n15,1,5\n5,14,9";
    std.debug.assert(try solve(a, s, 1) == 0);
    std.debug.assert(try solve(a, s, 2) == 12);
    std.debug.assert(try solve(a, "class: 1-3 or 5-7\nrow: 6-11 or 33-44\nseat: 13-40 or 45-50\n\nyour ticket:\n7,1,14\n\nnearby tickets:\n7,3,47\n40,4,50\n55,2,20\n38,6,12", 1) == 71);
    std.debug.assert(if (solve(a, "a: 0-9 or 20-30\nb: 0-9 or 20-30\n\nyour ticket:\n1,2\n\nnearby tickets:\n3,4", 2)) |_| false else |err| err == error.ImpossibleOrAmbiguous);
}
