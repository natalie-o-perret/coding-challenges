const std = @import("std");
const Point = struct { x: i64, y: i64 };
const Placement = struct { shape: usize, cells: []const usize };
const Key = struct { board: []const u64, counts: []const usize };
const KeyContext = struct {
    pub fn hash(_: @This(), key: Key) u64 {
        var h = std.hash.Wyhash.init(0);
        h.update(std.mem.sliceAsBytes(key.board));
        h.update(std.mem.sliceAsBytes(key.counts));
        return h.final();
    }
    pub fn eql(_: @This(), a: Key, b: Key) bool {
        return std.mem.eql(u64, a.board, b.board) and std.mem.eql(usize, a.counts, b.counts);
    }
};
const Failed = std.HashMap(Key, void, KeyContext, std.hash_map.default_max_load_percentage);

fn lessPoint(_: void, a: Point, b: Point) bool {
    return if (a.x == b.x) a.y < b.y else a.x < b.x;
}

fn equalShape(a: []const Point, b: []const Point) bool {
    if (a.len != b.len) return false;
    for (a, b) |p, q| if (p.x != q.x or p.y != q.y) return false;
    return true;
}

fn orientations(a: std.mem.Allocator, cells: []const Point) ![][]const Point {
    var variants: std.ArrayList([]const Point) = .empty;
    for ([_]i64{ 1, -1 }) |flip| {
        const shape = try a.dupe(Point, cells);
        for (shape) |*p| p.y *= flip;
        for (0..4) |_| {
            var left = shape[0].x;
            var top = shape[0].y;
            for (shape) |p| {
                left = @min(left, p.x);
                top = @min(top, p.y);
            }
            const normal = try a.alloc(Point, shape.len);
            for (shape, normal) |p, *q| q.* = .{ .x = p.x - left, .y = p.y - top };
            std.mem.sort(Point, normal, {}, lessPoint);
            for (normal[1..], normal[0 .. normal.len - 1]) |p, q| std.debug.assert(p.x != q.x or p.y != q.y);
            var duplicate = false;
            for (variants.items) |old| {
                if (equalShape(old, normal)) duplicate = true;
            }
            if (!duplicate) try variants.append(a, normal);
            for (shape) |*p| {
                const old_x = p.x;
                p.x = -p.y;
                p.y = old_x;
            }
        }
    }
    return variants.toOwnedSlice(a);
}

const Packing = struct {
    a: std.mem.Allocator,
    size: usize,
    by_cell: []std.ArrayList(usize),
    placements: []const Placement,
    board: []u64,
    counts: []usize,
    failed: Failed,

    fn occupied(self: *const Packing, cell: usize) bool {
        return self.board[cell / 64] & (@as(u64, 1) << @intCast(cell % 64)) != 0;
    }

    fn mark(self: *Packing, cell: usize, value: bool) void {
        const bit = @as(u64, 1) << @intCast(cell % 64);
        if (value) self.board[cell / 64] |= bit else self.board[cell / 64] &= ~bit;
    }

    fn pack(self: *Packing, slack: usize, remaining: usize) anyerror!bool {
        if (remaining == 0) return true;
        const key: Key = .{ .board = self.board, .counts = self.counts };
        if (self.failed.contains(key)) return false;
        var cell: usize = 0;
        while (cell < self.size and self.occupied(cell)) : (cell += 1) {}
        if (cell == self.size) return false;
        for (self.by_cell[cell].items) |id| {
            const p = self.placements[id];
            if (self.counts[p.shape] == 0) continue;
            var clear = true;
            for (p.cells) |c| if (self.occupied(c)) {
                clear = false;
                break;
            };
            if (!clear) continue;
            for (p.cells) |c| self.mark(c, true);
            self.counts[p.shape] -= 1;
            const answer = try self.pack(slack, remaining - 1);
            self.counts[p.shape] += 1;
            for (p.cells) |c| self.mark(c, false);
            if (answer) return true;
        }
        if (slack > 0) {
            self.mark(cell, true);
            const answer = try self.pack(slack - 1, remaining);
            self.mark(cell, false);
            if (answer) return true;
        }
        try self.failed.put(.{ .board = try self.a.dupe(u64, self.board), .counts = try self.a.dupe(usize, self.counts) }, {});
        return false;
    }
};

