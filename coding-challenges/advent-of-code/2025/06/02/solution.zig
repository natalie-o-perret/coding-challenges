const std = @import("std");

fn at(row: []const u8, col: usize) u8 {
    return if (col < row.len) row[col] else ' ';
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !u128 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const text = try std.mem.replaceOwned(u8, a, std.mem.trimEnd(u8, source, "\r\n"), "\r\n", "\n");
    var rows: std.ArrayList([]const u8) = .empty;
    var lines = std.mem.splitScalar(u8, text, '\n');
    var width: usize = 0;
    while (lines.next()) |line| {
        try rows.append(a, line);
        width = @max(width, line.len);
    }
    if (rows.items.len < 2) return error.InvalidWorksheet;
    const operators = rows.items[rows.items.len - 1];
    for (operators) |c| if (c != ' ' and c != '+' and c != '*') return error.InvalidOperator;
    const data = rows.items[0 .. rows.items.len - 1];
    for (data) |row| for (row) |c| {
        if (c != ' ' and !std.ascii.isDigit(c)) return error.InvalidNumber;
    };
    var total: u128 = 0;
    var values: std.ArrayList(u128) = .empty;
    var op: u8 = ' ';
    var problems: usize = 0;
    for (0..width + 1) |col| {
        var blank = true;
        for (rows.items) |row| if (at(row, col) != ' ') {
            blank = false;
        };
        if (blank) {
            if (values.items.len > 0 or op != ' ') {
                if (values.items.len == 0 or op == ' ') return error.InvalidProblem;
                var value: u128 = if (op == '+') 0 else 1;
                for (values.items) |n| value = if (op == '+') value + n else value * n;
                total += value;
                values.clearRetainingCapacity();
                op = ' ';
                problems += 1;
            }
        } else {
            var value: u128 = 0;
            var digits: usize = 0;
            for (data) |row| {
                const c = at(row, col);
                if (c != ' ') {
                    value = value * 10 + (c - '0');
                    digits += 1;
                }
            }
            if (digits > 0) try values.append(a, value);
            const symbol = at(operators, col);
            if (symbol != ' ') {
                if (op != ' ') return error.MultipleOperators;
                op = symbol;
            }
        }
    }
    if (problems == 0) return error.InvalidWorksheet;
    return total;
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, " 12   3\n  4  25\n +   * \n") == 95);
    std.debug.assert(try solve(init.gpa, "1 0\n2 3\n+ *\n") == 15);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(16 * 1024 * 1024));
    defer init.gpa.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(init.gpa, input)});
}
