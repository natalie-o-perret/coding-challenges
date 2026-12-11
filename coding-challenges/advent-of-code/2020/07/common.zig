const std = @import("std");
const Rules = std.StringHashMap([]const u8);
fn colour(s: []const u8) bool {
    const space = std.mem.indexOfScalar(u8, s, ' ') orelse return false;
    if (space == 0 or space + 1 == s.len) return false;
    for (s, 0..) |c, i| if (i != space and !std.ascii.isLower(c)) return false;
    return true;
}
const Visitor = struct {
    rules: *const Rules,
    memo: std.StringHashMap(i64),
    active: std.StringHashMap(void),
    part: usize,
    fn visit(self: *Visitor, name: []const u8) anyerror!i64 {
        if (self.memo.get(name)) |v| return v;
        if (self.active.contains(name)) return error.CyclicRules;
        const contents = self.rules.get(name) orelse return error.UndefinedColour;
        try self.active.put(name, {});
        var total: i64 = 0;
        if (!std.mem.eql(u8, contents, "no other bags")) {
            var items = std.mem.splitSequence(u8, contents, ", ");
            while (items.next()) |item| {
                const space = std.mem.indexOfScalar(u8, item, ' ') orelse return error.InvalidBag;
                const digits = item[0..space];
                if (digits.len == 0) return error.InvalidBag;
                for (digits) |c| if (!std.ascii.isDigit(c)) return error.InvalidBag;
                const n = try std.fmt.parseInt(i64, digits, 10);
                const suffix: usize = if (std.mem.endsWith(u8, item, " bags")) 5 else if (std.mem.endsWith(u8, item, " bag")) 4 else return error.InvalidBag;
                if (item.len <= space + 1 + suffix) return error.InvalidBag;
                const child = item[space + 1 .. item.len - suffix];
                if (n <= 0 or !colour(child)) return error.InvalidBag;
                const v = try self.visit(child);
                if (self.part == 2) total = try std.math.add(i64, total, try std.math.mul(i64, n, try std.math.add(i64, 1, v))) else if (std.mem.eql(u8, child, "shiny gold") or v != 0) {
                    total = 1;
                }
            }
        }
        _ = self.active.remove(name);
        try self.memo.put(name, total);
        return total;
    }
};
pub fn solve(a: std.mem.Allocator, source: []const u8, part: usize) !i64 {
    var rules = Rules.init(a);
    defer rules.deinit();
    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        const split = std.mem.indexOf(u8, line, " bags contain ") orelse return error.InvalidRule;
        if (!std.mem.endsWith(u8, line, ".") or !colour(line[0..split])) return error.InvalidRule;
        const name = line[0..split];
        if (rules.contains(name)) return error.DuplicateRule;
        try rules.put(name, line[split + 14 .. line.len - 1]);
    }
    if (!rules.contains("shiny gold")) return error.MissingTarget;
    var visitor = Visitor{ .rules = &rules, .memo = std.StringHashMap(i64).init(a), .active = std.StringHashMap(void).init(a), .part = part };
    defer visitor.memo.deinit();
    defer visitor.active.deinit();
    var keys = rules.keyIterator();
    var total: i64 = 0;
    while (keys.next()) |key| {
        const v = try visitor.visit(key.*);
        if (part == 1 and !std.mem.eql(u8, key.*, "shiny gold")) total += v;
    }
    return if (part == 2) visitor.memo.get("shiny gold").? else total;
}
