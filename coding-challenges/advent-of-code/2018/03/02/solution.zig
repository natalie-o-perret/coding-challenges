const std = @import("std");
const Claim = struct { id: u64, x: u64, y: u64, right: u64, bottom: u64 };

fn split2(source: []const u8, delimiter: []const u8) !struct { []const u8, []const u8 } {
    var parts = std.mem.splitSequence(u8, source, delimiter);
    const left = parts.next() orelse return error.InvalidClaim;
    const right = parts.next() orelse return error.InvalidClaim;
    if (parts.next() != null) return error.InvalidClaim;
    return .{ left, right };
}

fn natural(source: []const u8) !u64 {
    if (source.len == 0) return error.InvalidClaim;
    for (source) |c| if (c < '0' or c > '9') return error.InvalidClaim;
    return std.fmt.parseInt(u64, source, 10);
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !u64 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var claims: std.ArrayList(Claim) = .empty;
    var ids = std.AutoHashMap(u64, void).init(a);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0) continue;
        if (line[0] != '#') return error.InvalidClaim;
        const id_rest = try split2(line[1..], " @ ");
        const id = try natural(id_rest[0]);
        if (ids.contains(id)) return error.DuplicateClaim;
        try ids.put(id, {});
        const position_size = try split2(id_rest[1], ": ");
        const position = try split2(position_size[0], ",");
        const size = try split2(position_size[1], "x");
        const x = try natural(position[0]);
        const y = try natural(position[1]);
        const w = try natural(size[0]);
        const h = try natural(size[1]);
        if (w == 0 or h == 0) return error.EmptyClaim;
        try claims.append(a, .{ .id = id, .x = x, .y = y, .right = try std.math.add(u64, x, w), .bottom = try std.math.add(u64, y, h) });
    }
    const overlapping = try a.alloc(bool, claims.items.len);
    @memset(overlapping, false);
    for (claims.items, 0..) |c, i| {
        for (claims.items[0..i], 0..) |other, j| {
            if (c.x < other.right and other.x < c.right and c.y < other.bottom and other.y < c.bottom) {
                overlapping[i] = true;
                overlapping[j] = true;
            }
        }
    }
    var answer: ?u64 = null;
    for (claims.items, overlapping) |c, overlap| {
        if (!overlap) {
            if (answer != null) return error.MultipleIntactClaims;
            answer = c.id;
        }
    }
    return answer orelse error.NoIntactClaim;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2") == 3);
    std.debug.assert(try solve(a, "#42 @ 999999999,0: 2x2") == 42);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
