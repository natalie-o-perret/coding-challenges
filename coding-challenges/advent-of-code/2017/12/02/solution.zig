const std = @import("std");
const Parents = std.AutoHashMap(usize, usize);

fn root(parents: *Parents, node: usize) usize {
    var n = node;
    while (parents.get(n).? != n) n = parents.get(n).?;
    var p = node;
    while (p != n) {
        const next = parents.get(p).?;
        parents.getPtr(p).?.* = n;
        p = next;
    }
    return n;
}

fn solve(allocator: std.mem.Allocator, source: []const u8, part: u8) !usize {
    var parents = Parents.init(allocator);
    defer parents.deinit();
    var lines = std.mem.tokenizeScalar(u8, source, '\n');
    while (lines.next()) |line| {
        var fields = std.mem.splitSequence(u8, std.mem.trim(u8, line, "\r "), " <-> ");
        const a = try std.fmt.parseInt(usize, fields.next().?, 10);
        const bs = fields.next() orelse return error.InvalidEdge;
        if (fields.next() != null) return error.InvalidEdge;
        if (!parents.contains(a)) try parents.put(a, a);
        var neighbours = std.mem.splitSequence(u8, bs, ", ");
        while (neighbours.next()) |text| {
            const b = try std.fmt.parseInt(usize, text, 10);
            if (!parents.contains(b)) try parents.put(b, b);
            const ra = root(&parents, a);
            const rb = root(&parents, b);
            parents.getPtr(rb).?.* = ra;
        }
    }
    if (!parents.contains(0)) return error.MissingZero;
    const zero = root(&parents, 0);
    var count: usize = 0;
    var keys = parents.keyIterator();
    while (keys.next()) |key| {
        const r = root(&parents, key.*);
        if ((part == 1 and r == zero) or (part == 2 and r == key.*)) count += 1;
    }
    return count;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, "0 <-> 2\n1 <-> 1\n2 <-> 0", 2) == 2);
    std.debug.assert(try solve(init.gpa, "0 <-> 0", 2) == 1);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, source, 2)});
}
