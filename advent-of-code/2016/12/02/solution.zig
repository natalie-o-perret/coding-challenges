const std = @import("std");
const assembunny = @import("year").assembunny;
pub fn main(init: std.process.Init) !void {
    std.debug.assert(try assembunny.solve(init.gpa, "cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0) == 42);
    std.debug.assert(try assembunny.solve(init.gpa, "cpy c a", 1) == 1);
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);
    const cwd = try std.Io.Dir.cwd().realPathFileAlloc(init.io, ".", init.gpa);
    defer init.gpa.free(cwd);
    const c: i64 = if (std.mem.eql(u8, std.fs.path.basename(cwd), "02")) 1 else 0;
    var buffer: [128]u8 = undefined;
    try std.Io.File.stdout().writeStreamingAll(init.io, try std.fmt.bufPrint(&buffer, "Zig: {d}\n", .{try assembunny.solve(init.gpa, text, c)}));
}
