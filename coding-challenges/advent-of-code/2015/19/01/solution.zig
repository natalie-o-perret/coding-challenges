const std = @import("std");

fn valid(text: []const u8) bool {
    if (text.len == 0) return false;
    for (text) |c| if (!std.ascii.isAlphanumeric(c)) return false;
    return true;
}

fn solve(a: std.mem.Allocator, source: []const u8) !usize {
    var arena = std.heap.ArenaAllocator.init(a);
    defer arena.deinit();
    const allocator = arena.allocator();
    const text = try std.mem.replaceOwned(u8, allocator, std.mem.trim(u8, source, &std.ascii.whitespace), "\r\n", "\n");
    var sections = std.mem.splitSequence(u8, text, "\n\n");
    const rules = sections.next() orelse return error.InvalidInput;
    const target = sections.next() orelse return error.InvalidInput;
    if (sections.next() != null or !valid(target)) return error.InvalidMolecule;
    var results = std.StringHashMap(void).init(allocator);
    var lines = std.mem.splitScalar(u8, rules, '\n');
    while (lines.next()) |line| {
        var sides = std.mem.splitSequence(u8, line, " => ");
        const left = sides.next() orelse return error.InvalidRule;
        const right = sides.next() orelse return error.InvalidRule;
        if (sides.next() != null or !valid(left) or !valid(right)) return error.InvalidRule;
        for (0..target.len) |i| {
            if (std.mem.startsWith(u8, target[i..], left)) {
                try results.put(try std.mem.concat(allocator, u8, &.{ target[0..i], right, target[i + left.len ..] }), {});
            }
        }
    }
    return results.count();
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n";
    std.debug.assert(try solve(a, sample ++ "HOH") == 4);
    std.debug.assert(try solve(a, sample ++ "HOHOHO") == 7);
    std.debug.assert(try solve(a, "H => OO\n\nH2O") == 1);
    std.debug.assert(try solve(a, "e => He\nH => HO\n\nHOe") == 2);
    std.debug.assert(try solve(a, "H => O\n\nHeH") == 2);
    std.debug.assert(try solve(a, "AA => B\n\nAAA") == 2);
    std.debug.assert(try solve(a, "H => H\nH => H\n\nHH") == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
