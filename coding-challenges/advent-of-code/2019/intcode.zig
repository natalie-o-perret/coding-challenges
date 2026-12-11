const std = @import("std");
const Allocator = std.mem.Allocator;

pub const Event = union(enum) { output: i64, blocked, halted, running };

pub fn parse(allocator: Allocator, source: []const u8) ![]i64 {
    var program: std.ArrayList(i64) = .empty;
    errdefer program.deinit(allocator);
    var words = std.mem.splitScalar(u8, std.mem.trim(u8, source, " \t\r\n"), ',');
    while (words.next()) |word| {
        try program.append(allocator, try std.fmt.parseInt(i64, std.mem.trim(u8, word, " \t\r\n"), 10));
    }
    return program.toOwnedSlice(allocator);
}

pub const Vm = struct {
    allocator: Allocator,
    memory: std.AutoHashMap(i64, i64),
    inputs: std.ArrayList(i64) = .empty,
    head: usize = 0,
    ip: i64 = 0,
    base: i64 = 0,
    halted: bool = false,

    pub fn init(allocator: Allocator, program: []const i64) !Vm {
        var vm = Vm{ .allocator = allocator, .memory = std.AutoHashMap(i64, i64).init(allocator) };
        errdefer vm.deinit();
        for (program, 0..) |value, index| try vm.memory.put(@intCast(index), value);
        return vm;
    }

    pub fn deinit(vm: *Vm) void {
        vm.memory.deinit();
        vm.inputs.deinit(vm.allocator);
    }

    pub fn clone(vm: *const Vm) !Vm {
        var other = try Vm.init(vm.allocator, &.{});
        errdefer other.deinit();
        var entries = vm.memory.iterator();
        while (entries.next()) |entry| try other.memory.put(entry.key_ptr.*, entry.value_ptr.*);
        try other.inputs.appendSlice(vm.allocator, vm.inputs.items[vm.head..]);
        other.ip = vm.ip;
        other.base = vm.base;
        other.halted = vm.halted;
        return other;
    }

    pub fn push(vm: *Vm, value: i64) !void {
        if (vm.head == vm.inputs.items.len) {
            vm.inputs.clearRetainingCapacity();
            vm.head = 0;
        }
        try vm.inputs.append(vm.allocator, value);
    }

    pub fn read(vm: *const Vm, address: i64) !i64 {
        if (address < 0) return error.NegativeIntcodeAddress;
        return vm.memory.get(address) orelse 0;
    }

    pub fn write(vm: *Vm, address: i64, value: i64) !void {
        if (address < 0) return error.NegativeIntcodeAddress;
        try vm.memory.put(address, value);
    }

    fn parameterAddress(vm: *const Vm, instruction: i64, offset: i64, writing: bool) !i64 {
        const divisor: i64 = switch (offset) {
            1 => 100,
            2 => 1000,
            3 => 10000,
            else => unreachable,
        };
        const raw = try vm.read(vm.ip + offset);
        const result = switch (@mod(@divTrunc(instruction, divisor), 10)) {
            0 => raw,
            2 => vm.base + raw,
            1 => if (writing) return error.InvalidIntcodeWriteMode else vm.ip + offset,
            else => return error.InvalidIntcodeParameterMode,
        };
        if (result < 0) return error.NegativeIntcodeAddress;
        return result;
    }

    fn parameterValue(vm: *const Vm, instruction: i64, offset: i64) !i64 {
        return vm.read(try vm.parameterAddress(instruction, offset, false));
    }

    pub fn run(vm: *Vm) !Event {
        while (true) {
            const event = try vm.runLimited(std.math.maxInt(usize));
            if (event != .running) return event;
        }
    }

    pub fn runLimited(vm: *Vm, budget: usize) !Event {
        if (vm.halted) return .halted;
        var steps: usize = 0;
        while (steps < budget) : (steps += 1) {
            const instruction = try vm.read(vm.ip);
            if (instruction < 0) return error.NegativeIntcodeInstruction;
            const opcode = @mod(instruction, 100);
            switch (opcode) {
                99 => {
                    vm.halted = true;
                    return .halted;
                },
                1, 2, 7, 8 => {
                    const a = try vm.parameterValue(instruction, 1);
                    const b = try vm.parameterValue(instruction, 2);
                    const target = try vm.parameterAddress(instruction, 3, true);
                    const result: i64 = switch (opcode) {
                        1 => a + b,
                        2 => a * b,
                        7 => @intFromBool(a < b),
                        8 => @intFromBool(a == b),
                        else => unreachable,
                    };
                    try vm.write(target, result);
                    vm.ip += 4;
                },
                3 => {
                    const target = try vm.parameterAddress(instruction, 1, true);
                    if (vm.head == vm.inputs.items.len) return .blocked;
                    try vm.write(target, vm.inputs.items[vm.head]);
                    vm.head += 1;
                    vm.ip += 2;
                },
                4 => {
                    const result = try vm.parameterValue(instruction, 1);
                    vm.ip += 2;
                    return .{ .output = result };
                },
                5, 6 => {
                    const condition = try vm.parameterValue(instruction, 1);
                    const target = try vm.parameterValue(instruction, 2);
                    if ((condition != 0) == (opcode == 5)) {
                        if (target < 0) return error.NegativeIntcodeJump;
                        vm.ip = target;
                    } else vm.ip += 3;
                },
                9 => {
                    vm.base += try vm.parameterValue(instruction, 1);
                    vm.ip += 2;
                },
                else => return error.InvalidIntcodeOpcode,
            }
        }
        return .running;
    }
};