fn fits(allocator: std.mem.Allocator, shapes: []const []const Point, region_width: usize, region_height: usize, counts: []const usize) !bool {
    // Keep the search frontier on the shorter side.
    const width = @min(region_width, region_height);
    const height = @max(region_width, region_height);
    if (width == 0 or height == 0 or counts.len != shapes.len) return error.InvalidRegion;
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const size = try std.math.mul(usize, width, height);
    var area: usize = 0;
    var pieces: usize = 0;
    var side: usize = 1;
    for (shapes, counts) |shape, count| {
        area = try std.math.add(usize, area, try std.math.mul(usize, shape.len, count));
        pieces = try std.math.add(usize, pieces, count);
        for (shape) |p| side = @max(side, @as(usize, @intCast(@max(p.x, p.y) + 1)));
    }
    if (area > size) return false;
    // Disjoint bounding squares prove the fast path really fits.
    if (pieces <= (width / side) * (height / side)) return true;
    const by_cell = try a.alloc(std.ArrayList(usize), size);
    @memset(by_cell, .empty);
    var placements: std.ArrayList(Placement) = .empty;
    for (shapes, 0..) |shape, index| {
        if (counts[index] == 0) continue;
        const before = placements.items.len;
        for (try orientations(a, shape)) |variant| {
            var w: usize = 0;
            var h: usize = 0;
            for (variant) |p| {
                w = @max(w, @as(usize, @intCast(p.x + 1)));
                h = @max(h, @as(usize, @intCast(p.y + 1)));
            }
            if (w > width or h > height) continue;
            for (0..height - h + 1) |y| {
                for (0..width - w + 1) |x| {
                    const cells = try a.alloc(usize, variant.len);
                    for (variant, cells) |p, *cell| {
                        cell.* = (y + @as(usize, @intCast(p.y))) * width + x + @as(usize, @intCast(p.x));
                        try by_cell[cell.*].append(a, placements.items.len);
                    }
                    try placements.append(a, .{ .shape = index, .cells = cells });
                }
            }
        }
        if (placements.items.len == before) return false;
    }
    const board = try a.alloc(u64, size / 64 + @intFromBool(size % 64 != 0));
    @memset(board, 0);
    var packing: Packing = .{ .a = a, .size = size, .by_cell = by_cell, .placements = placements.items, .board = board, .counts = try a.dupe(usize, counts), .failed = Failed.init(a) };
    return packing.pack(size - area, pieces);
}

fn appendShape(a: std.mem.Allocator, shapes: *std.ArrayList([]const Point), rows: *std.ArrayList([]const u8)) !void {
    if (rows.items.len == 0) return error.EmptyShape;
    var cells: std.ArrayList(Point) = .empty;
    for (rows.items, 0..) |row, y| {
        if (row.len != rows.items[0].len) return error.RaggedShape;
        for (row, 0..) |c, x| {
            if (c == '#') try cells.append(a, .{ .x = @intCast(x), .y = @intCast(y) }) else if (c != '.') return error.InvalidShape;
        }
    }
    if (cells.items.len == 0) return error.EmptyShape;
    var left = cells.items[0].x;
    var top = cells.items[0].y;
    for (cells.items) |p| {
        left = @min(left, p.x);
        top = @min(top, p.y);
    }
    for (cells.items) |*p| {
        p.x -= left;
        p.y -= top;
    }
    try shapes.append(a, try cells.toOwnedSlice(a));
    rows.clearRetainingCapacity();
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !usize {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var shapes: std.ArrayList([]const Point) = .empty;
    var rows: std.ArrayList([]const u8) = .empty;
    var regions: std.ArrayList([]const u8) = .empty;
    var current = false;
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0) continue;
        if (std.mem.endsWith(u8, line, ":") and std.mem.indexOfScalar(u8, line, 'x') == null) {
            if (regions.items.len > 0) return error.InvalidShape;
            if (current) try appendShape(a, &shapes, &rows);
            const index = try std.fmt.parseInt(usize, line[0 .. line.len - 1], 10);
            if (index != shapes.items.len) return error.InvalidShapeIndex;
            current = true;
        } else if (std.mem.indexOfScalar(u8, line, ':') != null) {
            if (current) try appendShape(a, &shapes, &rows);
            current = false;
            try regions.append(a, line);
        } else {
            if (!current) return error.InvalidShape;
            try rows.append(a, line);
        }
    }
    if (current) try appendShape(a, &shapes, &rows);
    if (shapes.items.len == 0) return error.MissingShapes;
    var total: usize = 0;
    for (regions.items) |region| {
        var fields = std.mem.splitScalar(u8, region, ':');
        var dimensions = std.mem.splitScalar(u8, fields.next().?, 'x');
        const width = try std.fmt.parseInt(usize, dimensions.next().?, 10);
        const height = try std.fmt.parseInt(usize, dimensions.next() orelse return error.InvalidRegion, 10);
        if (dimensions.next() != null) return error.InvalidRegion;
        var counts: std.ArrayList(usize) = .empty;
        var numbers = std.mem.tokenizeAny(u8, fields.next() orelse return error.InvalidRegion, " \t");
        if (fields.next() != null) return error.InvalidRegion;
        while (numbers.next()) |number| try counts.append(a, try std.fmt.parseInt(usize, number, 10));
        if (try fits(a, shapes.items, width, height, counts.items)) total += 1;
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    const cup = [_]Point{ .{ .x = 0, .y = 0 }, .{ .x = 1, .y = 0 }, .{ .x = 2, .y = 0 }, .{ .x = 0, .y = 1 }, .{ .x = 0, .y = 2 }, .{ .x = 1, .y = 2 }, .{ .x = 2, .y = 2 } };
    std.debug.assert(try fits(a, &.{&cup}, 4, 4, &.{2}));
    std.debug.assert(!try fits(a, &.{&cup}, 3, 5, &.{2}));
    const bar = [_]Point{ .{ .x = 0, .y = 0 }, .{ .x = 1, .y = 0 }, .{ .x = 2, .y = 0 } };
    std.debug.assert(try fits(a, &.{&bar}, 1, 3, &.{1}));
    std.debug.assert(try solve(a, "0:\n##\n\n2x2: 2\n1x3: 2\n") == 1);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
