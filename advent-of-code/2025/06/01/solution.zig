const std = @import("std");

fn solve(allocator: std.mem.Allocator, source: []const u8) !u128 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const text = try std.mem.replaceOwned(u8, a, std.mem.trimEnd(u8, source, "\r\n"), "\r\n", "\n");
    var rows: std.ArrayList([]const u8) = .empty;
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| try rows.append(a, line);
    if (rows.items.len < 2) return error.InvalidWorksheet;
    const operators = rows.items[rows.items.len - 1];
    for (operators) |c| if (c != ' ' and c != '+' and c != '*') return error.InvalidOperator;
    var ops: std.ArrayList(u8) = .empty;
    var operator_tokens = std.mem.tokenizeScalar(u8, operators, ' ');
    while (operator_tokens.next()) |token| {
        if (token.len != 1) return error.InvalidOperator;
        try ops.append(a, token[0]);
    }
    if (ops.items.len == 0) return error.InvalidWorksheet;
    const values = try a.alloc(u128, ops.items.len);
    for (ops.items, 0..) |op, i| values[i] = if (op == '+') 0 else 1;
    for (rows.items[0 .. rows.items.len - 1]) |row| {
        for (row) |c| if (c != ' ' and !std.ascii.isDigit(c)) return error.InvalidNumber;
        var tokens = std.mem.tokenizeScalar(u8, row, ' ');
        var col: usize = 0;
        while (tokens.next()) |token| : (col += 1) {
            if (col >= values.len) return error.RaggedWorksheet;
            const n = try std.fmt.parseInt(u128, token, 10);
            values[col] = if (ops.items[col] == '+') values[col] + n else values[col] * n;
        }
        if (col != values.len) return error.RaggedWorksheet;
    }
    var total: u128 = 0;
    for (values) |n| total += n;
    return total;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, " 12   3\n  4  25\n +   * \n") == 91);
    std.debug.assert(try solve(init.gpa, "1 0\n2 3\n+ *\n") == 3);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(16 * 1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input)});
}
