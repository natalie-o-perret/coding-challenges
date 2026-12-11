const std = @import("std");
fn matches(t: []const []const u8, pattern: []const []const u8) bool {
    if (t.len != pattern.len) return false;
    for (t, pattern) |v, p| {
        if (!std.mem.eql(u8, p, "*") and !std.mem.eql(u8, v, p)) return false;
    }
    return true;
}
fn index(v: []const u8, n: usize) !usize {
    const i = try std.fmt.parseInt(usize, v, 10);
    if (i >= n) return error.IndexOutOfBounds;
    return i;
}
fn rotate(a: std.mem.Allocator, s: []const u8, n: usize) ![]u8 {
    const r = n % s.len;
    const result = try a.alloc(u8, s.len);
    @memcpy(result[0..r], s[s.len - r ..]);
    @memcpy(result[r..], s[0 .. s.len - r]);
    return result;
}
fn apply(a: std.mem.Allocator, s: []const u8, line: []const u8, inverse: bool) anyerror![]u8 {
    var tokens: std.ArrayList([]const u8) = .empty;
    var iter = std.mem.tokenizeAny(u8, line, " \t");
    while (iter.next()) |t| try tokens.append(a, t);
    const t = tokens.items;
    const out = try a.dupe(u8, s);
    if (matches(t, &.{ "swap", "position", "*", "with", "position", "*" })) {
        const x = try index(t[2], s.len);
        const y = try index(t[5], s.len);
        std.mem.swap(u8, &out[x], &out[y]);
    } else if (matches(t, &.{ "swap", "letter", "*", "with", "letter", "*" })) {
        if (t[2].len != 1 or t[5].len != 1 or std.mem.indexOf(u8, s, t[2]) == null or std.mem.indexOf(u8, s, t[5]) == null) return error.UnknownLetter;
        for (out) |*c| {
            if (c.* == t[2][0]) {
                c.* = t[5][0];
            } else if (c.* == t[5][0]) {
                c.* = t[2][0];
            }
        }
    } else if (t.len == 4 and std.mem.eql(u8, t[0], "rotate") and (std.mem.eql(u8, t[1], "left") or std.mem.eql(u8, t[1], "right")) and (std.mem.eql(u8, t[3], "step") or std.mem.eql(u8, t[3], "steps"))) {
        const n = (try std.fmt.parseInt(usize, t[2], 10)) % s.len;
        return rotate(a, s, if (std.mem.eql(u8, t[1], "left") != inverse) s.len - n else n);
    } else if (matches(t, &.{ "rotate", "based", "on", "position", "of", "letter", "*" })) {
        if (t[6].len != 1) return error.UnknownLetter;
        const i = std.mem.indexOf(u8, s, t[6]) orelse return error.UnknownLetter;
        if (!inverse) return rotate(a, s, 1 + i + @intFromBool(i >= 4));
        var candidate: ?[]u8 = null;
        for (0..s.len) |r| {
            const p = try rotate(a, s, r);
            const forward = try apply(a, p, line, false);
            if (std.mem.eql(u8, forward, s)) {
                if (candidate) |previous| {
                    if (!std.mem.eql(u8, previous, p)) return error.AmbiguousInversion;
                } else {
                    candidate = p;
                }
            }
        }
        return candidate orelse error.ImpossibleInversion;
    } else if (matches(t, &.{ "reverse", "positions", "*", "through", "*" })) {
        const x = try index(t[2], s.len);
        const y = try index(t[4], s.len);
        if (x > y) return error.ReversedBounds;
        std.mem.reverse(u8, out[x .. y + 1]);
    } else if (matches(t, &.{ "move", "position", "*", "to", "position", "*" })) {
        var x = try index(t[2], s.len);
        var y = try index(t[5], s.len);
        if (inverse) std.mem.swap(usize, &x, &y);
        const c = out[x];
        if (x < y) {
            std.mem.copyForwards(u8, out[x..y], out[x + 1 .. y + 1]);
        } else if (x > y) {
            std.mem.copyBackwards(u8, out[y + 1 .. x + 1], out[y..x]);
        }
        out[y] = c;
    } else {
        return error.InvalidInstruction;
    }
    return out;
}
fn solve(a: std.mem.Allocator, source: []const u8, password: []const u8, inverse: bool) ![]u8 {
    if (password.len == 0) return error.InvalidPassword;
    for (password, 0..) |c, i| if (c > 127 or std.mem.indexOfScalar(u8, password[0..i], c) != null) return error.InvalidPassword;
    var arena = std.heap.ArenaAllocator.init(a);
    defer arena.deinit();
    const alloc = arena.allocator();
    var lines: std.ArrayList([]const u8) = .empty;
    var iter = std.mem.splitScalar(u8, source, '\n');
    while (iter.next()) |raw| {
        const line = std.mem.trim(u8, raw, &std.ascii.whitespace);
        if (line.len > 0) try lines.append(alloc, line);
    }
    if (inverse) std.mem.reverse([]const u8, lines.items);
    var s = password;
    for (lines.items) |line| s = try apply(alloc, s, line, inverse);
    return a.dupe(u8, s);
}
pub fn main(init: std.process.Init) !void {
    const sample = try solve(init.gpa, "swap position 0 with position 7\nmove position 1 to position 6", "abcdefgh", false);
    defer init.gpa.free(sample);
    std.debug.assert(std.mem.eql(u8, sample, "hcdefgba"));
    const op = "rotate based on position of letter d";
    const forward = try solve(init.gpa, op, "abcdefgh", false);
    defer init.gpa.free(forward);
    const back = try solve(init.gpa, op, forward, true);
    defer init.gpa.free(back);
    std.debug.assert(std.mem.eql(u8, back, "abcdefgh"));
    try std.testing.expectError(error.AmbiguousInversion, solve(init.gpa, "rotate based on position of letter a", "abcde", true));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const answer = try solve(init.gpa, input, "abcdefgh", false);
    defer init.gpa.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
