const std = @import("std");
fn search(a: std.mem.Allocator, g: []bool, n: usize, r: *std.ArrayList(usize), c: []const usize, best: *std.ArrayList(usize)) anyerror!void {
    if (r.items.len > best.items.len) {
        best.clearRetainingCapacity();
        try best.appendSlice(a, r.items);
    }
    for (c, 0..) |v, i| {
        if (r.items.len + c.len - i < best.items.len) break;
        var next: std.ArrayList(usize) = .empty;
        defer next.deinit(a);
        for (c[i + 1 ..]) |w| {
            if (g[v * n + w]) try next.append(a, w);
        }
        try r.append(a, v);
        try search(a, g, n, r, next.items, best);
        _ = r.pop();
    }
}
fn solve(a: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    var names: std.StringHashMap(void) = .init(a);
    defer names.deinit();
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |line| {
        var e = std.mem.splitScalar(u8, line, '-');
        const x = e.next().?;
        const y = e.next() orelse return error.InvalidEdge;
        if (x.len == 0 or y.len == 0 or std.mem.eql(u8, x, y) or e.next() != null) return error.InvalidEdge;
        try names.put(x, {});
        try names.put(y, {});
    }
    const nodes = try a.alloc([]const u8, names.count());
    defer a.free(nodes);
    var it = names.keyIterator();
    var i: usize = 0;
    while (it.next()) |v| {
        nodes[i] = v.*;
        i += 1;
    }
    std.mem.sort([]const u8, nodes, {}, struct {
        fn less(_: void, x: []const u8, y: []const u8) bool {
            return std.mem.lessThan(u8, x, y);
        }
    }.less);
    const n = nodes.len;
    const g = try a.alloc(bool, n * n);
    defer a.free(g);
    @memset(g, false);
    lines.reset();
    while (lines.next()) |line| {
        var e = std.mem.splitScalar(u8, line, '-');
        const x = e.next().?;
        const y = e.next().?;
        var u: usize = 0;
        var v: usize = 0;
        for (nodes, 0..) |name, k| {
            if (std.mem.eql(u8, name, x)) u = k;
            if (std.mem.eql(u8, name, y)) v = k;
        }
        g[u * n + v] = true;
        g[v * n + u] = true;
    }
    if (part == 1) {
        var count: u64 = 0;
        for (0..n) |u| {
            for (u + 1..n) |v| {
                for (v + 1..n) |w| {
                    if (g[u * n + v] and g[u * n + w] and g[v * n + w] and (nodes[u][0] == 't' or nodes[v][0] == 't' or nodes[w][0] == 't')) count += 1;
                }
            }
        }
        return std.fmt.allocPrint(a, "{d}", .{count});
    }
    const c = try a.alloc(usize, n);
    defer a.free(c);
    for (c, 0..) |*v, k| {
        v.* = k;
    }
    var r: std.ArrayList(usize) = .empty;
    defer r.deinit(a);
    var best: std.ArrayList(usize) = .empty;
    defer best.deinit(a);
    try search(a, g, n, &r, c, &best);
    var out: std.ArrayList(u8) = .empty;
    for (best.items, 0..) |v, k| {
        if (k > 0) try out.append(a, ',');
        try out.appendSlice(a, nodes[v]);
    }
    return out.toOwnedSlice(a);
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = try solve(a, "a-b\nb-c\nc-a\nc-d", 2);
    defer a.free(sample);
    std.debug.assert(std.mem.eql(u8, sample, "a,b,c"));
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(text);
    const answer = try solve(a, text, 2);
    defer a.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
