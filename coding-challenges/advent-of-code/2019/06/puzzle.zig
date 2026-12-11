const std = @import("std");
const Allocator = std.mem.Allocator;
const Tree = std.StringHashMap([]const u8);
fn ancestors(a: Allocator, tree: Tree, start: []const u8) ![][]const u8 {
    var seen = std.StringHashMap(void).init(a);
    defer seen.deinit();
    try seen.put(start, {});
    var node = start;
    var path: std.ArrayList([]const u8) = .empty;
    errdefer path.deinit(a);
    while (tree.get(node)) |parent| {
        node = parent;
        if (seen.contains(node)) return error.OrbitCycle;
        try seen.put(node, {});
        try path.append(a, node);
    }
    return path.toOwnedSlice(a);
}
fn orbits(a: Allocator, text: []const u8, part: u8) !usize {
    var tree = Tree.init(a);
    defer tree.deinit();
    var lines = std.mem.tokenizeAny(u8, text, " \r\n\t");
    while (lines.next()) |line| {
        var pair = std.mem.splitScalar(u8, line, ')');
        const parent = pair.next().?;
        const child = pair.next() orelse return error.InvalidOrbit;
        if (pair.next() != null or parent.len == 0 or child.len == 0 or tree.contains(child)) return error.InvalidOrbit;
        try tree.put(child, parent);
    }
    if (part == 1) {
        var total: usize = 0;
        var nodes = tree.keyIterator();
        while (nodes.next()) |n| {
            const path = try ancestors(a, tree, n.*);
            defer a.free(path);
            total += path.len;
        }
        return total;
    }
    if (!tree.contains("YOU") or !tree.contains("SAN")) return error.MissingEndpoints;
    const left = try ancestors(a, tree, "YOU");
    defer a.free(left);
    const right = try ancestors(a, tree, "SAN");
    defer a.free(right);
    var best: usize = std.math.maxInt(usize);
    for (left, 0..) |n, i| {
        for (right, 0..) |m, j| {
            if (std.mem.eql(u8, n, m)) best = @min(best, i + j);
        }
    }
    if (best == std.math.maxInt(usize)) return error.DisconnectedOrbits;
    return best;
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try orbits(a, text, part)});
}
pub fn check(a: Allocator) !void {
    const s = "COM)B B)C C)D D)E E)F B)G G)H D)I E)J J)K K)L";
    std.debug.assert(try orbits(a, s, 1) == 42);
    std.debug.assert(try orbits(a, s ++ " K)YOU I)SAN", 2) == 4);
}
