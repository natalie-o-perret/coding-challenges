const std = @import("std");
const Racer = struct { speed: i64, flying: i64, resting: i64 };

fn parse(allocator: std.mem.Allocator, source: []const u8) ![]Racer {
    var racers: std.ArrayList(Racer) = .empty;
    errdefer racers.deinit(allocator);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |line| {
        if (std.mem.trim(u8, line, " \t\r").len == 0) continue;
        var words = std.mem.tokenizeAny(u8, line, " \t\r");
        var fields: [15][]const u8 = undefined;
        for (&fields) |*field| field.* = words.next() orelse return error.InvalidReindeer;
        if (words.next() != null) return error.InvalidReindeer;
        const expected = [_]?[]const u8{ null, "can", "fly", null, "km/s", "for", null, "seconds,", "but", "then", "must", "rest", "for", null, "seconds." };
        for (fields, expected) |field, token| {
            if (token) |value| if (!std.mem.eql(u8, field, value)) return error.InvalidReindeer;
        }
        try racers.append(allocator, .{
            .speed = try std.fmt.parseInt(i64, fields[3], 10),
            .flying = try std.fmt.parseInt(i64, fields[6], 10),
            .resting = try std.fmt.parseInt(i64, fields[13], 10),
        });
    }
    return racers.toOwnedSlice(allocator);
}

fn distance(racer: Racer, seconds: i64) i64 {
    const cycle = racer.flying + racer.resting;
    return racer.speed * (@divTrunc(seconds, cycle) * racer.flying + @min(racer.flying, @mod(seconds, cycle)));
}

fn winningDistance(racers: []const Racer, seconds: i64) !i64 {
    if (seconds < 0 or racers.len == 0) return error.InvalidRace;
    var best: i64 = 0;
    for (racers) |racer| {
        if (racer.speed < 0 or racer.flying <= 0 or racer.resting < 0) return error.InvalidRace;
        best = @max(best, distance(racer, seconds));
    }
    return best;
}

pub fn main(init: std.process.Init) !void {
    const sample = try parse(init.gpa, "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.");
    defer init.gpa.free(sample);
    std.debug.assert(try winningDistance(sample, 1000) == 1120);
    std.debug.assert(try winningDistance(sample, 2503) == 2660);
    std.debug.assert(try winningDistance(sample, 0) == 0);
    std.debug.assert(distance(sample[0], 10) == 140 and distance(sample[0], 137) == 140);
    std.debug.assert(try winningDistance(&.{.{ .speed = 2, .flying = 1, .resting = 0 }}, 3) == 6);
    try std.testing.expectError(error.InvalidRace, winningDistance(&.{}, 1));
    try std.testing.expectError(error.InvalidRace, winningDistance(sample, -1));
    try std.testing.expectError(error.InvalidRace, winningDistance(&.{.{ .speed = 1, .flying = 0, .resting = 1 }}, 1));

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);
    const racers = try parse(init.gpa, input);
    defer init.gpa.free(racers);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try winningDistance(racers, 2503)});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
