const std = @import("std");
const State = struct { x: i64, y: i64, d: usize };
fn solve(allocator: std.mem.Allocator, favourite: i64, tx: i64, ty: i64, reachable: bool) !usize {
    if (favourite < 0) return error.InvalidFavourite;
    var seen = std.AutoHashMap([2]i64, void).init(allocator);
    defer seen.deinit();
    var queue: std.ArrayList(State) = .empty;
    defer queue.deinit(allocator);
    try seen.put(.{ 1, 1 }, {});
    try queue.append(allocator, .{ .x = 1, .y = 1, .d = 0 });
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const s = queue.items[head];
        if (!reachable and s.x == tx and s.y == ty) return s.d;
        if (reachable and s.d == 50) continue;
        for ([_][2]i64{ .{ s.x - 1, s.y }, .{ s.x + 1, s.y }, .{ s.x, s.y - 1 }, .{ s.x, s.y + 1 } }) |p| {
            const a = p[0];
            const b = p[1];
            if (a < 0 or b < 0 or seen.contains(p)) continue;
            const n: u64 = @intCast(a * a + 3 * a + 2 * a * b + b + b * b + favourite);
            if (@popCount(n) % 2 == 0) {
                try seen.put(p, {});
                try queue.append(allocator, .{ .x = a, .y = b, .d = s.d + 1 });
            }
        }
    }
    if (!reachable) return error.UnreachableTarget;
    return seen.count();
}
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try solve(init.gpa, 10, 7, 4, false) == 11);
    std.debug.assert(try solve(init.gpa, 10, 7, 4, true) == 151);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    const n = try std.fmt.parseInt(i64, std.mem.trim(u8, text, " \r\n\t"), 10);
    const cwd = try std.Io.Dir.cwd().realPathFileAlloc(init.io, ".", init.gpa);
    defer init.gpa.free(cwd);
    var buffer: [128]u8 = undefined;
    try std.Io.File.stdout().writeStreamingAll(init.io, try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try solve(init.gpa, n, 31, 39, std.mem.eql(u8, std.fs.path.basename(cwd), "02"))}));
}
