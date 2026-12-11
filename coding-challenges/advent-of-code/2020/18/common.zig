const std = @import("std");
const Parser = struct {
    text: []const u8,
    at: usize = 0,
    advanced: bool,
    fn space(self: *Parser) void {
        while (self.at < self.text.len and std.ascii.isWhitespace(self.text[self.at])) self.at += 1;
    }
    fn expression(self: *Parser, minimum: u8) anyerror!u128 {
        self.space();
        if (self.at == self.text.len) return error.MissingOperand;
        var value: u128 = undefined;
        if (self.text[self.at] == '(') {
            self.at += 1;
            value = try self.expression(0);
            self.space();
            if (self.at == self.text.len or self.text[self.at] != ')') return error.MissingParenthesis;
            self.at += 1;
        } else {
            const start = self.at;
            while (self.at < self.text.len and std.ascii.isDigit(self.text[self.at])) self.at += 1;
            if (start == self.at) return error.ExpectedNumber;
            value = try std.fmt.parseInt(u128, self.text[start..self.at], 10);
        }
        while (true) {
            self.space();
            if (self.at == self.text.len) break;
            const op = self.text[self.at];
            if (op != '+' and op != '*') break;
            const precedence: u8 = if (self.advanced and op == '+') 2 else 1;
            if (precedence < minimum) break;
            self.at += 1;
            const right = try self.expression(precedence + 1);
            value = if (op == '+') try std.math.add(u128, value, right) else try std.math.mul(u128, value, right);
        }
        return value;
    }
};
pub fn solve(a: std.mem.Allocator, source: []const u8, part: u8) ![]const u8 {
    const text = std.mem.trimEnd(u8, source, "\r\n");
    if (text.len == 0) return error.ExpectedExpressions;
    var lines = std.mem.splitScalar(u8, text, '\n');
    var total: u128 = 0;
    while (lines.next()) |line| {
        var parser = Parser{ .text = line, .advanced = part == 2 };
        total = try std.math.add(u128, total, try parser.expression(0));
        parser.space();
        if (parser.at != line.len) return error.TrailingTokens;
    }
    return std.fmt.allocPrint(a, "{d}", .{total});
}
pub fn check(a: std.mem.Allocator) !void {
    std.debug.assert(std.mem.eql(u8, try solve(a, "1 + 2 * 3 + 4 * 5 + 6", 1), "71"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "1 + 2 * 3 + 4 * 5 + 6", 2), "231"));
    std.debug.assert(std.mem.eql(u8, try solve(a, "12 * (3 + 4)", 2), "84"));
}
