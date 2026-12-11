const std = @import("std");

fn solve(source: []const u8, ranged: bool) !usize {
    const names = [_][]const u8{ "children", "cats", "samoyeds", "pomeranians", "akitas", "vizslas", "goldfish", "trees", "cars", "perfumes" };
    const targets = [_]usize{ 3, 7, 2, 3, 0, 0, 5, 3, 2, 1 };
    var lines = std.mem.splitScalar(u8, source, '\n');
    var answer: usize = 0;
    var count: usize = 0;
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len == 0) continue;
        if (!std.mem.startsWith(u8, line, "Sue ")) return error.InvalidInput;
        const separator = std.mem.indexOf(u8, line, ": ") orelse return error.InvalidInput;
        const id = try std.fmt.parseInt(usize, line[4..separator], 10);
        var fields = std.mem.splitSequence(u8, line[separator + 2 ..], ", ");
        var seen = [_]bool{false} ** 10;
        var matches = true;
        while (fields.next()) |field| {
            const colon = std.mem.indexOf(u8, field, ": ") orelse return error.InvalidInput;
            const key = field[0..colon];
            const index = for (names, 0..) |name, i| {
                if (std.mem.eql(u8, name, key)) break i;
            } else return error.InvalidInput;
            if (seen[index]) return error.InvalidInput;
            seen[index] = true;
            const value = try std.fmt.parseInt(usize, field[colon + 2 ..], 10);
            const valid = if (ranged and (index == 1 or index == 7)) value > targets[index] else if (ranged and (index == 3 or index == 6)) value < targets[index] else value == targets[index];
            matches = matches and valid;
        }
        if (matches) {
            answer = id;
            count += 1;
        }
    }
    if (count != 1) return error.NoUniqueSue;
    return answer;
}

pub fn main(init: std.process.Init) !void {
    const sample = "Sue 1: cats: 7, trees: 3, pomeranians: 3\nSue 2: cats: 8, trees: 4, pomeranians: 2";
    std.debug.assert(try solve(sample, false) == 1);
    std.debug.assert(try solve(sample, true) == 2);
    std.debug.assert(try solve("Sue 9: cars: 2", false) == 9);
    try std.testing.expectError(error.InvalidInput, solve("Sue 1: unknown: 0", false));
    for ([_][]const u8{ "", "Sue 1: cats: 0", "Sue 1: cars: 2\nSue 2: cars: 2" }) |invalid| {
        try std.testing.expectError(error.NoUniqueSue, solve(invalid, false));
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(input, false)});
}
