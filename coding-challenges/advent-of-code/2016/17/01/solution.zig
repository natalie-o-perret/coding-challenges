const std = @import("std");
const md5 = @import("year").md5;
const State = struct { x: i32, y: i32, path: []const u8 };
fn solve(a: std.mem.Allocator, code: []const u8, longest: bool) ![]const u8 {
    if (code.len == 0) return error.InvalidPasscode;
    for (code) |c| if (c > 127 or std.ascii.isWhitespace(c)) return error.InvalidPasscode;
    var arena = std.heap.ArenaAllocator.init(a);
    defer arena.deinit();
    const alloc = arena.allocator();
    var q: std.ArrayList(State) = .empty;
    try q.append(alloc, .{ .x = 0, .y = 0, .path = "" });
    var head: usize = 0;
    var best: ?usize = null;
    const moves = [_]State{ .{ .x = 0, .y = -1, .path = "U" }, .{ .x = 0, .y = 1, .path = "D" }, .{ .x = -1, .y = 0, .path = "L" }, .{ .x = 1, .y = 0, .path = "R" } };
    while (head < q.items.len) : (head += 1) {
        const s = q.items[head];
        if (s.x == 3 and s.y == 3) {
            if (!longest) return a.dupe(u8, s.path);
            best = s.path.len;
            continue;
        }
        const hash = md5.hex(try std.fmt.allocPrint(alloc, "{s}{s}", .{ code, s.path }));
        for (moves, 0..) |m, i| {
            const x = s.x + m.x;
            const y = s.y + m.y;
            if (hash[i] >= 'b' and hash[i] <= 'f' and x >= 0 and x < 4 and y >= 0 and y < 4) try q.append(alloc, .{ .x = x, .y = y, .path = try std.fmt.allocPrint(alloc, "{s}{s}", .{ s.path, m.path }) });
        }
    }
    return std.fmt.allocPrint(a, "{d}", .{best orelse return error.NoRoute});
}
pub fn main(init: std.process.Init) !void {
    const short = try solve(init.gpa, "ihgpwlah", false);
    defer init.gpa.free(short);
    const long = try solve(init.gpa, "ihgpwlah", true);
    defer init.gpa.free(long);
    std.debug.assert(std.mem.eql(u8, short, "DDRRRD") and std.mem.eql(u8, long, "370"));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);
    const answer = try solve(init.gpa, std.mem.trim(u8, input, &std.ascii.whitespace), false);
    defer init.gpa.free(answer);
    std.debug.print("Zig: {s}\n", .{answer});
}
