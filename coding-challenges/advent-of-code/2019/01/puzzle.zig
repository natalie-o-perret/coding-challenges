const std = @import("std");
const Allocator = std.mem.Allocator;
fn fuelTotal(text: []const u8, part: u8) !i64 {
    var tokens = std.mem.tokenizeAny(u8, text, " \r\n\t");
    var total: i64 = 0;
    while (tokens.next()) |token| {
        const mass = try std.fmt.parseInt(i64, token, 10);
        if (mass < 0) return error.NegativeMass;
        var fuel: i64 = @divTrunc(mass, 3) - 2;
        total += if (part == 1) fuel else @max(0, fuel);
        while (part == 2 and fuel > 0) {
            fuel = @max(0, @divTrunc(fuel, 3) - 2);
            total += fuel;
        }
    }
    return total;
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try fuelTotal(text, part)});
}
pub fn check(_: Allocator) !void {
    std.debug.assert(try fuelTotal("12 14 1969 100756", 1) == 34241);
    std.debug.assert(try fuelTotal("12 14 1969 100756", 2) == 51316);
    std.debug.assert(try fuelTotal("0 2", 2) == 0);
    std.debug.assert(try fuelTotal("2", 1) == -2);
}
