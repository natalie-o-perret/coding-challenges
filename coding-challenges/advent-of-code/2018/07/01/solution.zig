const std = @import("std");
pub const Answer = struct { order: [26]u8 = undefined, len: usize = 0, time: u64 = 0 };
pub fn solve(source: []const u8, workers: usize, base: u64) !Answer {
    if (workers == 0) return error.NoWorkers;
    var exists = [_]bool{false} ** 26;
    var done = [_]bool{false} ** 26;
    var active = [_]bool{false} ** 26;
    var ends = [_]u64{0} ** 26;
    var deps = [_]u32{0} ** 26;
    var count: usize = 0;
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        if (raw.len == 0 and lines.peek() == null) break;
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len != 48 or !std.ascii.isUpper(line[5]) or !std.ascii.isUpper(line[36])) return error.InvalidDependency;
        var buffer: [48]u8 = undefined;
        const expected = try std.fmt.bufPrint(&buffer, "Step {c} must be finished before step {c} can begin.", .{ line[5], line[36] });
        if (!std.mem.eql(u8, line, expected)) return error.InvalidDependency;
        const a = line[5] - 'A';
        const b = line[36] - 'A';
        for ([_]usize{ a, b }) |n| {
            if (!exists[n]) {
                exists[n] = true;
                count += 1;
            }
        }
        deps[b] |= @as(u32, 1) << @intCast(a);
    }
    var answer: Answer = .{};
    var mask: u32 = 0;
    var running: usize = 0;
    while (answer.len < count) {
        for (0..26) |n| {
            if (exists[n] and !done[n] and !active[n] and deps[n] & ~mask == 0 and running < workers) {
                ends[n] = try std.math.add(u64, try std.math.add(u64, answer.time, base), n + 1);
                active[n] = true;
                running += 1;
            }
        }
        if (running == 0) return error.DependencyCycle;
        var next: u64 = std.math.maxInt(u64);
        for (0..26) |n| {
            if (active[n]) {
                next = @min(next, ends[n]);
            }
        }
        answer.time = next;
        for (0..26) |n| {
            if (active[n] and ends[n] == next) {
                active[n] = false;
                done[n] = true;
                running -= 1;
                mask |= @as(u32, 1) << @intCast(n);
                answer.order[answer.len] = @as(u8, @intCast(n)) + 'A';
                answer.len += 1;
            }
        }
    }
    return answer;
}
pub fn checks() !void {
    const sample = "Step C must be finished before step A can begin.\nStep C must be finished before step F can begin.\nStep A must be finished before step B can begin.\nStep A must be finished before step D can begin.\nStep B must be finished before step E can begin.\nStep D must be finished before step E can begin.\nStep F must be finished before step E can begin.";
    const one = try solve(sample, 1, 0);
    std.debug.assert(std.mem.eql(u8, one.order[0..one.len], "CABDFE"));
    std.debug.assert((try solve(sample, 2, 0)).time == 15);
    const simultaneous = "Step A must be finished before step D can begin.\nStep B must be finished before step C can begin.\nStep D must be finished before step E can begin.\nStep C must be finished before step E can begin.";
    std.debug.assert((try solve(simultaneous, 2, 0)).time == 10);
    std.debug.assert(if (solve("Step A must be finished before step A can begin.", 1, 0)) |_| false else |err| err == error.DependencyCycle);
}
pub fn main(init: std.process.Init) !void {
    try checks();
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const answer = try solve(input, 1, 0);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {s}\n", .{answer.order[0..answer.len]});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
