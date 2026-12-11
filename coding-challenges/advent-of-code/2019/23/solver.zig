const std = @import("std");
const intcode = @import("year").intcode;
fn network(a: std.mem.Allocator, program: []const i64, part2: bool, count: usize) !i64 {
    if (count == 0) return error.EmptyNetwork;
    var machines: std.ArrayList(intcode.Vm) = .empty;
    defer {
        for (machines.items) |*vm| vm.deinit();
        machines.deinit(a);
    }
    for (0..count) |i| {
        try machines.append(a, try intcode.Vm.init(a, program));
        try machines.items[i].push(@intCast(i));
    }
    const buffers = try a.alloc([3]i64, count);
    defer a.free(buffers);
    const lengths = try a.alloc(usize, count);
    defer a.free(lengths);
    @memset(lengths, 0);
    var nat: ?[2]i64 = null;
    var last_y: ?i64 = null;
    while (true) {
        var activity = false;
        for (machines.items, 0..) |*vm, i| {
            activity = activity or vm.head < vm.inputs.items.len;
            var fed_idle = false;
            nic: while (true) {
                switch (try vm.run()) {
                    .output => |v| {
                        activity = true;
                        buffers[i][lengths[i]] = v;
                        lengths[i] += 1;
                        if (lengths[i] == 3) {
                            const target = buffers[i][0];
                            const x = buffers[i][1];
                            const y = buffers[i][2];
                            lengths[i] = 0;
                            if (target == 255) {
                                if (!part2) return y;
                                nat = .{ x, y };
                            } else if (target >= 0 and target < count) {
                                try machines.items[@intCast(target)].push(x);
                                try machines.items[@intCast(target)].push(y);
                            } else return error.InvalidPacketAddress;
                        }
                    },
                    .blocked => {
                        if (fed_idle) break :nic;
                        try vm.push(-1);
                        fed_idle = true;
                    },
                    .halted => return error.NicHalted,
                    .running => {},
                }
            }
        }
        var idle = !activity;
        for (machines.items, lengths) |vm, len| {
            idle = idle and vm.head == vm.inputs.items.len and len == 0;
        }
        if (idle) {
            if (nat) |p| {
                try machines.items[0].push(p[0]);
                try machines.items[0].push(p[1]);
                if (last_y != null and last_y.? == p[1]) return p[1];
                last_y = p[1];
            }
        }
    }
}
pub fn answer(a: std.mem.Allocator, text: []const u8, part2: bool) ![]const u8 {
    const p = try intcode.parse(a, text);
    defer a.free(p);
    return std.fmt.allocPrint(a, "{d}", .{try network(a, p, part2, 50)});
}
pub fn checks(a: std.mem.Allocator) !void {
    try intcode.selfTest(a);
    const p = try intcode.parse(a, "3,100,104,255,4,100,4,100,3,101,1008,101,-1,102,1005,102,8,3,103,104,255,1001,101,1,101,4,101,4,103,1105,1,8");
    defer a.free(p);
    std.debug.assert(try network(a, p, false, 2) == 0);
    std.debug.assert(try network(a, p, true, 2) == 1);
    std.debug.assert(try network(a, p, true, 1) == 0);
}
