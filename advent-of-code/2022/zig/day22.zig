const std = @import("std");
const c = @import("common.zig");
const V = [3]i32;
const Basis = struct { right: V, down: V, normal: V };
const Face = struct { x: i64, y: i64, basis: ?Basis = null };
const dirs = [_][2]i64{ .{ 1, 0 }, .{ 0, 1 }, .{ -1, 0 }, .{ 0, -1 } };
fn neg(v: V) V {
    return .{ -v[0], -v[1], -v[2] };
}
fn eq(u: V, v: V) bool {
    return std.mem.eql(i32, &u, &v);
}
fn fold(b: Basis, direction: usize) Basis {
    return switch (direction) {
        0 => .{ .right = neg(b.normal), .down = b.down, .normal = b.right },
        1 => .{ .right = b.right, .down = neg(b.normal), .normal = b.down },
        2 => .{ .right = b.normal, .down = b.down, .normal = neg(b.right) },
        3 => .{ .right = b.right, .down = b.normal, .normal = neg(b.down) },
        else => unreachable,
    };
}
fn faceAt(faces: []const Face, x: i64, y: i64) ?usize {
    for (faces, 0..) |face, i| if (face.x == x and face.y == y) return i;
    return null;
}
fn tile(grid: []const []const u8, x: i64, y: i64) u8 {
    if (x < 0 or y < 0 or y >= grid.len) return ' ';
    const row = grid[@intCast(y)];
    return if (x < row.len) row[@intCast(x)] else ' ';
}
pub fn solve(a: c.Allocator, source: []const u8, part: u8) ![]const u8 {
    const ls = try c.lines(a, source);
    const blank = for (ls, 0..) |line, i| {
        if (line.len == 0) break i;
    } else return error.MissingPath;
    if (blank == 0 or blank + 2 != ls.len) return error.InvalidMap;
    const grid = ls[0..blank];
    var width: i64 = 0;
    var count: usize = 0;
    var min_x: i64 = std.math.maxInt(i64);
    for (grid) |row| {
        width = @max(width, @as(i64, @intCast(row.len)));
        for (row, 0..) |ch, x| {
            if (ch != ' ' and ch != '.' and ch != '#') return error.InvalidTile;
            if (ch != ' ') {
                count += 1;
                min_x = @min(min_x, @as(i64, @intCast(x)));
            }
        }
    }
    var side: i64 = 1;
    var faces: std.ArrayList(Face) = .empty;
    if (part == 2) {
        if (count == 0 or count % 6 != 0) return error.InvalidCubeArea;
        while (side * side < count / 6) side += 1;
        if (side * side != count / 6) return error.InvalidCubeArea;
        for (grid, 0..) |row, y| for (row, 0..) |ch, x| if (ch != ' ') {
            const fx = @divTrunc(@as(i64, @intCast(x)) - min_x, side);
            const fy = @divTrunc(@as(i64, @intCast(y)), side);
            if (faceAt(faces.items, fx, fy) == null) try faces.append(a, .{ .x = fx, .y = fy });
        };
        if (faces.items.len != 6) return error.InvalidCubeNet;
        for (faces.items) |face| {
            var yy: i64 = 0;
            while (yy < side) : (yy += 1) {
                var xx: i64 = 0;
                while (xx < side) : (xx += 1) if (tile(grid, min_x + face.x * side + xx, face.y * side + yy) == ' ') return error.IncompleteFace;
            }
        }
        faces.items[0].basis = .{ .right = .{ 1, 0, 0 }, .down = .{ 0, 1, 0 }, .normal = .{ 0, 0, 1 } };
        var queue: std.ArrayList(usize) = .empty;
        try queue.append(a, 0);
        var head: usize = 0;
        while (head < queue.items.len) : (head += 1) {
            const face = faces.items[queue.items[head]];
            for (dirs, 0..) |d, direction| if (faceAt(faces.items, face.x + d[0], face.y + d[1])) |next| {
                const basis = fold(face.basis.?, direction);
                if (faces.items[next].basis) |old| {
                    if (!eq(old.right, basis.right) or !eq(old.down, basis.down) or !eq(old.normal, basis.normal)) return error.InconsistentCubeNet;
                } else {
                    faces.items[next].basis = basis;
                    try queue.append(a, next);
                }
            };
        }
        for (faces.items, 0..) |face, i| {
            if (face.basis == null) return error.DisconnectedNet;
            for (faces.items[0..i]) |other| if (eq(face.basis.?.normal, other.basis.?.normal)) return error.OverlappingFaces;
        }
    }
    var x: i64 = @intCast(std.mem.indexOfScalar(u8, grid[0], '.') orelse return error.NoStart);
    var y: i64 = 0;
    var direction: usize = 0;
    const path = ls[blank + 1];
    var cursor: usize = 0;
    while (cursor < path.len) {
        if (path[cursor] == 'L' or path[cursor] == 'R') {
            direction = (direction + (if (path[cursor] == 'R') @as(usize, 1) else 3)) % 4;
            cursor += 1;
            continue;
        }
        const start = cursor;
        while (cursor < path.len and std.ascii.isDigit(path[cursor])) cursor += 1;
        if (start == cursor) return error.InvalidPath;
        const steps = try std.fmt.parseInt(usize, path[start..cursor], 10);
        for (0..steps) |_| {
            var nx = x + dirs[direction][0];
            var ny = y + dirs[direction][1];
            var nd = direction;
            if (part == 1) {
                nx = @mod(nx, width);
                ny = @mod(ny, @as(i64, @intCast(grid.len)));
                while (tile(grid, nx, ny) == ' ') {
                    nx = @mod(nx + dirs[direction][0], width);
                    ny = @mod(ny + dirs[direction][1], @as(i64, @intCast(grid.len)));
                }
            } else {
                const fx = @divTrunc(x - min_x, side);
                const fy = @divTrunc(y, side);
                const lx = @mod(x - min_x, side);
                const ly = @mod(y, side);
                const crossed = lx + dirs[direction][0] < 0 or lx + dirs[direction][0] >= side or ly + dirs[direction][1] < 0 or ly + dirs[direction][1] >= side;
                if (crossed) {
                    const old = faces.items[faceAt(faces.items, fx, fy).?].basis.?;
                    const normal = switch (direction) {
                        0 => old.right,
                        1 => old.down,
                        2 => neg(old.right),
                        3 => neg(old.down),
                        else => unreachable,
                    };
                    const destination = for (faces.items) |face| {
                        if (eq(face.basis.?.normal, normal)) break face;
                    } else return error.NoFoldDestination;
                    const next = destination.basis.?;
                    const movement = neg(old.normal);
                    nd = if (eq(movement, next.right)) 0 else if (eq(movement, next.down)) 1 else if (eq(movement, neg(next.right))) 2 else if (eq(movement, neg(next.down))) 3 else return error.InvalidFoldDirection;
                    const old_axis = if (direction % 2 == 0) old.down else old.right;
                    const next_axis = if (nd % 2 == 0) next.down else next.right;
                    var t = if (direction % 2 == 0) ly else lx;
                    if (eq(old_axis, neg(next_axis))) t = side - 1 - t else if (!eq(old_axis, next_axis)) return error.InvalidFoldAxis;
                    nx = min_x + destination.x * side + (if (nd == 0) 0 else if (nd == 2) side - 1 else t);
                    ny = destination.y * side + (if (nd == 1) 0 else if (nd == 3) side - 1 else t);
                }
            }
            if (tile(grid, nx, ny) == '#') break;
            if (tile(grid, nx, ny) != '.') return error.InvalidDestination;
            x = nx;
            y = ny;
            direction = nd;
        }
    }
    return c.answer(a, (y + 1) * 1000 + (x + 1) * 4 + @as(i64, @intCast(direction)));
}
pub fn tests(a: c.Allocator) !void {
    const sample = "        ...#\n        .#..\n        #...\n        ....\n...#.......#\n........#...\n..#....#....\n..........#.\n        ...#....\n        .....#..\n        .#......\n        ......#.\n\n10R5L5R10L4R5L5\n";
    try c.expect(a, @This(), sample, 1, "6032");
    try c.expect(a, @This(), sample, 2, "5031");
    const nets = [_][6][2]usize{
        .{ .{ 1, 0 }, .{ 0, 1 }, .{ 1, 1 }, .{ 2, 1 }, .{ 1, 2 }, .{ 1, 3 } },
        .{ .{ 1, 0 }, .{ 2, 0 }, .{ 1, 1 }, .{ 0, 2 }, .{ 1, 2 }, .{ 0, 3 } },
    };
    for (nets) |net| for ([_]usize{ 1, 2, 3 }) |size| for ([_]usize{ 0, 1, 5 }) |offset| {
        const w = size * 3 + offset;
        const h = size * 4;
        const map = try a.alloc(u8, (w + 1) * h);
        @memset(map, ' ');
        for (0..h) |y| map[y * (w + 1) + w] = '\n';
        for (net) |face| for (0..size) |y| for (0..size) |x| {
            map[(face[1] * size + y) * (w + 1) + offset + face[0] * size + x] = '.';
        };
        const expected = try c.answer(a, 1000 + 4 * (offset + size + 1));
        const east = try std.fmt.allocPrint(a, "{s}\n{d}\n", .{ map, size * 4 });
        const south = try std.fmt.allocPrint(a, "{s}\nR{d}L\n", .{ map, size * 4 });
        try c.expect(a, @This(), east, 2, expected);
        try c.expect(a, @This(), south, 2, expected);
    };
}
