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

fn racePoints(allocator: std.mem.Allocator, racers: []const Racer, seconds: i64) ![]i64 {
    if (seconds < 0 or racers.len == 0) return error.InvalidRace;
    for (racers) |racer| {
        if (racer.speed < 0 or racer.flying <= 0 or racer.resting < 0) return error.InvalidRace;
    }
    const points = try allocator.alloc(i64, racers.len);
    @memset(points, 0);
    var second: i64 = 1;
    while (second <= seconds) : (second += 1) {
        var lead: i64 = 0;
        for (racers) |racer| lead = @max(lead, distance(racer, second));
        for (racers, points) |racer, *point| {
            if (distance(racer, second) == lead) point.* += 1;
        }
    }
    return points;
}

pub fn main(init: std.process.Init) !void {
    const sample = try parse(init.gpa, "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.");
    defer init.gpa.free(sample);
    for ([_]i64{ 1000, 2503, 0 }, [_][2]i64{ .{ 312, 689 }, .{ 945, 1564 }, .{ 0, 0 } }) |seconds, expected| {
        const points = try racePoints(init.gpa, sample, seconds);
        defer init.gpa.free(points);
        std.debug.assert(std.mem.eql(i64, points, &expected));
    }
    const tied = try racePoints(init.gpa, &.{ .{ .speed = 2, .flying = 1, .resting = 1 }, .{ .speed = 2, .flying = 1, .resting = 1 } }, 5);
    defer init.gpa.free(tied);
    std.debug.assert(std.mem.eql(i64, tied, &.{ 5, 5 }));
    try std.testing.expectError(error.InvalidRace, racePoints(init.gpa, &.{}, 1));
    try std.testing.expectError(error.InvalidRace, racePoints(init.gpa, sample, -1));
    try std.testing.expectError(error.InvalidRace, racePoints(init.gpa, &.{.{ .speed = 1, .flying = 0, .resting = 1 }}, 1));

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);
    const racers = try parse(init.gpa, input);
    defer init.gpa.free(racers);
    const points = try racePoints(init.gpa, racers, 2503);
    defer init.gpa.free(points);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{std.mem.max(i64, points)});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
