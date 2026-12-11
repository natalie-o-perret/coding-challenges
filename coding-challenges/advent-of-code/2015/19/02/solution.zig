const std = @import("std");
const Rule = struct { left: []const u8, right: []const u8 };
const Input = struct { rules: []const Rule, target: []const u8 };
const TokenRule = struct { left: []const u16, right: []const u16 };
const Cell = std.AutoHashMap(usize, usize);
const Binary = struct { parent: usize, sibling: usize, weight: usize };

fn valid(text: []const u8) bool {
    if (text.len == 0) return false;
    for (text) |c| if (!std.ascii.isAlphanumeric(c)) return false;
    return true;
}

fn parse(a: std.mem.Allocator, source: []const u8) !Input {
    const text = try std.mem.replaceOwned(u8, a, std.mem.trim(u8, source, &std.ascii.whitespace), "\r\n", "\n");
    var sections = std.mem.splitSequence(u8, text, "\n\n");
    const rule_text = sections.next() orelse return error.InvalidInput;
    const target = sections.next() orelse return error.InvalidInput;
    if (sections.next() != null or !valid(target)) return error.InvalidMolecule;
    var rules: std.ArrayList(Rule) = .empty;
    var lines = std.mem.splitScalar(u8, rule_text, '\n');
    while (lines.next()) |line| {
        var sides = std.mem.splitSequence(u8, line, " => ");
        const left = sides.next() orelse return error.InvalidRule;
        const right = sides.next() orelse return error.InvalidRule;
        if (sides.next() != null or !valid(left) or !valid(right)) return error.InvalidRule;
        try rules.append(a, .{ .left = left, .right = right });
    }
    return .{ .rules = try rules.toOwnedSlice(a), .target = target };
}

fn atoms(a: std.mem.Allocator, text: []const u8) !?[]const u16 {
    var tokens: std.ArrayList(u16) = .empty;
    var i: usize = 0;
    while (i < text.len) {
        if (text[i] == 'e') {
            try tokens.append(a, 0);
            i += 1;
            continue;
        }
        if (!std.ascii.isUpper(text[i])) return null;
        var token: u16 = @as(u16, text[i] - 'A') * 27 + 1;
        i += 1;
        if (i < text.len and std.ascii.isLower(text[i])) {
            token += @as(u16, text[i] - 'a') + 1;
            i += 1;
        }
        try tokens.append(a, token);
    }
    return try tokens.toOwnedSlice(a);
}

fn atomText(token: u16, buffer: *[2]u8) []const u8 {
    if (token == 0) return "e";
    buffer[0] = @as(u8, @intCast((token - 1) / 27)) + 'A';
    const lower = (token - 1) % 27;
    if (lower == 0) return buffer[0..1];
    buffer[1] = @as(u8, @intCast(lower - 1)) + 'a';
    return buffer;
}

const State = struct { word: []const u8, cost: usize, priority: usize };
fn order(_: void, a: State, b: State) std.math.Order {
    return std.math.order(a.priority, b.priority);
}
fn heuristic(length: usize, shrink: usize) usize {
    return (length - 1 + shrink - 1) / shrink;
}

fn reverseSearch(a: std.mem.Allocator, rules: []const Rule, target: []const u8) !?usize {
    var shrink: usize = 1;
    for (rules) |rule| {
        if (rule.right.len < rule.left.len) return error.RawSearchRequiresNonshrinkingRules;
        shrink = @max(shrink, rule.right.len - rule.left.len);
    }
    var queue = std.PriorityQueue(State, void, order).initContext({});
    try queue.push(a, .{ .word = target, .cost = 0, .priority = heuristic(target.len, shrink) });
    var best = std.StringHashMap(usize).init(a);
    try best.put(target, 0);
    while (queue.pop()) |state| {
        if (best.get(state.word).? != state.cost) continue;
        if (std.mem.eql(u8, state.word, "e")) return state.cost;
        for (rules) |rule| {
            for (0..state.word.len) |i| {
                if (!std.mem.startsWith(u8, state.word[i..], rule.right)) continue;
                const next = try std.mem.concat(a, u8, &.{ state.word[0..i], rule.left, state.word[i + rule.right.len ..] });
                const cost = state.cost + 1;
                if (best.get(next)) |old| {
                    if (old <= cost) continue;
                }
                try best.put(next, cost);
                try queue.push(a, .{ .word = next, .cost = cost, .priority = cost + heuristic(next.len, shrink) });
            }
        }
    }
    return null;
}

