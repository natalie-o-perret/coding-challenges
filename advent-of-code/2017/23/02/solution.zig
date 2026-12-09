const std = @import("std");
const vm = @import("year").vm;
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try vm.mulCount(init.gpa, "set h 2\nmul h 3\nsub h -1") == 1);
    std.debug.assert(try vm.coprocessor(init.gpa, "set h 2\nmul h 3\nsub h -1") == 7);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try vm.coprocessor(init.gpa, source)});
}
