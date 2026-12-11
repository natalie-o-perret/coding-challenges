const std = @import("std");
const Dest = struct { output: bool, id: usize };
const Result = struct { compare: ?usize, product: ?u64 };
fn number(s: []const u8) !usize {
    return std.fmt.parseInt(usize, s, 10);
}
fn solve(a: std.mem.Allocator, text: []const u8, wl: u64, wh: u64) !Result {
    var rules = std.AutoHashMap(usize, [2]Dest).init(a);
    defer rules.deinit();
    var initial: std.ArrayList([2]usize) = .empty;
    defer initial.deinit(a);
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |line| {
        var tokens = std.mem.tokenizeAny(u8, line, " \t");
        var f: [12][]const u8 = undefined;
        var n: usize = 0;
        while (tokens.next()) |word| {
            if (n == 12) return error.InvalidInstruction;
            f[n] = word;
            n += 1;
        }
        if (n == 6 and std.mem.eql(u8, f[0], "value") and std.mem.eql(u8, f[2], "goes") and std.mem.eql(u8, f[3], "to") and std.mem.eql(u8, f[4], "bot")) {
            try initial.append(a, .{ try number(f[5]), try number(f[1]) });
        } else if (n == 12 and std.mem.eql(u8, f[0], "bot")) {
            for ([_]usize{ 2, 3, 4, 7, 8, 9 }, [_][]const u8{ "gives", "low", "to", "and", "high", "to" }) |i, word| {
                if (!std.mem.eql(u8, f[i], word)) return error.InvalidInstruction;
            }
            var dests: [2]Dest = undefined;
            for ([_]usize{ 5, 10 }, 0..) |i, j| {
                if (!std.mem.eql(u8, f[i], "bot") and !std.mem.eql(u8, f[i], "output")) return error.InvalidInstruction;
                dests[j] = .{ .output = std.mem.eql(u8, f[i], "output"), .id = try number(f[i + 1]) };
            }
            const id = try number(f[1]);
            if (rules.contains(id)) return error.DuplicateRule;
            try rules.put(id, dests);
        } else return error.InvalidInstruction;
    }
    var bots = std.AutoHashMap(usize, std.ArrayList(u64)).init(a);
    defer {
        var it = bots.valueIterator();
        while (it.next()) |chips| chips.deinit(a);
        bots.deinit();
    }
    var outputs = std.AutoHashMap(usize, u64).init(a);
    defer outputs.deinit();
    var queue: std.ArrayList(usize) = .empty;
    defer queue.deinit(a);
    for (initial.items) |p| {
        const entry = try bots.getOrPut(p[0]);
        if (!entry.found_existing) entry.value_ptr.* = .empty;
        try entry.value_ptr.append(a, p[1]);
        if (entry.value_ptr.items.len == 2) try queue.append(a, p[0]);
    }
    var compare: ?usize = null;
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const id = queue.items[head];
        const chips = bots.getPtr(id).?;
        if (chips.items.len != 2) return error.BotCapacity;
        const low = @min(chips.items[0], chips.items[1]);
        const high = @max(chips.items[0], chips.items[1]);
        chips.clearRetainingCapacity();
        if (low == wl and high == wh) compare = id;
        const dests = rules.get(id) orelse return error.MissingRule;
        for (dests, [_]u64{ low, high }) |d, v| {
            if (d.output) {
                if (outputs.contains(d.id)) return error.DuplicateOutput;
                try outputs.put(d.id, v);
            } else {
                const entry = try bots.getOrPut(d.id);
                if (!entry.found_existing) entry.value_ptr.* = .empty;
                try entry.value_ptr.append(a, v);
                if (entry.value_ptr.items.len == 2) try queue.append(a, d.id);
            }
        }
    }
    const product: ?u64 = if (outputs.get(0)) |x| if (outputs.get(1)) |y| if (outputs.get(2)) |z| x * y * z else null else null else null;
    return .{ .compare = compare, .product = product };
}
pub fn main(init: std.process.Init) !void {
    const sample = "value 5 goes to bot 2\nbot 2 gives low to bot 1 and high to bot 0\nvalue 3 goes to bot 1\nbot 1 gives low to output 1 and high to bot 0\nbot 0 gives low to output 2 and high to output 0\nvalue 2 goes to bot 2";
    const check = try solve(init.gpa, sample, 2, 5);
    std.debug.assert(check.compare.? == 2 and check.product.? == 30);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    const cwd = try std.Io.Dir.cwd().realPathFileAlloc(init.io, ".", init.gpa);
    defer init.gpa.free(cwd);
    const r = try solve(init.gpa, text, 17, 61);
    const answer: u64 = if (std.mem.eql(u8, std.fs.path.basename(cwd), "02")) r.product orelse return error.MissingOutput else r.compare orelse return error.NoComparison;
    var buffer: [128]u8 = undefined;
    try std.Io.File.stdout().writeStreamingAll(init.io, try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{answer}));
}
