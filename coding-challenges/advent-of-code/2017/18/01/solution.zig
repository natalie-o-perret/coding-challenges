const std = @import("std");
const vm = @import("year").vm;
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try vm.recover(init.gpa, "set a 1\nadd a 2\nmul a a\nmod a 5\nsnd a\nset a 0\nrcv a\njgz a -1\nset a 1\njgz a -2") == 4);
    std.debug.assert(try vm.duet(init.gpa, "snd 1\nsnd 2\nsnd p\nrcv a\nrcv b\nrcv c\nrcv d") == 3);
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(source);
    std.debug.print("Zig: {d}\n", .{try vm.recover(init.gpa, source)});
}