fn relax(cell: *Cell, symbol: usize, cost: usize) !void {
    const entry = try cell.getOrPut(symbol);
    if (!entry.found_existing or cost < entry.value_ptr.*) entry.value_ptr.* = cost;
}

fn chartMinimum(a: std.mem.Allocator, rules: []const TokenRule, target: []const u16) !?usize {
    var ids = std.AutoHashMap(u16, usize).init(a);
    try ids.put(0, 0);
    for (target) |token| {
        if (!ids.contains(token)) try ids.put(token, ids.count());
    }
    for (rules) |rule| {
        for (rule.left) |token| {
            if (!ids.contains(token)) try ids.put(token, ids.count());
        }
        for (rule.right) |token| {
            if (!ids.contains(token)) try ids.put(token, ids.count());
        }
    }
    const original = ids.count();
    var size: usize = original;
    const units = try a.alloc(std.ArrayList(usize), original);
    const binary = try a.alloc(std.ArrayList(Binary), original);
    for (units) |*unit| unit.* = .empty;
    for (binary) |*entry| entry.* = .empty;
    for (rules) |rule| {
        var parent = ids.get(rule.left[0]).?;
        const children = try a.alloc(usize, rule.right.len);
        for (rule.right, 0..) |token, i| children[i] = ids.get(token).?;
        if (children.len == 1) {
            try units[children[0]].append(a, parent);
        } else {
            for (0..children.len - 2) |i| {
                try binary[children[i]].append(a, .{ .parent = parent, .sibling = size, .weight = @intFromBool(i == 0) });
                parent = size;
                size += 1;
            }
            try binary[children[children.len - 2]].append(a, .{ .parent = parent, .sibling = children[children.len - 1], .weight = @intFromBool(children.len == 2) });
        }
    }
    // Unit closure handles cycles. Only one binarised edge costs a rewrite.
    const closure = try a.alloc(Cell, size);
    for (closure, 0..) |*costs, child| {
        costs.* = Cell.init(a);
        try costs.put(child, 0);
        var queue: std.ArrayList(usize) = .empty;
        try queue.append(a, child);
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) {
            const current = queue.items[head];
            if (current >= original) continue;
            for (units[current].items) |parent| {
                if (!costs.contains(parent)) {
                    try costs.put(parent, costs.get(current).? + 1);
                    try queue.append(a, parent);
                }
            }
        }
    }
    const n = target.len;
    const stride = n + 1;
    const chart = try a.alloc(Cell, stride * stride);
    for (chart) |*cell| cell.* = Cell.init(a);
    for (1..n + 1) |length| {
        for (0..n - length + 1) |start| {
            const end = start + length;
            const cell = &chart[start * stride + end];
            if (length == 1) try cell.put(ids.get(target[start]).?, 0);
            for (start + 1..end) |split| {
                var left = chart[start * stride + split].iterator();
                while (left.next()) |entry| {
                    const child = entry.key_ptr.*;
                    if (child >= original) continue;
                    for (binary[child].items) |p| {
                        if (chart[split * stride + end].get(p.sibling)) |other| {
                            try relax(cell, p.parent, entry.value_ptr.* + other + p.weight);
                        }
                    }
                }
            }
            var snapshot = try cell.clone();
            var base = snapshot.iterator();
            while (base.next()) |entry| {
                var ancestors = closure[entry.key_ptr.*].iterator();
                while (ancestors.next()) |ancestor| try relax(cell, ancestor.key_ptr.*, entry.value_ptr.* + ancestor.value_ptr.*);
            }
        }
    }
    return chart[n].get(0);
}

