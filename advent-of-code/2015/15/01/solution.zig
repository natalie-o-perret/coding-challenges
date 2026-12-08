const std = @import("std");
const Ingredient = [5]i64;

fn parse(allocator: std.mem.Allocator, source: []const u8) ![]Ingredient {
    var ingredients: std.ArrayList(Ingredient) = .empty;
    errdefer ingredients.deinit(allocator);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |line| {
        if (std.mem.trim(u8, line, " \t\r").len == 0) continue;
        const colon = std.mem.indexOfScalar(u8, line, ':') orelse return error.InvalidIngredient;
        if (std.mem.trim(u8, line[0..colon], " \t").len == 0) return error.InvalidIngredient;
        var properties = std.mem.splitScalar(u8, line[colon + 1 ..], ',');
        var ingredient: Ingredient = undefined;
        for ([_][]const u8{ "capacity", "durability", "flavor", "texture", "calories" }, 0..) |name, i| {
            const field = properties.next() orelse return error.InvalidIngredient;
            var words = std.mem.tokenizeAny(u8, field, " \t\r");
            if (!std.mem.eql(u8, words.next() orelse return error.InvalidIngredient, name)) return error.InvalidIngredient;
            ingredient[i] = try std.fmt.parseInt(i64, words.next() orelse return error.InvalidIngredient, 10);
            if (words.next() != null) return error.InvalidIngredient;
        }
        if (properties.next() != null) return error.InvalidIngredient;
        try ingredients.append(allocator, ingredient);
    }
    return ingredients.toOwnedSlice(allocator);
}

fn search(ingredients: []const Ingredient, remaining: i64, totals: Ingredient, require_calories: bool) i64 {
    if (ingredients.len == 1) {
        var combined = totals;
        for (&combined, ingredients[0]) |*total, value| total.* += remaining * value;
        if (require_calories and combined[4] != 500) return 0;
        var score: i64 = 1;
        for (combined[0..4]) |total| score *= @max(0, total);
        return score;
    }
    var best: i64 = 0;
    var amount: i64 = 0;
    while (amount <= remaining) : (amount += 1) {
        var combined = totals;
        for (&combined, ingredients[0]) |*total, value| total.* += amount * value;
        best = @max(best, search(ingredients[1..], remaining - amount, combined, require_calories));
    }
    return best;
}

fn bestScore(ingredients: []const Ingredient, require_calories: bool) !i64 {
    if (ingredients.len == 0) return error.EmptyIngredients;
    return search(ingredients, 100, .{ 0, 0, 0, 0, 0 }, require_calories);
}

pub fn main(init: std.process.Init) !void {
    const sample = try parse(init.gpa, "Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8\nCinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3");
    defer init.gpa.free(sample);
    std.debug.assert(try bestScore(sample, false) == 62842880);
    std.debug.assert(try bestScore(sample, true) == 57600000);
    for ([_]bool{ false, true }) |constrained| {
        std.debug.assert(try bestScore(&.{ .{ -1, -1, -1, -1, 5 }, .{ 1, 1, 1, 1, 5 } }, constrained) == 100000000);
        std.debug.assert(try bestScore(&.{ .{ 1, 1, 1, 1, 5 }, .{ 1, 1, 1, 1, 5 }, .{ 1, 1, 1, 1, 5 } }, constrained) == 100000000);
        std.debug.assert(try bestScore(&.{.{ -1, -1, 1, 1, 5 }}, constrained) == 0);
    }
    std.debug.assert(try bestScore(&.{.{ 1, 1, 1, 1, 4 }}, true) == 0);
    std.debug.assert(try bestScore(&.{.{ 1, 1, 1, 1, 4 }}, false) == 100000000);
    try std.testing.expectError(error.EmptyIngredients, bestScore(&.{}, false));

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);
    const ingredients = try parse(init.gpa, input);
    defer init.gpa.free(ingredients);
    var buffer: [64]u8 = undefined;
    const output = try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try bestScore(ingredients, false)});
    try std.Io.File.stdout().writeStreamingAll(init.io, output);
}
