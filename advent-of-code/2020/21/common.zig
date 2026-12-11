const std = @import("std");
const Candidate = struct { name: []const u8, options: std.StringHashMap(void) };
fn word(s: []const u8) bool {
    if (s.len == 0) return false;
    for (s) |c| if (c < 'a' or c > 'z') return false;
    return true;
}
fn search(candidates: []Candidate, mapping: []?[]const u8, answer: []?[]const u8, count: *usize, depth: usize) void {
    if (depth == candidates.len) {
        count.* += 1;
        @memcpy(answer, mapping);
        return;
    }
    var chosen: usize = 0;
    var smallest: usize = std.math.maxInt(usize);
    for (candidates, 0..) |candidate, i| {
        if (mapping[i] != null) continue;
        var size: usize = 0;
        var options = candidate.options.keyIterator();
        while (options.next()) |option| {
            var used = false;
            for (mapping) |entry| if (entry) |s| {
                if (std.mem.eql(u8, s, option.*)) {
                    used = true;
                    break;
                }
            };
            if (!used) size += 1;
        }
        if (size < smallest) {
            smallest = size;
            chosen = i;
        }
    }
    var options = candidates[chosen].options.keyIterator();
    while (options.next()) |option| {
        var used = false;
        for (mapping) |entry| if (entry) |s| {
            if (std.mem.eql(u8, s, option.*)) {
                used = true;
                break;
            }
        };
        if (used) continue;
        mapping[chosen] = option.*;
        search(candidates, mapping, answer, count, depth + 1);
        mapping[chosen] = null;
        if (count.* > 1) return;
    }
}
pub fn solve(outer: std.mem.Allocator, source: []const u8, part: u8) ![]const u8 {
    var arena = std.heap.ArenaAllocator.init(outer);
    defer arena.deinit();
    const a = arena.allocator();
    var candidates: std.ArrayList(Candidate) = .empty;
    var foods: std.ArrayList([]const u8) = .empty;
    const text = std.mem.trimEnd(u8, source, "\r\n");
    if (text.len == 0) return error.NoFoods;
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        const split = std.mem.indexOf(u8, line, " (contains ") orelse return error.InvalidFood;
        if (!std.mem.endsWith(u8, line, ")")) return error.InvalidFood;
        var ingredients = std.StringHashMap(void).init(a);
        var words = std.mem.splitScalar(u8, line[0..split], ' ');
        while (words.next()) |s| {
            if (!word(s) or ingredients.contains(s)) return error.InvalidIngredient;
            try ingredients.put(s, {});
            try foods.append(a, s);
        }
        var seen = std.StringHashMap(void).init(a);
        var allergens = std.mem.splitSequence(u8, line[split + 11 .. line.len - 1], ", ");
        while (allergens.next()) |name| {
            if (!word(name) or seen.contains(name)) return error.InvalidAllergen;
            try seen.put(name, {});
            var found: ?usize = null;
            for (candidates.items, 0..) |candidate, i| {
                if (std.mem.eql(u8, candidate.name, name)) {
                    found = i;
                    break;
                }
            }
            if (found) |i| {
                var intersection = std.StringHashMap(void).init(a);
                var keys = candidates.items[i].options.keyIterator();
                while (keys.next()) |key| if (ingredients.contains(key.*)) {
                    try intersection.put(key.*, {});
                };
                candidates.items[i].options = intersection;
            } else try candidates.append(a, .{ .name = name, .options = try ingredients.clone() });
        }
    }
    std.mem.sort(Candidate, candidates.items, {}, struct {
        fn less(_: void, x: Candidate, y: Candidate) bool {
            return std.mem.lessThan(u8, x.name, y.name);
        }
    }.less);
    const mapping = try a.alloc(?[]const u8, candidates.items.len);
    @memset(mapping, null);
    const answer = try a.alloc(?[]const u8, candidates.items.len);
    @memset(answer, null);
    var count: usize = 0;
    search(candidates.items, mapping, answer, &count, 0);
    if (count != 1) return error.MissingOrAmbiguousBijection;
    if (part == 2) {
        var output: std.ArrayList(u8) = .empty;
        for (answer, 0..) |entry, i| {
            if (i > 0) try output.append(outer, ',');
            try output.appendSlice(outer, entry.?);
        }
        return output.toOwnedSlice(outer);
    }
    var safe: usize = 0;
    for (foods.items) |ingredient| {
        var dangerous = false;
        for (answer) |entry| if (std.mem.eql(u8, ingredient, entry.?)) {
            dangerous = true;
            break;
        };
        if (!dangerous) safe += 1;
    }
    return std.fmt.allocPrint(outer, "{d}", .{safe});
}
pub fn check(a: std.mem.Allocator) !void {
    const text = "mxmxvkd kfcds sqjhc nhms (contains dairy, fish)\ntrh fvjkl sbzzf mxmxvkd (contains dairy)\nsqjhc fvjkl (contains soy)\nsqjhc mxmxvkd sbzzf (contains fish)";
    std.debug.assert(std.mem.eql(u8, try solve(a, text, 1), "5"));
    std.debug.assert(std.mem.eql(u8, try solve(a, text, 2), "mxmxvkd,sqjhc,fvjkl"));
}
