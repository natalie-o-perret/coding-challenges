const std = @import("std");
const ic = @import("../intcode.zig");
const Point = struct { x: i64, y: i64 };
const Painting = struct {
    panels: std.AutoHashMap(Point, i64),
    painted: std.AutoHashMap(Point, void),
    fn deinit(self: *Painting) void {
        self.panels.deinit();
        self.painted.deinit();
    }
};
fn paint(a: std.mem.Allocator, program: []const i64, initial: i64) !Painting {
    var vm = try ic.Vm.init(a, program);
    defer vm.deinit();
    var result = Painting{ .panels = std.AutoHashMap(Point, i64).init(a), .painted = std.AutoHashMap(Point, void).init(a) };
    errdefer result.deinit();
    var p = Point{ .x = 0, .y = 0 };
    try result.panels.put(p, initial);
    var d: usize = 0;
    var pending: ?i64 = null;
    const directions = [_]Point{ .{ .x = 0, .y = -1 }, .{ .x = 1, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = -1, .y = 0 } };
    while (true) switch (try vm.run()) {
        .halted => {
            if (pending != null) return error.IncompletePaintPair;
            return result;
        },
        .blocked => {
            if (pending != null) return error.InputDuringPaintPair;
            try vm.push(result.panels.get(p) orelse 0);
        },
        .output => |value| {
            if (value != 0 and value != 1) return error.InvalidPaintOrTurn;
            if (pending) |colour| {
                try result.panels.put(p, colour);
                try result.painted.put(p, {});
                d = (d + @as(usize, if (value == 1) 1 else 3)) % 4;
                p.x += directions[d].x;
                p.y += directions[d].y;
                pending = null;
            } else pending = value;
        },
        .running => {},
    };
}
fn render(a: std.mem.Allocator, panels: std.AutoHashMap(Point, i64)) ![]const u8 {
    var first = true;
    var xmin: i64 = 0;
    var xmax: i64 = 0;
    var ymin: i64 = 0;
    var ymax: i64 = 0;
    var it = panels.iterator();
    while (it.next()) |entry| {
        if (entry.value_ptr.* == 1) {
            const p = entry.key_ptr.*;
            if (first) {
                xmin = p.x;
                xmax = p.x;
                ymin = p.y;
                ymax = p.y;
                first = false;
            }
            xmin = @min(xmin, p.x);
            xmax = @max(xmax, p.x);
            ymin = @min(ymin, p.y);
            ymax = @max(ymax, p.y);
        }
    }
    var out: std.ArrayList(u8) = .empty;
    errdefer out.deinit(a);
    if (!first) {
        var y = ymin;
        while (y <= ymax) : (y += 1) {
            if (y > ymin) try out.append(a, '\n');
            const start = out.items.len;
            var x = xmin;
            while (x <= xmax) : (x += 1) try out.append(a, if ((panels.get(.{ .x = x, .y = y }) orelse 0) == 1) '#' else ' ');
            while (out.items.len > start and out.items[out.items.len - 1] == ' ') _ = out.pop();
        }
    }
    return out.toOwnedSlice(a);
}
pub fn solve(a: std.mem.Allocator, text: []const u8, part: u8) ![]const u8 {
    const program = try ic.parse(a, text);
    defer a.free(program);
    var p = try paint(a, program, if (part == 2) 1 else 0);
    defer p.deinit();
    return if (part == 1) std.fmt.allocPrint(a, "{d}", .{p.painted.count()}) else render(a, p.panels);
}
pub fn selfTest(a: std.mem.Allocator) !void {
    var p = try paint(a, &.{ 3, 100, 104, 1, 104, 1, 3, 100, 104, 1, 104, 0, 99 }, 0);
    defer p.deinit();
    const art = try render(a, p.panels);
    defer a.free(art);
    std.debug.assert(p.painted.count() == 2 and std.mem.eql(u8, art, "##"));
    var black = try paint(a, &.{ 104, 0, 104, 0, 99 }, 1);
    defer black.deinit();
    const empty = try render(a, black.panels);
    defer a.free(empty);
    std.debug.assert(empty.len == 0);
}
