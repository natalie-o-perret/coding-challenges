const std = @import("std");
const Group = struct { team: usize, units: i128, hp: i128, attack: i128, kind: []const u8, initiative: i128, weak: []const u8, immune: []const u8 };
fn take(text: *[]const u8, separator: []const u8) ![]const u8 {
    const k = std.mem.indexOf(u8, text.*, separator) orelse return error.InvalidGroup;
    const result = text.*[0..k];
    text.* = text.*[k + separator.len ..];
    return result;
}
// shortcut: group values fit 1..10^6 and at most 10^4 groups, widen the bounds for larger armies.
fn number(s: []const u8) !i128 {
    const n = try std.fmt.parseInt(i128, s, 10);
    if (n <= 0 or n > 1000000) return error.GroupValueOutsideOneToMillion;
    return n;
}
fn contains(text: []const u8, kind: []const u8) bool {
    var tokens = std.mem.splitSequence(u8, text, ", ");
    while (tokens.next()) |token| {
        if (std.mem.eql(u8, token, kind)) return true;
    }
    return false;
}
fn parse(a: std.mem.Allocator, source: []const u8) ![]Group {
    var groups: std.ArrayList(Group) = .empty;
    errdefer groups.deinit(a);
    var team: ?usize = null;
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |raw| {
        var line = std.mem.trim(u8, raw, " \t");
        if (std.mem.eql(u8, line, "Immune System:")) {
            team = 0;
            continue;
        }
        if (std.mem.eql(u8, line, "Infection:")) {
            team = 1;
            continue;
        }
        const units = try number(try take(&line, " units each with "));
        const hp = try number(try take(&line, " hit points"));
        var weak: []const u8 = "";
        var immune: []const u8 = "";
        if (std.mem.startsWith(u8, line, " (")) {
            line = line[2..];
            const traits = try take(&line, ")");
            var parts = std.mem.splitSequence(u8, traits, "; ");
            while (parts.next()) |trait| {
                if (std.mem.startsWith(u8, trait, "weak to ")) weak = trait[8..] else if (std.mem.startsWith(u8, trait, "immune to ")) immune = trait[10..] else return error.InvalidTrait;
            }
        }
        const prefix = " with an attack that does ";
        if (!std.mem.startsWith(u8, line, prefix)) return error.InvalidGroup;
        line = line[prefix.len..];
        const attack = try number(try take(&line, " "));
        const kind = try take(&line, " damage at initiative ");
        if (kind.len == 0) return error.InvalidKind;
        for (kind) |c| {
            if (!std.ascii.isLower(c)) return error.InvalidKind;
        }
        const initiative = try number(line);
        var weaknesses = std.mem.splitSequence(u8, weak, ", ");
        while (weaknesses.next()) |k| {
            if (k.len > 0 and contains(immune, k)) return error.ConflictingTraits;
        }
        for (groups.items) |g| {
            if (g.initiative == initiative) return error.DuplicateInitiative;
        }
        try groups.append(a, .{ .team = team orelse return error.MissingArmy, .units = units, .hp = hp, .attack = attack, .kind = kind, .initiative = initiative, .weak = weak, .immune = immune });
    }
    var teams = [2]bool{ false, false };
    for (groups.items) |g| teams[g.team] = true;
    if (!teams[0] or !teams[1] or groups.items.len > 10000) return error.InvalidArmySize;
    return groups.toOwnedSlice(a);
}
fn power(g: Group, n: i128, boost: i128) i128 {
    return n * (g.attack + if (g.team == 0) boost else @as(i128, 0));
}
fn damage(g: Group, target: Group, n: i128, boost: i128) i128 {
    if (contains(target.immune, g.kind)) return 0;
    return power(g, n, boost) * (if (contains(target.weak, g.kind)) @as(i128, 2) else 1);
}
const Context = struct { groups: []const Group, units: []const i128, boost: i128, initiative: bool = false };
fn before(ctx: Context, i: usize, j: usize) bool {
    if (!ctx.initiative) {
        const p = power(ctx.groups[i], ctx.units[i], ctx.boost);
        const q = power(ctx.groups[j], ctx.units[j], ctx.boost);
        if (p != q) return p > q;
    }
    return ctx.groups[i].initiative > ctx.groups[j].initiative;
}
const Result = struct { winner: i32, units: i128 };
fn fight(a: std.mem.Allocator, groups: []const Group, boost: i128) !Result {
    const units = try a.alloc(i128, groups.len);
    defer a.free(units);
    const order = try a.alloc(usize, groups.len);
    defer a.free(order);
    const chosen = try a.alloc(bool, groups.len);
    defer a.free(chosen);
    const targets = try a.alloc(?usize, groups.len);
    defer a.free(targets);
    for (groups, 0..) |g, i| {
        units[i] = g.units;
        order[i] = i;
    }
    while (true) {
        var teams = [2]bool{ false, false };
        var total: i128 = 0;
        for (groups, units) |g, n| {
            total += n;
            if (n > 0) teams[g.team] = true;
        }
        if (!teams[0] or !teams[1]) return .{ .winner = if (teams[0]) 0 else 1, .units = total };
        @memset(chosen, false);
        @memset(targets, null);
        std.mem.sort(usize, order, Context{ .groups = groups, .units = units, .boost = boost }, before);
        for (order) |i| {
            if (units[i] == 0) continue;
            var best: ?usize = null;
            for (groups, 0..) |g, j| {
                if (units[j] == 0 or chosen[j] or g.team == groups[i].team) continue;
                const d = damage(groups[i], g, units[i], boost);
                if (d == 0) continue;
                if (best) |b| {
                    const old = damage(groups[i], groups[b], units[i], boost);
                    const p = power(g, units[j], boost);
                    const q = power(groups[b], units[b], boost);
                    if (d < old or (d == old and (p < q or (p == q and g.initiative < groups[b].initiative)))) continue;
                }
                best = j;
            }
            if (best) |j| {
                chosen[j] = true;
                targets[i] = j;
            }
        }
        std.mem.sort(usize, order, Context{ .groups = groups, .units = units, .boost = boost, .initiative = true }, before);
        var killed: i128 = 0;
        for (order) |i| {
            if (targets[i]) |j| {
                const loss = @min(units[j], @divTrunc(damage(groups[i], groups[j], units[i], boost), groups[j].hp));
                units[j] -= loss;
                killed += loss;
            }
        }
        if (killed == 0) return .{ .winner = -1, .units = total };
    }
}
fn minimumWinningBoost(a: std.mem.Allocator, groups: []const Group) !i128 {
    // The bound fixes all possible power orderings and makes immune hits kill whole groups.
    var max_units: i128 = 0;
    var max_attack: i128 = 0;
    var hp: i128 = 0;
    for (groups) |g| {
        max_units = @max(max_units, g.units);
        max_attack = @max(max_attack, g.attack);
        if (g.team == 1) hp = @max(hp, g.units * g.hp);
    }
    const bound = 1 + @max(max_units * max_attack, hp);
    var boost: i128 = 0;
    while (boost <= bound) : (boost += 1) {
        const result = try fight(a, groups, boost);
        if (result.winner == 0) return result.units;
    }
    return error.NoWinningBoost;
}
fn solve(a: std.mem.Allocator, source: []const u8) !i128 {
    const groups = try parse(a, source);
    defer a.free(groups);
    const result = try fight(a, groups, 0);
    if (result.winner < 0) return error.StalemateHasNoWinningArmy;
    return result.units;
}
fn check(a: std.mem.Allocator) !void {
    const example = "Immune System:\n10 units each with 17 hit points (weak to cold) with an attack that does 5 cold damage at initiative 6\n7 units each with 30 hit points (weak to slashing) with an attack that does 13 fire damage at initiative 4\n2 units each with 52 hit points with an attack that does 11 slashing damage at initiative 2\nInfection:\n13 units each with 38 hit points with an attack that does 12 fire damage at initiative 5\n3 units each with 11 hit points with an attack that does 13 slashing damage at initiative 3\n9 units each with 37 hit points (weak to fire) with an attack that does 3 cold damage at initiative 1";
    const nonmonotonic = try parse(a, example);
    defer a.free(nonmonotonic);
    std.debug.assert((try fight(a, nonmonotonic, 0)).units == 16);
    const earliest = try fight(a, nonmonotonic, 11);
    std.debug.assert(earliest.winner == 0 and earliest.units == 5);
    std.debug.assert((try fight(a, nonmonotonic, 14)).winner == -1);
    std.debug.assert(try minimumWinningBoost(a, nonmonotonic) == 5);
    const win = "Immune System:\n1 units each with 10 hit points with an attack that does 10 fire damage at initiative 2\nInfection:\n1 units each with 10 hit points with an attack that does 1 cold damage at initiative 1";
    const groups = try parse(a, win);
    defer a.free(groups);
    const result = try fight(a, groups, 0);
    std.debug.assert(result.winner == 0 and result.units == 1);
    std.debug.assert(try minimumWinningBoost(a, groups) == 1);
    groups[0].attack = 1;
    const stuck = try fight(a, groups, 0);
    std.debug.assert(stuck.winner == -1 and stuck.units == 2);
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    try check(a);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
