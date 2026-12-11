const std = @import("std");
const c = @import("common.zig");
const Packet = union(enum) { number: u64, list: []const Packet };
fn parse(a: c.Allocator, s: []const u8, pos: *usize) anyerror!Packet {
    if (pos.* >= s.len) return error.IncompletePacket;
    if (s[pos.*] == '[') {
        pos.* += 1;
        var children: std.ArrayList(Packet) = .empty;
        if (pos.* < s.len and s[pos.*] == ']') {
            pos.* += 1;
            return .{ .list = &.{} };
        }
        while (true) {
            try children.append(a, try parse(a, s, pos));
            if (pos.* >= s.len) return error.IncompletePacket;
            const ch = s[pos.*];
            pos.* += 1;
            if (ch == ']') break;
            if (ch != ',') return error.InvalidPacket;
        }
        return .{ .list = try children.toOwnedSlice(a) };
    }
    const start = pos.*;
    while (pos.* < s.len and std.ascii.isDigit(s[pos.*])) pos.* += 1;
    if (pos.* == start) return error.InvalidPacket;
    return .{ .number = try std.fmt.parseInt(u64, s[start..pos.*], 10) };
}
fn compare(left: Packet, right: Packet) std.math.Order {
    if (left == .number and right == .number) return std.math.order(left.number, right.number);
    const ls: []const Packet = if (left == .list) left.list else &.{left};
    const rs: []const Packet = if (right == .list) right.list else &.{right};
    for (0..@min(ls.len, rs.len)) |i| {
        const order = compare(ls[i], rs[i]);
        if (order != .eq) return order;
    }
    return std.math.order(ls.len, rs.len);
}
fn packet(a: c.Allocator, s: []const u8) !Packet {
    var pos: usize = 0;
    const p = try parse(a, s, &pos);
    if (pos != s.len) return error.TrailingPacketData;
    return p;
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    var packets: std.ArrayList(Packet) = .empty;
    for (try c.lines(a, source)) |line| if (line.len > 0) try packets.append(a, try packet(a, line));
    if (packets.items.len % 2 != 0) return error.UnpairedPacket;
    var total: usize = 0;
    if (part == 1) {
        var i: usize = 0;
        while (i < packets.items.len) : (i += 2) if (compare(packets.items[i], packets.items[i + 1]) == .lt) {
            total += i / 2 + 1;
        };
    } else {
        const two = try packet(a, "[[2]]");
        const six = try packet(a, "[[6]]");
        var first: usize = 1;
        var second: usize = 2;
        for (packets.items) |p| {
            if (compare(p, two) != .gt) first += 1;
            if (compare(p, six) != .gt) second += 1;
        }
        total = first * second;
    }
    return c.answer(a, total);
}
pub fn tests(a: c.Allocator) !void {
    try c.expect(a, @This(), "[1]\n[3]\n\n[[2]]\n[[6]]\n", 1, "3");
    try c.expect(a, @This(), "[1]\n[3]\n\n[[2]]\n[[6]]\n", 2, "18");
    std.debug.assert(compare(try packet(a, "[[],[10]]"), try packet(a, "[[],10]")) == .eq);
}
