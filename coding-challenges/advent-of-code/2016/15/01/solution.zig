const std = @import("std");
fn gcd(a: u64, b: u64) u64 {
    return if (b == 0) a else gcd(b, a % b);
}
fn solve(text: []const u8, extra: bool) !u64 {
    var time: u64 = 0;
    var step: u64 = 1;
    var i: u64 = 0;
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |line| {
        var fields = std.mem.tokenizeAny(u8, line, " \t");
        if (!std.mem.eql(u8, fields.next() orelse return error.InvalidDisc, "Disc")) return error.InvalidDisc;
        const id = fields.next() orelse return error.InvalidDisc;
        if (id.len < 2 or id[0] != '#') return error.InvalidDisc;
        i += 1;
        if (try std.fmt.parseInt(u64, id[1..], 10) != i) return error.InvalidDisc;
        if (!std.mem.eql(u8, fields.next() orelse return error.InvalidDisc, "has")) return error.InvalidDisc;
        const size = try std.fmt.parseInt(u64, fields.next() orelse return error.InvalidDisc, 10);
        for ([_][]const u8{ "positions;", "at", "time=0,", "it", "is", "at", "position" }) |word| {
            if (!std.mem.eql(u8, fields.next() orelse return error.InvalidDisc, word)) return error.InvalidDisc;
        }
        const last = fields.next() orelse return error.InvalidDisc;
        if (last.len < 2 or last[last.len - 1] != '.' or fields.next() != null) return error.InvalidDisc;
        const pos = try std.fmt.parseInt(u64, last[0 .. last.len - 1], 10);
        if (size == 0 or pos >= size) return error.InvalidDisc;
        const d = gcd(step, size);
        if ((time + i + pos) % d != 0) return error.NoSolution;
        while ((time + i + pos) % size != 0) time += step;
        step = step / d * size;
    }
    if (i == 0) return error.InvalidDisc;
    if (extra) {
        const d = gcd(step, 11);
        if ((time + i + 1) % d != 0) return error.NoSolution;
        while ((time + i + 1) % 11 != 0) time += step;
    }
    return time;
}
pub fn main(init: std.process.Init) !void {
    const sample = "Disc #1 has 5 positions; at time=0, it is at position 4.\nDisc #2 has 2 positions; at time=0, it is at position 1.";
    std.debug.assert(try solve(sample, false) == 5);
    std.debug.assert(try solve(sample, true) == 85);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const cwd = try std.Io.Dir.cwd().realPathFileAlloc(init.io, ".", init.gpa);
    defer init.gpa.free(cwd);
    var buffer: [128]u8 = undefined;
    try std.Io.File.stdout().writeStreamingAll(init.io, try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try solve(input, std.mem.eql(u8, std.fs.path.basename(cwd), "02"))}));
}
