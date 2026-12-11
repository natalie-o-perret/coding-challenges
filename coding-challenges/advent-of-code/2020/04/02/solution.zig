const std = @import("std");
const day = @import("year").day04;
pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try day.solve(a, "byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678", 2) == 0);
    std.debug.assert(try day.solve(a, "byr:2000 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678", 2) == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try day.solve(a, input, 2)});
}
