const std = @import("std");
const Claim = struct { x: u64, y: u64, right: u64, bottom: u64 };

fn split2(source: []const u8, delimiter: []const u8) !struct { []const u8, []const u8 } {
    var parts = std.mem.splitSequence(u8, source, delimiter);
    const left = parts.next() orelse return error.InvalidClaim;
    const right = parts.next() orelse return error.InvalidClaim;
    if (parts.next() != null) return error.InvalidClaim;
    return .{ left, right };
}

fn natural(source: []const u8) !u64 {
    if (source.len == 0) return error.InvalidClaim;
    for (source) |c| if (c < '0' or c > '9') return error.InvalidClaim;
    return std.fmt.parseInt(u64, source, 10);
}

fn index(values: []const u64, value: u64) usize {
    var low: usize = 0;
    var high = values.len;
    while (low < high) {
        const mid = low + (high - low) / 2;
        if (values[mid] < value) low = mid + 1 else high = mid;
    }
    std.debug.assert(low < values.len and values[low] == value);
    return low;
}

fn compress(values: *std.ArrayList(u64)) void {
    std.mem.sort(u64, values.items, {}, std.sort.asc(u64));
    var count: usize = 0;
    for (values.items) |value| {
        if (count == 0 or value != values.items[count - 1]) {
            values.items[count] = value;
            count += 1;
        }
    }
    values.items.len = count;
}

fn solve(allocator: std.mem.Allocator, source: []const u8) !u128 {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var claims: std.ArrayList(Claim) = .empty;
    var xs: std.ArrayList(u64) = .empty;
    var ys: std.ArrayList(u64) = .empty;
    var ids = std.AutoHashMap(u64, void).init(a);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0) continue;
        if (line[0] != '#') return error.InvalidClaim;
        const id_rest = try split2(line[1..], " @ ");
        const id = try natural(id_rest[0]);
        if (ids.contains(id)) return error.DuplicateClaim;
        try ids.put(id, {});
        const position_size = try split2(id_rest[1], ": ");
        const position = try split2(position_size[0], ",");
        const size = try split2(position_size[1], "x");
        const x = try natural(position[0]);
        const y = try natural(position[1]);
        const w = try natural(size[0]);
        const h = try natural(size[1]);
        if (w == 0 or h == 0) return error.EmptyClaim;
        const right = try std.math.add(u64, x, w);
        const bottom = try std.math.add(u64, y, h);
        try claims.append(a, .{ .x = x, .y = y, .right = right, .bottom = bottom });
        try xs.appendSlice(a, &.{ x, right });
        try ys.appendSlice(a, &.{ y, bottom });
    }
    compress(&xs);
    compress(&ys);
    const ny = ys.items.len;
    const grid = try a.alloc(i64, try std.math.mul(usize, xs.items.len, ny));
    @memset(grid, 0);
    for (claims.items) |c| {
        const x = index(xs.items, c.x);
        const y = index(ys.items, c.y);
        const r = index(xs.items, c.right);
        const b = index(ys.items, c.bottom);
        grid[x * ny + y] += 1;
        grid[r * ny + y] -= 1;
        grid[x * ny + b] -= 1;
        grid[r * ny + b] += 1;
    }
    var area: u128 = 0;
    for (xs.items, 0..) |x_value, x| {
        for (ys.items, 0..) |y_value, y| {
            const i = x * ny + y;
            grid[i] = grid[i] + (if (x > 0) grid[i - ny] else 0) + (if (y > 0) grid[i - 1] else 0) - (if (x > 0 and y > 0) grid[i - ny - 1] else 0);
            if (x + 1 < xs.items.len and y + 1 < ny and grid[i] > 1) {
                const cell = @as(u128, xs.items[x + 1] - x_value) * @as(u128, ys.items[y + 1] - y_value);
                area = try std.math.add(u128, area, cell);
            }
        }
    }
    return area;
}

pub fn main(init: std.process.Init) !void {
    const a = init.gpa;
    std.debug.assert(try solve(a, "#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2") == 4);
    std.debug.assert(try solve(a, "#1 @ 0,0: 2x2\n#2 @ 2,0: 2x2") == 0);
    std.debug.assert(try solve(a, "#1 @ 0,0: 1000000000x2\n#2 @ 0,0: 1000000000x2") == 2000000000);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", a, .unlimited);
    defer a.free(input);
    std.debug.print("Zig: {d}\n", .{try solve(a, input)});
}
