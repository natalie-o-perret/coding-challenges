const std = @import("std");
fn length(text: []const u8, recursive: bool) anyerror!u64 {
    var i: usize = 0;
    var total: u64 = 0;
    while (i < text.len) {
        if (text[i] != '(') {
            total += 1;
            i += 1;
            continue;
        }
        const close = i + (std.mem.indexOfScalar(u8, text[i..], ')') orelse return error.InvalidMarker);
        var fields = std.mem.splitScalar(u8, text[i + 1 .. close], 'x');
        const size = try std.fmt.parseInt(usize, fields.next() orelse return error.InvalidMarker, 10);
        const count = try std.fmt.parseInt(u64, fields.next() orelse return error.InvalidMarker, 10);
        if (fields.next() != null or size > text.len - close - 1) return error.InvalidMarker;
        const next = close + 1 + size;
        total += count * (if (recursive) try length(text[close + 1 .. next], true) else size);
        i = next;
    }
    return total;
}
fn solve(a: std.mem.Allocator, source: []const u8, recursive: bool) !u64 {
    var text: std.ArrayList(u8) = .empty;
    defer text.deinit(a);
    for (source) |c| {
        if (!std.ascii.isWhitespace(c)) try text.append(a, c);
    }
    return length(text.items, recursive);
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, "X(8x2)(3x3)ABCY", false) == 18);
    std.debug.assert(try solve(init.gpa, "X(8x2)(3x3)ABCY", true) == 20);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const cwd = try std.Io.Dir.cwd().realPathFileAlloc(init.io, ".", init.gpa);
    defer init.gpa.free(cwd);
    var buffer: [128]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try solve(init.gpa, input, std.mem.eql(u8, std.fs.path.basename(cwd), "02"))});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
