const std = @import("std");
const Allocator = std.mem.Allocator;
fn ensure(condition: bool) !void {
    if (!condition) return error.InvalidInput;
}
fn number(s: []const u8) !i64 {
    return std.fmt.parseInt(i64, s, 10);
}
fn answer(a: Allocator, n: i64) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{n});
}
fn words(a: Allocator, s: []const u8) ![][]const u8 {
    var result: std.ArrayList([]const u8) = .empty;
    var it = std.mem.tokenizeAny(u8, s, " \t\r\n");
    while (it.next()) |w| try result.append(a, w);
    return result.toOwnedSlice(a);
}
const Node = struct { name: []const u8, weight: i64, child_names: [][]const u8, children: []usize, parent: ?usize = null, total: i64 = 0, color: u8 = 0 };
fn total(nodes: []Node, i: usize) anyerror!i64 {
    try ensure(nodes[i].color == 0);
    nodes[i].color = 1;
    var sum = nodes[i].weight;
    for (nodes[i].children) |c| sum += try total(nodes, c);
    nodes[i].color = 2;
    nodes[i].total = sum;
    return sum;
}
fn balanced(nodes: []const Node, i: usize, changed: usize, delta: i64) ?i64 {
    var sum = nodes[i].weight;
    if (i == changed) sum += delta;
    var first: ?i64 = null;
    for (nodes[i].children) |c| {
        const v = balanced(nodes, c, changed, delta) orelse return null;
        if (first) |f| {
            if (f != v) return null;
        }
        first = v;
        sum += v;
    }
    return sum;
}
fn solve(a: Allocator, source: []const u8, part: u8) ![]const u8 {
    var list: std.ArrayList(Node) = .empty;
    var names = std.StringHashMap(usize).init(a);
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |line| {
        const f = try words(a, line);
        try ensure(f.len >= 2 and (f.len == 2 or std.mem.eql(u8, f[2], "->")));
        try ensure(!names.contains(f[0]));
        try ensure(f[1].len >= 3 and f[1][0] == '(' and f[1][f[1].len - 1] == ')');
        const weight = try number(f[1][1 .. f[1].len - 1]);
        const children = if (f.len > 2) f[3..] else f[0..0];
        for (children) |*c| c.* = std.mem.trimEnd(u8, c.*, ",");
        try names.put(f[0], list.items.len);
        try list.append(a, .{ .name = f[0], .weight = weight, .child_names = children, .children = try a.alloc(usize, children.len) });
    }
    const nodes = list.items;
    for (nodes, 0..) |node, i| {
        for (node.child_names, 0..) |name, j| {
            const c = names.get(name) orelse return error.InvalidInput;
            try ensure(nodes[c].parent == null);
            nodes[c].parent = i;
            nodes[i].children[j] = c;
        }
    }
    var root: ?usize = null;
    for (nodes, 0..) |node, i| {
        if (node.parent == null) {
            try ensure(root == null);
            root = i;
        }
    }
    const r = root orelse return error.InvalidInput;
    _ = try total(nodes, r);
    for (nodes) |node| try ensure(node.color == 2);
    if (part == 1) return nodes[r].name;
    var count: usize = 0;
    var result: i64 = 0;
    for (nodes, 0..) |node, i| {
        var branch = i;
        while (nodes[branch].parent) |parent| {
            var found = false;
            for (nodes[parent].children) |sibling| {
                if (sibling != branch) {
                    const delta = nodes[sibling].total - nodes[branch].total;
                    if (delta != 0 and balanced(nodes, r, i, delta) != null) {
                        count += 1;
                        result = node.weight + delta;
                    }
                    found = true;
                    break;
                }
            }
            if (found) break;
            branch = parent;
        }
    }
    try ensure(count == 1);
    return answer(a, result);
}
pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(init.gpa);
    defer arena.deinit();
    const a = arena.allocator();
    std.debug.assert(std.mem.eql(u8, try solve(a, "root (1) -> left, right\nleft (1) -> a, b, c\na (2)\nb (2)\nc (3)\nright (7)", 1), "root"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "pbga (66)\nxhth (57)\nebii (61)\nhavc (66)\nktlj (57)\nfwft (72) -> ktlj, cntj, xhth\nqoyq (66)\npadx (45) -> pbga, havc, qoyq\ntknk (41) -> ugml, padx, fwft\njptl (61)\nugml (68) -> gyxo, ebii, jptl\ngyxo (61)\ncntj (57)", 1), "tknk"));
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    std.debug.print("Zig: {s}\n", .{try solve(a, source, 1)});
}
