const std = @import("std");
const Big = std.math.big.int.Managed;

const Search = struct {
    allocator: std.mem.Allocator,
    weights: []const u64,
    used: []u8,
    target: u64,
    memo: std.StringHashMap(bool),

    fn partition(self: *Search, left: usize) anyerror!bool {
        if (left == 1) return true;
        if (self.memo.get(self.used)) |value| return value;
        const key = try self.allocator.dupe(u8, self.used);
        errdefer self.allocator.free(key);
        const first = std.mem.indexOfScalar(u8, self.used, 0).?;
        self.used[first] = 1;
        const possible = self.weights[first] <= self.target and try self.fill(first + 1, self.target - self.weights[first], left);
        self.used[first] = 0;
        try self.memo.put(key, possible);
        return possible;
    }

    fn fill(self: *Search, start: usize, need: u64, left: usize) anyerror!bool {
        if (need == 0) return self.partition(left - 1);
        var available: u64 = 0;
        for (start..self.weights.len) |i| {
            if (self.used[i] == 0) available += self.weights[i];
        }
        if (available < need) return false;
        var previous: u64 = 0;
        for (start..self.weights.len) |i| {
            const w = self.weights[i];
            if (self.used[i] != 0 or w > need or w == previous) continue;
            previous = w;
            self.used[i] = 1;
            const possible = try self.fill(i + 1, need - w, left);
            self.used[i] = 0;
            if (possible) return true;
        }
        return false;
    }

    fn choose(self: *Search, start: usize, count: usize, need: u64, product: *const Big, groups: usize, best: *?Big) anyerror!void {
        if (count == 0) {
            if (need == 0 and try self.partition(groups - 1)) {
                if (best.*) |value| {
                    if (Big.order(product.*, value) != .lt) return;
                }
                const next = try product.clone();
                if (best.*) |*old| old.deinit();
                best.* = next;
            }
            return;
        }
        const n = self.weights.len;
        if (n - start < count) return;
        if (best.*) |value| {
            if (Big.order(product.*, value) != .lt) return;
        }
        var largest: u64 = 0;
        var smallest: u64 = 0;
        for (0..count) |i| {
            largest += self.weights[start + i];
            smallest += self.weights[n - 1 - i];
        }
        if (largest < need or smallest > need) return;
        var previous: u64 = 0;
        for (start..n - count + 1) |i| {
            const w = self.weights[i];
            if (w > need or w == previous) continue;
            previous = w;
            var factor = try Big.initSet(self.allocator, w);
            defer factor.deinit();
            var next = try Big.init(self.allocator);
            defer next.deinit();
            try next.mul(product, &factor);
            self.used[i] = 1;
            try self.choose(i + 1, count - 1, need - w, &next, groups, best);
            self.used[i] = 0;
        }
    }
};

fn solve(allocator: std.mem.Allocator, input: []const u64, groups: usize) ![]u8 {
    if (input.len == 0) return error.PackageWeightsMustBePositive;
    var total: u64 = 0;
    for (input) |w| {
        if (w == 0) return error.PackageWeightsMustBePositive;
        total = std.math.add(u64, total, w) catch return error.WeightTotalOverflow;
    }
    if (total % groups != 0) return error.TotalNotDivisibleByGroups;
    const weights = try allocator.dupe(u64, input);
    defer allocator.free(weights);
    std.mem.sort(u64, weights, {}, std.sort.desc(u64));
    const used = try allocator.alloc(u8, weights.len);
    defer allocator.free(used);
    @memset(used, 0);
    var search = Search{ .allocator = allocator, .weights = weights, .used = used, .target = total / groups, .memo = std.StringHashMap(bool).init(allocator) };
    defer {
        var keys = search.memo.keyIterator();
        while (keys.next()) |key| allocator.free(key.*);
        search.memo.deinit();
    }
    var one = try Big.initSet(allocator, 1);
    defer one.deinit();
    for (1..weights.len + 1) |size| {
        var best: ?Big = null;
        defer if (best) |*value| value.deinit();
        try search.choose(0, size, search.target, &one, groups, &best);
        if (best) |value| return value.toString(allocator, 10, .lower);
    }
    return error.ImpossiblePartition;
}

fn check(allocator: std.mem.Allocator, weights: []const u64, groups: usize, expected: []const u8) !void {
    const actual = try solve(allocator, weights, groups);
    defer allocator.free(actual);
    std.debug.assert(std.mem.eql(u8, actual, expected));
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const sample = [_]u64{ 1, 2, 3, 4, 5, 7, 8, 9, 10, 11 };
    try check(allocator, &sample, 3, "99");
    try check(allocator, &sample, 4, "44");
    try check(allocator, &.{ 1, 2, 3, 4, 5, 9, 10, 12, 14 }, 3, "90");
    try check(allocator, &.{ 1, 1, 1, 1, 2, 2, 2, 2 }, 3, "4");
    try check(allocator, &.{ 1, 1, 1, 1, 2, 2, 2, 2 }, 4, "2");
    try check(allocator, &([_]u64{1} ** 36), 3, "1");
    try check(allocator, &([_]u64{1000000000000} ** 6), 3, "1000000000000000000000000");
    for ([_][]const u64{ &.{}, &.{ 0, 1, 2 }, &.{ 1, 2, 4 }, &.{ 1, 2, 3, 6 }, &.{ std.math.maxInt(u64), 1 } }) |invalid| {
        if (solve(allocator, invalid, 3)) |value| {
            allocator.free(value);
            return error.ExpectedFailure;
        } else |_| {}
    }
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", allocator, .unlimited);
    defer allocator.free(input);
    var weights: std.ArrayList(u64) = .empty;
    defer weights.deinit(allocator);
    var words = std.mem.tokenizeAny(u8, input, &std.ascii.whitespace);
    while (words.next()) |word| {
        if (word[0] == '-') return error.PackageWeightsMustBePositive;
        try weights.append(allocator, try std.fmt.parseInt(u64, word, 10));
    }
    const answer = try solve(allocator, weights.items, 4);
    defer allocator.free(answer);
    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    try stdout.interface.print("Zig: {s}\n", .{answer});
    try stdout.interface.flush();
}
