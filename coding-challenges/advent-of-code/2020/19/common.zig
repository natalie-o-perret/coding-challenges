const std = @import("std");
const Rule = struct { id: usize, terminal: u8 = 0, branches: []const []const usize = &.{} };
fn number(s: []const u8) !usize {
    if (s.len == 0) return error.MissingNumber;
    for (s) |c| if (!std.ascii.isDigit(c)) return error.InvalidNumber;
    return std.fmt.parseInt(usize, s, 10);
}
fn branches(a: std.mem.Allocator, body: []const u8) ![]const []const usize {
    var result: std.ArrayList([]const usize) = .empty;
    var alternatives = std.mem.splitSequence(u8, body, " | ");
    while (alternatives.next()) |branch| {
        var values: std.ArrayList(usize) = .empty;
        var words = std.mem.tokenizeScalar(u8, branch, ' ');
        while (words.next()) |word| try values.append(a, try number(word));
        if (values.items.len == 0) return error.EmptyRule;
        try result.append(a, try values.toOwnedSlice(a));
    }
    return result.toOwnedSlice(a);
}
pub fn solve(outer: std.mem.Allocator, source: []const u8, part: u8) ![]const u8 {
    var arena = std.heap.ArenaAllocator.init(outer);
    defer arena.deinit();
    const a = arena.allocator();
    const normalized = try std.mem.replaceOwned(u8, a, source, "\r\n", "\n");
    const text = std.mem.trim(u8, normalized, "\n\r ");
    var sections = std.mem.splitSequence(u8, text, "\n\n");
    const definitions = sections.next() orelse return error.MissingRules;
    const messages = sections.next() orelse return error.MissingMessages;
    if (sections.next() != null) return error.ExtraSections;
    var rules: std.ArrayList(Rule) = .empty;
    var ids = std.AutoHashMap(usize, usize).init(a);
    var lines = std.mem.splitScalar(u8, definitions, '\n');
    while (lines.next()) |line| {
        const colon = std.mem.indexOf(u8, line, ": ") orelse return error.InvalidRule;
        const id = try number(line[0..colon]);
        if (ids.contains(id)) return error.DuplicateRule;
        const body = line[colon + 2 ..];
        var rule = Rule{ .id = id };
        if (std.mem.eql(u8, body, "\"a\"") or std.mem.eql(u8, body, "\"b\"")) rule.terminal = body[1] else rule.branches = try branches(a, body);
        try ids.put(id, rules.items.len);
        try rules.append(a, rule);
    }
    if (!ids.contains(0)) return error.MissingRuleZero;
    for (rules.items) |rule| for (rule.branches) |branch| for (branch) |child| {
        if (!ids.contains(child)) return error.UndefinedRule;
    };
    if (part == 2) {
        if (ids.get(8)) |i| rules.items[i].branches = try branches(a, "42 | 42 8");
        if (ids.get(11)) |i| rules.items[i].branches = try branches(a, "42 31 | 42 11 31");
        if (ids.get(8)) |i| rules.items[i].terminal = 0;
        if (ids.get(11)) |i| rules.items[i].terminal = 0;
    }
    for (rules.items) |rule| for (rule.branches) |branch| for (branch) |child| {
        if (!ids.contains(child)) return error.UndefinedRule;
    };
    var answer: usize = 0;
    var inputs = std.mem.splitScalar(u8, messages, '\n');
    while (inputs.next()) |message| {
        if (message.len == 0) return error.EmptyMessage;
        for (message) |c| if (c != 'a' and c != 'b') return error.InvalidMessage;
        var message_arena = std.heap.ArenaAllocator.init(outer);
        defer message_arena.deinit();
        const ma = message_arena.allocator();
        const width = message.len + 1;
        const chart = try ma.alloc(bool, try std.math.mul(usize, rules.items.len, try std.math.mul(usize, width, width)));
        @memset(chart, false);
        const positions = try ma.alloc(bool, width);
        const next = try ma.alloc(bool, width);
        var changed = true;
        while (changed) {
            changed = false;
            for (rules.items, 0..) |rule, ri| {
                for (0..message.len) |start| {
                    const base = (ri * width + start) * width;
                    if (rule.terminal != 0) {
                        if (message[start] == rule.terminal and !chart[base + start + 1]) {
                            chart[base + start + 1] = true;
                            changed = true;
                        }
                    } else for (rule.branches) |branch| {
                        @memset(positions, false);
                        positions[start] = true;
                        for (branch) |child| {
                            @memset(next, false);
                            const ci = ids.get(child).?;
                            for (positions, 0..) |present, p| if (present) {
                                for (0..width) |end| next[end] = next[end] or chart[(ci * width + p) * width + end];
                            };
                            @memcpy(positions, next);
                        }
                        for (positions, 0..) |present, end| if (present and !chart[base + end]) {
                            chart[base + end] = true;
                            changed = true;
                        };
                    }
                }
            }
        }
        if (chart[ids.get(0).? * width * width + message.len]) answer += 1;
    }
    return std.fmt.allocPrint(outer, "{d}", .{answer});
}
pub fn check(a: std.mem.Allocator) !void {
    std.debug.assert(std.mem.eql(u8, try solve(a, "0: 1\n1: 1 2 | 2\n2: \"a\"\n\na\naa\naaa\nb", 1), "3"));
    const text = "0: 8 11\n8: 42\n11: 42 31\n42: \"a\"\n31: \"b\"\n\naab\naaab\naaaabb\nab";
    std.debug.assert(std.mem.eql(u8, try solve(a, text, 1), "1"));
    std.debug.assert(std.mem.eql(u8, try solve(a, text, 2), "3"));
}
