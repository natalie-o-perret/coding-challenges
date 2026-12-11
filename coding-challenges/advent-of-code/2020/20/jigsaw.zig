const std = @import("std");
const Allocator = std.mem.Allocator;
const Grid = []const []const u8;
const Index = std.StringHashMap(std.ArrayList(usize));

const Variant = struct {
    tile: usize,
    id: u64,
    grid: Grid,
    top: []const u8,
    bottom: []const u8,
    left: []const u8,
    right: []const u8,
};

fn rotate(allocator: Allocator, grid: Grid) !Grid {
    const result = try allocator.alloc([]const u8, grid[0].len);
    for (result, 0..) |*row, x| {
        const bytes = try allocator.alloc(u8, grid.len);
        for (bytes, 0..) |*cell, y| cell.* = grid[grid.len - 1 - y][x];
        row.* = bytes;
    }
    return result;
}

fn orientations(allocator: Allocator, grid: Grid) ![8]Grid {
    var result: [8]Grid = undefined;
    const flipped = try allocator.alloc([]const u8, grid.len);
    for (grid, 0..) |row, y| {
        const bytes = try allocator.dupe(u8, row);
        std.mem.reverse(u8, bytes);
        flipped[y] = bytes;
    }
    for ([_]Grid{ grid, flipped }, 0..) |original, flip| {
        var image = original;
        for (0..4) |rotation| {
            result[flip * 4 + rotation] = image;
            if (rotation != 3) image = try rotate(allocator, image);
        }
    }
    return result;
}

fn addIndex(allocator: Allocator, index: *Index, edge: []const u8, value: usize) !void {
    const entry = try index.getOrPut(edge);
    if (!entry.found_existing) entry.value_ptr.* = .empty;
    try entry.value_ptr.append(allocator, value);
}

fn search(all: []const Variant, by_top: *const Index, by_left: *const Index, width: usize, used: []bool, placed: []usize, position: usize) bool {
    if (position == placed.len) return true;
    var candidates: ?[]const usize = null;
    if (position % width != 0) {
        const values = by_left.get(all[placed[position - 1]].right) orelse return false;
        candidates = values.items;
    } else if (position >= width) {
        const values = by_top.get(all[placed[position - width]].bottom) orelse return false;
        candidates = values.items;
    }
    const count = if (candidates) |values| values.len else all.len;
    for (0..count) |candidate| {
        const index = if (candidates) |values| values[candidate] else candidate;
        const v = all[index];
        if (used[v.tile]) continue;
        if (position >= width and !std.mem.eql(u8, v.top, all[placed[position - width]].bottom)) continue;
        used[v.tile] = true;
        placed[position] = index;
        if (search(all, by_top, by_left, width, used, placed, position + 1)) return true;
        used[v.tile] = false;
    }
    return false;
}

const Arrangement = struct { all: []const Variant, placed: []usize, width: usize };

fn arrange(allocator: Allocator, source: []const u8) !Arrangement {
    const normalized = try std.mem.replaceOwned(u8, allocator, source, "\r\n", "\n");
    var blocks = std.mem.splitSequence(u8, std.mem.trim(u8, normalized, " \t\r\n"), "\n\n");
    var all: std.ArrayList(Variant) = .empty;
    var ids = std.AutoHashMap(u64, void).init(allocator);
    var by_top = Index.init(allocator);
    var by_left = Index.init(allocator);
    var tile: usize = 0;
    var size: usize = 0;
    while (blocks.next()) |block| : (tile += 1) {
        var lines = std.mem.splitScalar(u8, block, '\n');
        const header = lines.next() orelse return error.InvalidHeader;
        if (!std.mem.startsWith(u8, header, "Tile ") or !std.mem.endsWith(u8, header, ":")) return error.InvalidHeader;
        const label = header[5 .. header.len - 1];
        if (label.len == 0) return error.InvalidTileId;
        for (label) |c| if (!std.ascii.isDigit(c)) return error.InvalidTileId;
        const id = try std.fmt.parseInt(u64, label, 10);
        if (id == 0 or ids.contains(id)) return error.InvalidTileId;
        try ids.put(id, {});
        var grid: std.ArrayList([]const u8) = .empty;
        while (lines.next()) |row| try grid.append(allocator, row);
        if (grid.items.len < 3 or (size != 0 and size != grid.items.len)) return error.InvalidTileSize;
        size = grid.items.len;
        for (grid.items) |row| {
            if (row.len != size) return error.InvalidTileSize;
            for (row) |c| if (c != '.' and c != '#') return error.InvalidPixel;
        }
        for (try orientations(allocator, grid.items)) |image| {
            const left = try allocator.alloc(u8, size);
            const right = try allocator.alloc(u8, size);
            for (image, 0..) |row, y| {
                left[y] = row[0];
                right[y] = row[size - 1];
            }
            const v: Variant = .{ .tile = tile, .id = id, .grid = image, .top = image[0], .bottom = image[size - 1], .left = left, .right = right };
            try addIndex(allocator, &by_top, v.top, all.items.len);
            try addIndex(allocator, &by_left, v.left, all.items.len);
            try all.append(allocator, v);
        }
    }
    var width: usize = 1;
    while (width * width < tile) : (width += 1) {}
    if (width * width != tile) return error.InvalidTileCount;
    const used = try allocator.alloc(bool, tile);
    @memset(used, false);
    const placed = try allocator.alloc(usize, tile);
    if (!search(all.items, &by_top, &by_left, width, used, placed, 0)) return error.NoArrangement;
    return .{ .all = all.items, .placed = placed, .width = width };
}

