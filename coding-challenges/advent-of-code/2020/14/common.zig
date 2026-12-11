const std = @import("std");
const Cube = struct { fixed: u64, bits: u64 };
const Write = struct { cube: Cube, value: u64 };
fn volume(f: u64) i128 {
    return @as(i128, 1) << @as(u7, @intCast(36 - @popCount(f)));
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part: u8) !i128 {
    var mask: ?[]const u8 = null;
    var memory = std.AutoHashMap(u64, u64).init(a);
    defer memory.deinit();
    var writes: std.ArrayList(Write) = .empty;
    defer writes.deinit(a);
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, source, "\r\n"), '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (std.mem.startsWith(u8, line, "mask = ")) {
            const s = line[7..];
            if (s.len != 36) return error.InvalidMask;
            for (s) |c| if (c != 'X' and c != '0' and c != '1') return error.InvalidMask;
            mask = s;
            continue;
        }
        if (!std.mem.startsWith(u8, line, "mem[")) return error.InvalidInstruction;
        const close = std.mem.indexOf(u8, line, "] = ") orelse return error.InvalidWrite;
        const at = line[4..close];
        const vt = line[close + 4 ..];
        if (at.len == 0 or vt.len == 0) return error.InvalidWrite;
        for (at) |c| if (!std.ascii.isDigit(c)) return error.InvalidWrite;
        for (vt) |c| if (!std.ascii.isDigit(c)) return error.InvalidWrite;
        const address = try std.fmt.parseInt(u36, at, 10);
        const value = try std.fmt.parseInt(u36, vt, 10);
        var ones: u64 = 0;
        var fixed: u64 = 0;
        var keep: u64 = 0;
        for (mask orelse return error.MissingMask) |c| {
            ones = (ones << 1) | @intFromBool(c == '1');
            fixed = (fixed << 1) | @intFromBool(c != 'X');
            keep = (keep << 1) | @intFromBool(c != '0');
        }
        if (part == 1) {
            try memory.put(address, (@as(u64, value) & keep) | ones);
        } else try writes.append(a, .{ .cube = .{ .fixed = fixed, .bits = (@as(u64, address) | ones) & fixed }, .value = value });
    }
    if (mask == null) return error.MissingMask;
    var total: i128 = 0;
    if (part == 1) {
        var it = memory.valueIterator();
        while (it.next()) |v| total = try std.math.add(i128, total, v.*);
        return total;
    }
    var covered = std.AutoHashMap(Cube, i128).init(a);
    defer covered.deinit();
    var index = writes.items.len;
    while (index > 0) {
        index -= 1;
        const w = writes.items[index];
        var size = volume(w.cube.fixed);
        var updates = std.AutoHashMap(Cube, i128).init(a);
        defer updates.deinit();
        try updates.put(w.cube, 1);
        var it = covered.iterator();
        while (it.next()) |entry| {
            const c = entry.key_ptr.*;
            const sign = entry.value_ptr.*;
            if ((w.cube.bits ^ c.bits) & w.cube.fixed & c.fixed != 0) continue;
            const cube = Cube{ .fixed = w.cube.fixed | c.fixed, .bits = w.cube.bits | c.bits };
            size = try std.math.sub(i128, size, try std.math.mul(i128, sign, volume(cube.fixed)));
            try updates.put(cube, try std.math.sub(i128, updates.get(cube) orelse 0, sign));
        }
        total = try std.math.add(i128, total, try std.math.mul(i128, @intCast(w.value), size));
        var changes = updates.iterator();
        while (changes.next()) |e| {
            const n = try std.math.add(i128, covered.get(e.key_ptr.*) orelse 0, e.value_ptr.*);
            if (n == 0) {
                _ = covered.remove(e.key_ptr.*);
            } else try covered.put(e.key_ptr.*, n);
        }
    }
    return total;
}
pub fn check(a: std.mem.Allocator) !void {
    std.debug.assert(try solve(a, "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXX1XXXX0X\nmem[8] = 11\nmem[7] = 101\nmem[8] = 0", 1) == 165);
    std.debug.assert(try solve(a, "mask = 000000000000000000000000000000X1001X\nmem[42] = 100\nmask = 00000000000000000000000000000000X0XX\nmem[26] = 1", 2) == 208);
    std.debug.assert(try solve(a, "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX\nmem[0] = 2", 2) == 137438953472);
}
