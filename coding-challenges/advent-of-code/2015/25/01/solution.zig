const std = @import("std");

fn positive(text: []const u8) !u64 {
    if (text.len == 0) return error.MissingCoordinate;
    for (text) |c| {
        if (!std.ascii.isDigit(c)) return error.ExpectedPositiveInteger;
    }
    const value = try std.fmt.parseInt(u64, text, 10);
    if (value == 0) return error.CoordinatesMustBePositive;
    return value;
}

fn parse(allocator: std.mem.Allocator, text: []const u8) ![2]u64 {
    var pair = std.mem.tokenizeAny(u8, text, &std.ascii.whitespace);
    if (pair.next()) |first| {
        if (pair.next()) |second| {
            if (pair.next() == null) {
                const row = positive(first) catch 0;
                const column = positive(second) catch 0;
                if (row != 0 and column != 0) return .{ row, column };
            }
        }
    }
    const normalized = try allocator.dupe(u8, text);
    defer allocator.free(normalized);
    for (normalized) |*c| {
        c.* = std.ascii.toLower(c.*);
        if (!std.ascii.isAlphanumeric(c.*) and c.* != '-' and c.* != '+') c.* = ' ';
    }
    var words = std.mem.tokenizeScalar(u8, normalized, ' ');
    var row: ?u64 = null;
    var column: ?u64 = null;
    while (words.next()) |word| {
        const destination = if (std.mem.eql(u8, word, "row")) &row else if (std.mem.eql(u8, word, "column")) &column else continue;
        if (destination.* != null) return error.DuplicateCoordinate;
        destination.* = try positive(words.next() orelse return error.MissingCoordinate);
    }
    return .{ row orelse return error.MissingRow, column orelse return error.MissingColumn };
}

fn code(row: u64, column: u64) !u64 {
    if (row == 0 or column == 0) return error.CoordinatesMustBePositive;
    const diagonal = @as(u256, row) + column - 2;
    var index = diagonal * (diagonal + 1) / 2 + column - 1;
    var base: u64 = 252533;
    var result: u64 = 1;
    while (index != 0) : (index /= 2) {
        if (index % 2 == 1) result = result * base % 33554393;
        base = base * base % 33554393;
    }
    return 20151125 * result % 33554393;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    std.debug.assert(try code(1, 1) == 20151125);
    std.debug.assert(try code(2, 1) == 31916031);
    std.debug.assert(try code(1, 2) == 18749137);
    std.debug.assert(try code(6, 6) == 27995004);
    std.debug.assert(std.meta.eql(try parse(allocator, "row 6, column 6"), [2]u64{ 6, 6 }));
    std.debug.assert(std.meta.eql(try parse(allocator, " 2\n1 "), [2]u64{ 2, 1 }));
    std.debug.assert(std.meta.eql(try parse(allocator, "Ignore 17: column 2, row 1."), [2]u64{ 1, 2 }));
    for ([_][]const u8{ "", "0 1", "-1 2", "1 2 3", "row 1", "row -1, column 2", "row 1, column 0", "row 1, row 2, column 3", "row 1x, column 2" }) |invalid| {
        if (parse(allocator, invalid)) |_| return error.ExpectedFailure else |_| {}
    }
    if (code(0, 1)) |_| return error.ExpectedFailure else |_| {}
    if (code(1, 0)) |_| return error.ExpectedFailure else |_| {}
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .unlimited);
    defer allocator.free(input);
    const coordinates = try parse(allocator, input);
    var buffer: [128]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    try stdout.interface.print("Zig: {d}\n", .{try code(coordinates[0], coordinates[1])});
    try stdout.interface.flush();
}
