const std = @import("std");
const intcode = @import("year").intcode;
const Allocator = std.mem.Allocator;
fn alarm(a: Allocator, program: []const i64, noun: i64, verb: i64) !i64 {
    var vm = try intcode.Vm.init(a, program);
    defer vm.deinit();
    try vm.write(1, noun);
    try vm.write(2, verb);
    while (true) switch (try vm.run()) {
        .halted => return vm.read(0),
        .blocked => return error.UnexpectedInput,
        .output, .running => {},
    };
}
fn search(a: Allocator, program: []const i64, target: i64) !i64 {
    var noun: i64 = 0;
    while (noun < 100) : (noun += 1) {
        var verb: i64 = 0;
        while (verb < 100) : (verb += 1) {
            if (try alarm(a, program, noun, verb) == target) return 100 * noun + verb;
        }
    }
    return error.NoNounAndVerb;
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    const p = try intcode.parse(a, text);
    defer a.free(p);
    const answer = if (part == 1) try alarm(a, p, 12, 2) else try search(a, p, 19690720);
    return std.fmt.allocPrint(a, "{d}", .{answer});
}
pub fn check(a: Allocator) !void {
    try intcode.selfTest(a);
    std.debug.assert(try alarm(a, &.{ 1, 0, 0, 0, 99 }, 0, 0) == 2);
    std.debug.assert(try search(a, &.{ 1, 0, 0, 0, 99 }, 2) == 0);
}
