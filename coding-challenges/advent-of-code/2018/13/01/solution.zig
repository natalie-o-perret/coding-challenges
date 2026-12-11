const std = @import("std");
const Cart = struct { x: i32, y: i32, d: u8, turn: u8 = 0, alive: bool = true };
const Point = struct { x: i32, y: i32 };

fn before(_: void, a: Cart, b: Cart) bool {
    return a.y < b.y or (a.y == b.y and a.x < b.x);
}

fn solve(allocator: std.mem.Allocator, source: []const u8, last: bool) ![]const u8 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var tracks = std.AutoHashMap(Point, u8).init(a);
    var carts: std.ArrayList(Cart) = .empty;
    var lines = std.mem.splitScalar(u8, source, '\n');
    var y: i32 = 0;
    while (lines.next()) |raw| : (y += 1) {
        const line = std.mem.trimEnd(u8, raw, "\r");
        for (line, 0..) |raw_ch, ux| {
            const x: i32 = @intCast(ux);
            var ch = raw_ch;
            if (std.mem.indexOfScalar(u8, "^>v<", ch)) |d| {
                try carts.append(a, .{ .x = x, .y = y, .d = @intCast(d) });
                ch = if (d % 2 == 0) '|' else '-';
            }
            if (std.mem.indexOfScalar(u8, " -|/\\+", ch) == null) return error.InvalidTrack;
            if (ch != ' ') try tracks.put(.{ .x = x, .y = y }, ch);
        }
    }
    if (carts.items.len == 0) return error.NoCarts;
    var seen = std.StringHashMap(void).init(a);
    while (true) {
        var index: usize = 0;
        while (index < carts.items.len) {
            if (!carts.items[index].alive) {
                _ = carts.swapRemove(index);
            } else index += 1;
        }
        std.mem.sort(Cart, carts.items, {}, before);
        if (last and carts.items.len == 1) return std.fmt.allocPrint(allocator, "{d},{d}", .{ carts.items[0].x, carts.items[0].y });
        if (carts.items.len == 0) return error.NoSurvivingCart;
        var state: std.ArrayList(u8) = .empty;
        for (carts.items) |c| {
            const field = try std.fmt.allocPrint(a, "{d},{d},{d},{d};", .{ c.x, c.y, c.d, c.turn });
            try state.appendSlice(a, field);
        }
        const entry = try seen.getOrPut(state.items);
        if (entry.found_existing) return error.NoTerminatingCollision;
        var occupied = std.AutoHashMap(Point, usize).init(a);
        for (carts.items, 0..) |c, i| try occupied.put(.{ .x = c.x, .y = c.y }, i);
        for (carts.items, 0..) |*c, i| {
            if (!c.alive) continue;
            _ = occupied.remove(.{ .x = c.x, .y = c.y });
            const delta = [_]Point{ .{ .x = 0, .y = -1 }, .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = -1, .y = 0 } };
            c.x += delta[c.d].x;
            c.y += delta[c.d].y;
            const p = Point{ .x = c.x, .y = c.y };
            const track = tracks.get(p) orelse return error.CartLeftTrack;
            if (occupied.fetchRemove(p)) |other| {
                c.alive = false;
                carts.items[other.value].alive = false;
                if (!last) return std.fmt.allocPrint(allocator, "{d},{d}", .{ c.x, c.y });
                continue;
            }
            switch (track) {
                '/' => c.d ^= 1,
                '\\' => c.d = 3 - c.d,
                '+' => {
                    c.d = (c.d + c.turn + 3) % 4;
                    c.turn = (c.turn + 1) % 3;
                },
                else => {},
            }
            try occupied.put(p, i);
        }
    }
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const sample = "/>-<\\\n|   |\n| /<+-\\\n| | | v\n\\>+</ |\n  |   ^\n  \\<->/";
    const checks = [_]struct { input: []const u8, last: bool, answer: []const u8 }{
        .{ .input = sample, .last = false, .answer = "2,0" },
        .{ .input = sample, .last = true, .answer = "6,4" },
        .{ .input = "><", .last = false, .answer = "1,0" },
        .{ .input = ">><", .last = true, .answer = "1,0" },
    };
    for (checks) |c| {
        const actual = try solve(a, c.input, c.last);
        defer a.free(actual);
        std.debug.assert(std.mem.eql(u8, actual, c.answer));
    }
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(source);
    const answer = try solve(a, source, false);
    defer a.free(answer);
    const output = try std.fmt.allocPrint(a, "Zig: {s}\n", .{answer});
    defer a.free(output);
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
