const std = @import("std");
const intcode = @import("year").intcode;
const Allocator = std.mem.Allocator;
fn signal(a: Allocator, program: []const i64, phases: []const i64, feedback: bool) !i64 {
    if (!feedback) {
        var value: i64 = 0;
        for (phases) |phase| {
            const out = try intcode.execute(a, program, &.{ phase, value });
            defer a.free(out);
            if (out.len == 0) return error.NoOutput;
            value = out[out.len - 1];
        }
        return value;
    }
    var machines: [5]intcode.Vm = undefined;
    var initialized: usize = 0;
    defer for (machines[0..initialized]) |*vm| vm.deinit();
    for (phases, 0..) |phase, i| {
        machines[i] = try intcode.Vm.init(a, program);
        initialized += 1;
        try machines[i].push(phase);
    }
    try machines[0].push(0);
    var last: ?i64 = null;
    while (!machines[4].halted) {
        var progress = false;
        for (&machines, 0..) |*vm, i| {
            if (vm.halted) continue;
            switch (try vm.run()) {
                .output => |value| {
                    try machines[(i + 1) % 5].push(value);
                    if (i == 4) last = value;
                    progress = true;
                },
                .halted => progress = true,
                .blocked, .running => {},
            }
        }
        if (!progress and !machines[4].halted) return error.AmplifierDeadlock;
    }
    return last orelse error.NoFeedbackOutput;
}
fn permutations(a: Allocator, program: []const i64, phases: []i64, index: usize, feedback: bool, best: *i64) anyerror!void {
    if (index == phases.len) {
        best.* = @max(best.*, try signal(a, program, phases, feedback));
        return;
    }
    for (index..phases.len) |i| {
        std.mem.swap(i64, &phases[index], &phases[i]);
        try permutations(a, program, phases, index + 1, feedback, best);
        std.mem.swap(i64, &phases[index], &phases[i]);
    }
}
fn maximum(a: Allocator, text: []const u8, part: u8) !i64 {
    const program = try intcode.parse(a, text);
    defer a.free(program);
    var phases: [5]i64 = if (part == 1) .{ 0, 1, 2, 3, 4 } else .{ 5, 6, 7, 8, 9 };
    var best: i64 = std.math.minInt(i64);
    try permutations(a, program, &phases, 0, part == 2, &best);
    return best;
}
pub fn solve(a: Allocator, text: []const u8, part: u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{d}", .{try maximum(a, text, part)});
}
pub fn check(a: Allocator) !void {
    try intcode.selfTest(a);
    std.debug.assert(try maximum(a, "3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0", 1) == 43210);
    std.debug.assert(try maximum(a, "3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5", 2) == 139629729);
}