fn minimum(allocator: std.mem.Allocator, rules: []const Rule, target: []const u8) !?usize {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const token_target = (try atoms(a, target)) orelse return reverseSearch(a, rules, target);
    const token_rules = try a.alloc(TokenRule, rules.len);
    var symbols: std.ArrayList(u16) = .empty;
    try symbols.appendSlice(a, token_target);
    for (rules, 0..) |rule, i| {
        const left = (try atoms(a, rule.left)) orelse return reverseSearch(a, rules, target);
        const right = (try atoms(a, rule.right)) orelse return reverseSearch(a, rules, target);
        if (left.len != 1) return reverseSearch(a, rules, target);
        token_rules[i] = .{ .left = left, .right = right };
        try symbols.appendSlice(a, right);
    }
    // Prove raw matches cannot land inside atoms or across an X + e boundary.
    for (rules) |rule| {
        for (symbols.items) |symbol| {
            var buffer: [2]u8 = undefined;
            const atom = atomText(symbol, &buffer);
            if (std.mem.indexOf(u8, atom, rule.left) != null and !std.mem.eql(u8, atom, rule.left)) return reverseSearch(a, rules, target);
            if (rule.left.len == 2 and rule.left[1] == 'e' and atom.len == 1 and atom[0] == rule.left[0] and
                std.mem.indexOfScalar(u16, symbols.items, 0) != null) return reverseSearch(a, rules, target);
        }
    }
    return chartMinimum(a, token_rules, token_target);
}

fn solve(a: std.mem.Allocator, source: []const u8) !usize {
    var arena = std.heap.ArenaAllocator.init(a);
    defer arena.deinit();
    const input = try parse(arena.allocator(), source);
    return (try minimum(a, input.rules, input.target)) orelse error.MoleculeCannotBeDerivedFromE;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n";
    std.debug.assert(try solve(a, sample ++ "HOH") == 3);
    std.debug.assert(try solve(a, sample ++ "HOHOHO") == 6);
    std.debug.assert(try solve(a, "e => AB\nAB => ABA\n\nABA") == 2);
    std.debug.assert(try solve(a, "e => ABCD\n\nABCD") == 1);
    std.debug.assert(try solve(a, "e => He\nH => HO\n\nHOe") == 2);
    std.debug.assert(try solve(a, "e => H2O\nH => OO\n\nOO2O") == 2);
    std.debug.assert(try solve(a, "e => BH\nB => H\nH => e\nHe => ZZ\n\nZZ") == 4);
    const choices = [_]Rule{
        .{ .left = "e", .right = "A" },  .{ .left = "e", .right = "B" },
        .{ .left = "A", .right = "AA" }, .{ .left = "A", .right = "B" },
        .{ .left = "B", .right = "AB" }, .{ .left = "B", .right = "A" },
    };
    // Every subset, including unit cycles and unreachable words, checked against BFS.
    for (0..64) |mask| {
        var arena = std.heap.ArenaAllocator.init(a);
        defer arena.deinit();
        const temp = arena.allocator();
        var rules: std.ArrayList(Rule) = .empty;
        for (choices, 0..) |rule, i| {
            if (mask & (@as(usize, 1) << @intCast(i)) != 0) try rules.append(temp, rule);
        }
        var distances = std.StringHashMap(usize).init(temp);
        try distances.put("e", 0);
        var queue: std.ArrayList([]const u8) = .empty;
        try queue.append(temp, "e");
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) {
            const word = queue.items[head];
            for (rules.items) |rule| {
                if (word.len - rule.left.len + rule.right.len > 3) continue;
                for (0..word.len) |i| {
                    if (!std.mem.startsWith(u8, word[i..], rule.left)) continue;
                    const next = try std.mem.concat(temp, u8, &.{ word[0..i], rule.right, word[i + rule.left.len ..] });
                    if (!distances.contains(next)) {
                        try distances.put(next, distances.get(word).? + 1);
                        try queue.append(temp, next);
                    }
                }
            }
        }
        for (1..4) |length| {
            for (0..@as(usize, 1) << @intCast(length)) |bits| {
                const word = try temp.alloc(u8, length);
                for (word, 0..) |*c, i| c.* = if (bits & (@as(usize, 1) << @intCast(i)) == 0) 'A' else 'B';
                std.debug.assert(try minimum(a, rules.items, word) == distances.get(word));
            }
        }
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
