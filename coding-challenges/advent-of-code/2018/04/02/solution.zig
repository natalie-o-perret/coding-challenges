const std = @import("std");
const Event = struct { stamp: []const u8, text: []const u8, hour: u8, minute: u8 };
const Guard = struct { id: i64, counts: [60]i64 = @splat(0) };
const sample = "[1518-11-03 00:09] wakes up\n[1518-11-01 00:00] Guard #10 begins shift\n[1518-11-01 00:05] falls asleep\n[1518-11-01 00:07] wakes up\n[1518-11-02 00:00] Guard #99 begins shift\n[1518-11-02 00:08] falls asleep\n[1518-11-02 00:09] wakes up\n[1518-11-03 00:00] Guard #99 begins shift\n[1518-11-03 00:08] falls asleep";
fn number(s: []const u8) !u32 {
    if (s.len == 0) return error.InvalidNumber;
    for (s) |c| if (!std.ascii.isDigit(c)) {
        return error.InvalidNumber;
    };
    return std.fmt.parseInt(u32, s, 10);
}
fn less(_: void, a: Event, b: Event) bool {
    return std.mem.lessThan(u8, a.stamp, b.stamp);
}
fn solve(a: std.mem.Allocator, source: []const u8, part: u8) !i64 {
    var events: std.array_list.Managed(Event) = .init(a);
    defer events.deinit();
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const l = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (l.len == 0) continue;
        if (l.len < 20 or l[0] != '[' or l[5] != '-' or l[8] != '-' or l[11] != ' ' or l[14] != ':' or !std.mem.eql(u8, l[17..19], "] ")) return error.InvalidEvent;
        const year = try number(l[1..5]);
        const month = try number(l[6..8]);
        const day = try number(l[9..11]);
        const hour = try number(l[12..14]);
        const minute = try number(l[15..17]);
        const leap = year % 4 == 0 and (year % 100 != 0 or year % 400 == 0);
        const days = [_]u32{ 31, if (leap) 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };
        if (year == 0 or month < 1 or month > 12 or day < 1 or day > days[month - 1] or hour > 23 or minute > 59) return error.InvalidDate;
        try events.append(.{ .stamp = l[1..17], .text = l[19..], .hour = @intCast(hour), .minute = @intCast(minute) });
    }
    if (events.items.len == 0) return error.MissingEvents;
    std.mem.sort(Event, events.items, {}, less);
    var guards: std.array_list.Managed(Guard) = .init(a);
    defer guards.deinit();
    var guard: ?usize = null;
    var asleep: ?Event = null;
    var previous: []const u8 = "";
    for (events.items) |e| {
        if (std.mem.eql(u8, previous, e.stamp)) return error.DuplicateTimestamp;
        previous = e.stamp;
        if (std.mem.startsWith(u8, e.text, "Guard #") and std.mem.endsWith(u8, e.text, " begins shift")) {
            if (asleep != null) return error.InvalidShift;
            const id = try number(e.text[7 .. e.text.len - 13]);
            if (id == 0 or id > 1000000000) return error.InvalidGuard;
            guard = null;
            for (guards.items, 0..) |g, i| {
                if (g.id == id) {
                    guard = i;
                    break;
                }
            }
            if (guard == null) {
                guard = guards.items.len;
                try guards.append(.{ .id = id });
            }
        } else if (std.mem.eql(u8, e.text, "falls asleep")) {
            if (guard == null or asleep != null or e.hour != 0) return error.InvalidSleep;
            asleep = e;
        } else if (std.mem.eql(u8, e.text, "wakes up")) {
            const start = asleep orelse return error.InvalidWake;
            if (e.hour != 0 or !std.mem.eql(u8, start.stamp[0..10], e.stamp[0..10]) or start.minute >= e.minute) return error.InvalidWake;
            for (start.minute..e.minute) |m| guards.items[guard.?].counts[m] += 1;
            asleep = null;
        } else return error.InvalidEvent;
    }
    if (asleep != null) return error.UnfinishedSleep;
    var selected: usize = 0;
    var total: i64 = -1;
    for (guards.items, 0..) |g, i| {
        var sum: i64 = 0;
        for (g.counts) |c| sum += c;
        if (sum > total or (sum == total and g.id < guards.items[selected].id)) {
            selected = i;
            total = sum;
        }
    }
    var best: i64 = -1;
    var best_id: i64 = std.math.maxInt(i64);
    var minute: i64 = 0;
    for (guards.items, 0..) |g, i| {
        if (part == 1 and i != selected) continue;
        for (g.counts, 0..) |c, m| {
            if (c > best or (c == best and g.id < best_id)) {
                best = c;
                best_id = g.id;
                minute = @intCast(m);
            }
        }
    }
    return best_id * minute;
}
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, sample, 2) == 792);
    std.debug.assert(try solve(a, "[1518-01-01 00:00] Guard #1 begins shift", 2) == 0);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input, 2)});
}