const monster = [_][2]usize{ .{ 0, 18 }, .{ 1, 0 }, .{ 1, 5 }, .{ 1, 6 }, .{ 1, 11 }, .{ 1, 12 }, .{ 1, 17 }, .{ 1, 18 }, .{ 1, 19 }, .{ 2, 1 }, .{ 2, 4 }, .{ 2, 7 }, .{ 2, 10 }, .{ 2, 13 }, .{ 2, 16 } };

fn monsterCells(allocator: Allocator, image: Grid) !usize {
    const height = image.len;
    const width = image[0].len;
    if (height < 3 or width < 20) return 0;
    const covered = try allocator.alloc(bool, height * width);
    @memset(covered, false);
    for (0..height - 2) |y| {
        for (0..width - 19) |x| {
            var matches = true;
            for (monster) |offset| {
                if (image[y + offset[0]][x + offset[1]] != '#') {
                    matches = false;
                    break;
                }
            }
            if (matches) for (monster) |offset| {
                covered[(y + offset[0]) * width + x + offset[1]] = true;
            };
        }
    }
    return std.mem.countScalar(bool, covered, true);
}

fn roughness(allocator: Allocator, image: Grid) !usize {
    var total: usize = 0;
    for (image) |row| total += std.mem.countScalar(u8, row, '#');
    var maximum: usize = 0;
    for (try orientations(allocator, image)) |grid| maximum = @max(maximum, try monsterCells(allocator, grid));
    return total - maximum;
}

pub fn solve(parent: Allocator, source: []const u8, part: u8) !u128 {
    var arena = std.heap.ArenaAllocator.init(parent);
    defer arena.deinit();
    const allocator = arena.allocator();
    const result = try arrange(allocator, source);
    const width = result.width;
    const count = result.placed.len;
    if (part == 1) {
        var product: u128 = 1;
        for ([_]usize{ 0, width - 1, count - width, count - 1 }) |index| product = try std.math.mul(u128, product, result.all[result.placed[index]].id);
        return product;
    }
    if (part != 2) return error.InvalidPart;
    const inner = result.all[0].grid.len - 2;
    const image = try allocator.alloc([]const u8, width * inner);
    for (0..width) |row| {
        for (0..inner) |y| {
            const line = try allocator.alloc(u8, width * inner);
            for (0..width) |column| @memcpy(line[column * inner ..][0..inner], result.all[result.placed[row * width + column]].grid[y + 1][1 .. inner + 1]);
            image[row * inner + y] = line;
        }
    }
    return try roughness(allocator, image);
}

pub fn check(parent: Allocator) !void {
    const tiny = "Tile 1:\n...\n.#.\n...\n\nTile 2:\n...\n.#.\n...\n\nTile 3:\n...\n.#.\n...\n\nTile 4:\n...\n.#.\n...";
    std.debug.assert(try solve(parent, tiny, 1) == 24);
    std.debug.assert(try solve(parent, tiny, 2) == 4);
    var arena = std.heap.ArenaAllocator.init(parent);
    defer arena.deinit();
    const allocator = arena.allocator();
    var image: [3][]const u8 = undefined;
    for (&image) |*row| {
        const bytes = try allocator.alloc(u8, 21);
        @memset(bytes, '.');
        row.* = bytes;
    }
    for (0..2) |shift| for (monster) |offset| {
        @constCast(image[offset[0]])[offset[1] + shift] = '#';
    };
    std.debug.assert(try monsterCells(allocator, &image) > 15);
    std.debug.assert(try roughness(allocator, &image) == 0);
    const rectangle = [_][]const u8{ "#..", ".##" };
    const rotated = try rotate(allocator, try rotate(allocator, try rotate(allocator, try rotate(allocator, &rectangle))));
    for (rectangle, rotated) |left, right| std.debug.assert(std.mem.eql(u8, left, right));
}
