const std = @import("std");
fn field(line: []const u8, prefix: []const u8, suffix: []const u8) ![]const u8 {
    if (!std.mem.startsWith(u8, line, prefix) or !std.mem.endsWith(u8, line, suffix)) return error.InvalidBlueprint;
    return line[prefix.len .. line.len - suffix.len];
}
fn checksum(allocator: std.mem.Allocator, source: []const u8) !usize {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var rows: std.ArrayList([]const u8) = .empty;
    var lines = std.mem.tokenizeAny(u8, source, "\r\n");
    while (lines.next()) |line| {
        const row = std.mem.trim(u8, line, " \t");
        if (row.len > 0) try rows.append(a, row);
    }
    if (rows.items.len < 2 or (rows.items.len - 2) % 9 != 0) return error.InvalidBlocks;
    var state = try field(rows.items[0], "Begin in state ", ".");
    const steps = try std.fmt.parseInt(u64, try field(rows.items[1], "Perform a diagnostic checksum after ", " steps."), 10);
    const Branch = struct { write: bool, direction: i64, next: []const u8 };
    var rules = std.StringHashMap([2]Branch).init(a);
    var offset: usize = 2;
    while (offset < rows.items.len) : (offset += 9) {
        const name = try field(rows.items[offset], "In state ", ":");
        if (name.len == 0 or rules.contains(name)) return error.DuplicateState;
        var branches: [2]Branch = undefined;
        for (0..2) |value| {
            const i = offset + 1 + 4 * value;
            const expected = if (value == 0) "If the current value is 0:" else "If the current value is 1:";
            if (!std.mem.eql(u8, rows.items[i], expected)) return error.InvalidBranch;
            const write = try field(rows.items[i + 1], "- Write the value ", ".");
            if (!std.mem.eql(u8, write, "0") and !std.mem.eql(u8, write, "1")) return error.InvalidWrite;
            const move = try field(rows.items[i + 2], "- Move one slot to the ", ".");
            const direction: i64 = if (std.mem.eql(u8, move, "left")) -1 else if (std.mem.eql(u8, move, "right")) 1 else return error.InvalidMove;
            branches[value] = .{ .write = write[0] == '1', .direction = direction, .next = try field(rows.items[i + 3], "- Continue with state ", ".") };
        }
        try rules.put(name, branches);
    }
    if (!rules.contains(state)) return error.UndefinedState;
    var it = rules.valueIterator();
    while (it.next()) |pair| for (pair) |branch| {
        if (!rules.contains(branch.next)) return error.UndefinedState;
    };
    var tape = std.AutoHashMap(i64, void).init(a);
    var position: i64 = 0;
    for (0..steps) |_| {
        const branch = rules.get(state).?[@intFromBool(tape.contains(position))];
        if (branch.write) {
            try tape.put(position, {});
        } else {
            _ = tape.remove(position);
        }
        position += branch.direction;
        state = branch.next;
    }
    return tape.count();
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try checksum(init.gpa, "Begin in state A.\nPerform a diagnostic checksum after 2 steps.\nIn state A:\nIf the current value is 0:\n- Write the value 1.\n- Move one slot to the right.\n- Continue with state A.\nIf the current value is 1:\n- Write the value 0.\n- Move one slot to the left.\n- Continue with state A.") == 2);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try checksum(init.gpa, source)});
}
