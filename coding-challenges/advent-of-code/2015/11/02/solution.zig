const std = @import("std");

fn hasTwoPairs(password: []const u8) bool {
    var first: ?u8 = null;
    var i: usize = 0;
    while (i + 1 < password.len) {
        if (password[i] == password[i + 1]) {
            if (first) |letter| {
                if (letter != password[i]) return true;
            } else first = password[i];
            i += 2;
        } else i += 1;
    }
    return false;
}

fn valid(password: []const u8) bool {
    for (password) |letter| {
        if (std.mem.indexOfScalar(u8, "iol", letter) != null) return false;
    }
    var straight = false;
    var i: usize = 0;
    while (i + 2 < password.len) : (i += 1) {
        if (password[i] + 1 == password[i + 1] and password[i + 1] + 1 == password[i + 2]) straight = true;
    }
    return straight and hasTwoPairs(password);
}

fn increment(password: []u8) !void {
    var i = password.len;
    while (true) {
        if (i == 0) return error.NoNextPassword;
        i -= 1;
        if (password[i] != 'z') {
            password[i] += 1;
            break;
        }
        password[i] = 'a';
    }
    for (password, 0..) |letter, j| {
        if (std.mem.indexOfScalar(u8, "iol", letter) != null) {
            password[j] += 1;
            @memset(password[j + 1 ..], 'a');
            break;
        }
    }
}

fn nextPassword(password: []const u8) ![8]u8 {
    if (password.len != 8) return error.InvalidPassword;
    for (password) |letter| {
        if (letter < 'a' or letter > 'z') return error.InvalidPassword;
    }
    var candidate: [8]u8 = undefined;
    @memcpy(&candidate, password);
    while (true) {
        try increment(&candidate);
        if (valid(&candidate)) return candidate;
    }
}

pub fn main(init: std.process.Init) !void {
    std.debug.assert(!hasTwoPairs("aaaa"));
    std.debug.assert(!valid("abcaaaaa"));
    std.debug.assert(!valid("hijklmmn"));
    const first = try nextPassword("abcdefgh");
    const second = try nextPassword(&first);
    const forbidden = try nextPassword("ghijklmn");
    std.debug.assert(std.mem.eql(u8, &first, "abcdffaa"));
    std.debug.assert(std.mem.eql(u8, &second, "abcdffbb"));
    std.debug.assert(std.mem.eql(u8, &forbidden, "ghjaabcc"));
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "../input.txt", init.gpa, .limited(1024));
    defer init.gpa.free(input);
    const next = try nextPassword(std.mem.trim(u8, input, &std.ascii.whitespace));
    const answer = try nextPassword(&next);
    std.debug.print("Zig: {s}\n", .{answer});
}