pub fn execute(allocator: Allocator, program: []const i64, inputs: []const i64) ![]i64 {
    var vm = try Vm.init(allocator, program);
    defer vm.deinit();
    for (inputs) |input| try vm.push(input);
    var outputs: std.ArrayList(i64) = .empty;
    errdefer outputs.deinit(allocator);
    while (true) {
        switch (try vm.run()) {
            .output => |output| try outputs.append(allocator, output),
            .halted => return outputs.toOwnedSlice(allocator),
            else => return error.MissingIntcodeInput,
        }
    }
}

pub fn selfTest(allocator: Allocator) !void {
    const compare = try parse(allocator, "3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31,1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104,999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99");
    defer allocator.free(compare);
    for ([_]i64{ 7, 8, 9 }, 0..) |input, index| {
        const output = try execute(allocator, compare, &.{input});
        defer allocator.free(output);
        std.debug.assert(output[0] == 999 + @as(i64, @intCast(index)));
    }
    var queued = try Vm.init(allocator, &.{ 3, 0, 3, 1, 4, 0, 4, 1, 99 });
    defer queued.deinit();
    try queued.push(42);
    try queued.push(9);
    var copied = try queued.clone();
    defer copied.deinit();
    std.debug.assert((try queued.run()).output == 42);
    std.debug.assert((try copied.run()).output == 42);
    std.debug.assert((try queued.run()).output == 9);
    std.debug.assert((try copied.run()).output == 9);
    const quine = try parse(allocator, "109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99");
    defer allocator.free(quine);
    const result = try execute(allocator, quine, &.{});
    defer allocator.free(result);
    std.debug.assert(std.mem.eql(i64, quine, result));
    const large = try execute(allocator, &.{ 1102, 34915192, 34915192, 7, 4, 7, 99, 0 }, &.{});
    defer allocator.free(large);
    std.debug.assert(large[0] == 1219070632396864);
    var vm = try Vm.init(allocator, &.{ 109, 1000000000, 203, 7, 204, 7, 99 });
    defer vm.deinit();
    std.debug.assert(try vm.run() == .blocked);
    var branch = try vm.clone();
    defer branch.deinit();
    try vm.push(42);
    try branch.push(9);
    std.debug.assert((try vm.run()).output == 42);
    std.debug.assert((try branch.run()).output == 9);
    std.debug.assert(try vm.run() == .halted);
    std.debug.assert(try vm.run() == .halted);
    const zero = try execute(allocator, &.{ 4, 1000000000, 99 }, &.{});
    defer allocator.free(zero);
    std.debug.assert(zero[0] == 0);
    var loop = try Vm.init(allocator, &.{ 1105, 1, 0 });
    defer loop.deinit();
    std.debug.assert(try loop.runLimited(10) == .running);
    const bad = [_][]const i64{ &.{42}, &.{ 103, 0, 99 }, &.{ 109, -1, 204, 0, 99 }, &.{ 1105, 1, -1 } };
    for (bad) |program| {
        var invalid = try Vm.init(allocator, program);
        defer invalid.deinit();
        if (invalid.run()) |_| return error.InvalidProgramAccepted else |_| {}
    }
}
