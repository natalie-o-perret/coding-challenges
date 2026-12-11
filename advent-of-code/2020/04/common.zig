const std = @import("std");
const Fields = std.StringHashMap([]const u8);
const required = [_][]const u8{ "byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid" };
fn digits(s: []const u8) bool {
    if (s.len == 0) return false;
    for (s) |c| if (!std.ascii.isDigit(c)) return false;
    return true;
}
fn number(s: []const u8, lo: i64, hi: i64) bool {
    if (!digits(s)) return false;
    const n = std.fmt.parseInt(i64, s, 10) catch return false;
    return n >= lo and n <= hi;
}
fn valid(p: *const Fields) bool {
    for ([_][]const u8{ "byr", "iyr", "eyr" }, [_][2]i64{ .{ 1920, 2002 }, .{ 2010, 2020 }, .{ 2020, 2030 } }) |key, bounds| {
        const v = p.get(key).?;
        if (v.len != 4 or !number(v, bounds[0], bounds[1])) return false;
    }
    const h = p.get("hgt").?;
    if (h.len < 3) return false;
    const unit = h[h.len - 2 ..];
    if (std.mem.eql(u8, unit, "cm")) {
        if (!number(h[0 .. h.len - 2], 150, 193)) return false;
    } else if (std.mem.eql(u8, unit, "in")) {
        if (!number(h[0 .. h.len - 2], 59, 76)) return false;
    } else return false;
    const hair = p.get("hcl").?;
    if (hair.len != 7 or hair[0] != '#') return false;
    for (hair[1..]) |c| if (!std.ascii.isDigit(c) and !(c >= 'a' and c <= 'f')) return false;
    var eye = false;
    for ([_][]const u8{ "amb", "blu", "brn", "gry", "grn", "hzl", "oth" }) |e| {
        if (std.mem.eql(u8, e, p.get("ecl").?)) eye = true;
    }
    const pid = p.get("pid").?;
    return eye and pid.len == 9 and digits(pid);
}
fn count(p: *const Fields, part: usize) i64 {
    for (required) |key| if (!p.contains(key)) return 0;
    return @intFromBool(part == 1 or valid(p));
}
pub fn solve(a: std.mem.Allocator, source: []const u8, part: usize) !i64 {
    var p = Fields.init(a);
    defer p.deinit();
    var total: i64 = 0;
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |line| {
        if (std.mem.trim(u8, line, " \t\r").len == 0) {
            total += count(&p, part);
            p.clearRetainingCapacity();
        } else {
            var tokens = std.mem.tokenizeAny(u8, line, " \t\r");
            while (tokens.next()) |t| {
                const colon = std.mem.indexOfScalar(u8, t, ':') orelse return error.InvalidField;
                const key = t[0..colon];
                const value = t[colon + 1 ..];
                var known = std.mem.eql(u8, key, "cid");
                for (required) |k| {
                    if (std.mem.eql(u8, key, k)) known = true;
                }
                if (!known or value.len == 0 or std.mem.indexOfScalar(u8, value, ':') != null or p.contains(key)) return error.InvalidField;
                try p.put(key, value);
            }
        }
    }
    return total + count(&p, part);
}
