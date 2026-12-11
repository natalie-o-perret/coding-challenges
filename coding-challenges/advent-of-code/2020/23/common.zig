const std = @import("std");
fn cups(a: std.mem.Allocator, source: []const u8, total: usize, moves: usize) ![]usize {
    const text = std.mem.trim(u8, source, &std.ascii.whitespace);
    if (text.len < 4 or text.len > 9 or total < text.len) return error.InvalidCupCount;
    var seen = [_]bool{false} ** 10;
    for (text) |c| {
        if (c < '1' or c > '9' or c - '0' > text.len or seen[c - '0']) return error.InvalidLabels;
        seen[c - '0'] = true;
    }
    const links = try a.alloc(usize, total + 1);
    const first: usize = text[0] - '0';
    var previous = first;
    for (text[1..]) |c| {
        const label: usize = c - '0';
        links[previous] = label;
        previous = label;
    }
    for (text.len + 1..total + 1) |label| {
        links[previous] = label;
        previous = label;
    }
    links[previous] = first;
    var current = first;
    for (0..moves) |_| {
        const x = links[current];
        const y = links[x];
        const z = links[y];
        var destination = if (current == 1) total else current - 1;
        while (destination == x or destination == y or destination == z) destination = if (destination == 1) total else destination - 1;
        links[current] = links[z];
        links[z] = links[destination];
        links[destination] = x;
        current = links[current];
    }
    return links;
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part: u8) ![]const u8 {
    if (part == 2) {
        const links = try cups(a, source, 1000000, 10000000);
        defer a.free(links);
        return std.fmt.allocPrint(a, "{d}", .{@as(u64, links[1]) * links[links[1]]});
    }
    const links = try cups(a, source, std.mem.trim(u8, source, &std.ascii.whitespace).len, 100);
    defer a.free(links);
    var answer: std.ArrayList(u8) = .empty;
    var label = links[1];
    while (label != 1) : (label = links[label]) try answer.append(a, @as(u8, @intCast(label)) + '0');
    return answer.toOwnedSlice(a);
}
pub fn check(a: std.mem.Allocator) !void {
    const links = try cups(a, "389125467", 9, 10);
    defer a.free(links);
    std.debug.assert(links[1] == 9 and links[9] == 2);
    std.debug.assert(std.mem.eql(u8, try solve(a, "389125467", 1), "67384529"));
    const four = try cups(a, "1234", 4, 1);
    defer a.free(four);
    std.debug.assert(four[1] == 2);
}
