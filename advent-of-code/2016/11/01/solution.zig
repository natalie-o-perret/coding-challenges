const std = @import("std");
const State = struct { key: u64, distance: usize };
fn safe(pairs: []const u8) bool {
    var generators: u8 = 0;
    for (pairs) |p| generators |= @as(u8, 1) << @intCast(p / 4);
    for (pairs) |p| {
        if (p / 4 != p % 4 and generators & (@as(u8, 1) << @intCast(p % 4)) != 0) return false;
    }
    return true;
}
fn key(e: u8, pairs: []u8) u64 {
    std.mem.sort(u8, pairs, {}, std.sort.asc(u8));
    var value: u64 = e;
    for (pairs, 0..) |p, i| value |= @as(u64, p) << @intCast(2 + 4 * i);
    return value;
}
fn solve(a: std.mem.Allocator, text: []const u8, extra: bool) !usize {
    var elements = std.StringHashMap([2]?u8).init(a);
    defer elements.deinit();
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    var floor: u8 = 0;
    while (lines.next()) |line| : (floor += 1) {
        if (floor >= 4) return error.InvalidFloor;
        var buffer: [128]u8 = undefined;
        const prefix = try std.fmt.bufPrint(&buffer, "The {s} floor contains ", .{([_][]const u8{ "first", "second", "third", "fourth" })[floor]});
        if (!std.mem.startsWith(u8, line, prefix)) return error.InvalidFloor;
        var words = std.mem.tokenizeAny(u8, line, " \t");
        var previous: []const u8 = "";
        while (words.next()) |raw| {
            const word = std.mem.trimEnd(u8, raw, ",.");
            const k: ?usize = if (std.mem.eql(u8, word, "generator")) 0 else if (std.mem.eql(u8, word, "microchip")) 1 else null;
            if (k) |index| {
                const name = if (index == 1) blk: {
                    if (!std.mem.endsWith(u8, previous, "-compatible")) return error.InvalidItem;
                    break :blk previous[0 .. previous.len - 11];
                } else previous;
                if (name.len == 0) return error.InvalidItem;
                for (name) |c| {
                    if (c < 'a' or c > 'z') return error.InvalidItem;
                }
                const entry = try elements.getOrPut(name);
                if (!entry.found_existing) entry.value_ptr.* = .{ null, null };
                if (entry.value_ptr[index] != null) return error.DuplicateItem;
                entry.value_ptr[index] = floor;
            }
            previous = word;
        }
    }
    if (floor != 4 or elements.count() == 0) return error.InvalidFloor;
    const n = elements.count() + @as(usize, if (extra) 2 else 0);
    if (n > 15) return error.StateTooLarge;
    var initial: [15]u8 = undefined;
    var count: usize = 0;
    var it = elements.valueIterator();
    while (it.next()) |p| {
        initial[count] = 4 * (p[0] orelse return error.IncompletePair) + (p[1] orelse return error.IncompletePair);
        count += 1;
    }
    if (extra) {
        initial[count] = 0;
        initial[count + 1] = 0;
    }
    if (!safe(initial[0..n])) return error.UnsafeInitialState;
    const start = key(0, initial[0..n]);
    var seen = std.AutoHashMap(u64, void).init(a);
    defer seen.deinit();
    try seen.put(start, {});
    var queue: std.ArrayList(State) = .empty;
    defer queue.deinit(a);
    try queue.append(a, .{ .key = start, .distance = 0 });
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const state = queue.items[head];
        const e: u8 = @intCast(state.key & 3);
        var pairs: [15]u8 = undefined;
        var items: [30]usize = undefined;
        var item_count: usize = 0;
        var below = false;
        var done = true;
        for (0..n) |i| {
            const p: u8 = @intCast((state.key >> @intCast(2 + 4 * i)) & 15);
            pairs[i] = p;
            if (p != 15) done = false;
            if (p / 4 == e) {
                items[item_count] = 2 * i;
                item_count += 1;
            }
            if (p % 4 == e) {
                items[item_count] = 2 * i + 1;
                item_count += 1;
            }
            if (p / 4 < e or p % 4 < e) below = true;
        }
        if (done) return state.distance;
        for ([_]i16{ @as(i16, e) - 1, @as(i16, e) + 1 }) |dest| {
            if (dest < 0 or dest > 3 or (dest < e and !below)) continue;
            for (0..item_count) |x| {
                for (x..item_count) |y| {
                    var moved = pairs;
                    for ([_]usize{ x, y }, 0..) |which, turn| {
                        if (turn == 1 and x == y) continue;
                        const item = items[which];
                        moved[item / 2] = @intCast(@as(i16, moved[item / 2]) + (dest - e) * @as(i16, if (item % 2 == 0) 4 else 1));
                    }
                    if (!safe(moved[0..n])) continue;
                    const next = key(@intCast(dest), moved[0..n]);
                    const entry = try seen.getOrPut(next);
                    if (!entry.found_existing) try queue.append(a, .{ .key = next, .distance = state.distance + 1 });
                }
            }
        }
    }
    return error.NoSolution;
}
pub fn main(init: std.process.Init) !void {
    const sample = "The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.\nThe second floor contains a hydrogen generator.\nThe third floor contains a lithium generator.\nThe fourth floor contains nothing relevant.";
    std.debug.assert(try solve(init.gpa, sample, false) == 11);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    const cwd = try std.Io.Dir.cwd().realPathFileAlloc(init.io, ".", init.gpa);
    defer init.gpa.free(cwd);
    var buffer: [128]u8 = undefined;
    try std.Io.File.stdout().writeStreamingAll(init.io, try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try solve(init.gpa, text, std.mem.eql(u8, std.fs.path.basename(cwd), "02"))}));
}
