const std = @import("std");

fn greet(n: []const u8, buf: []u8) ![]u8 {
    return std.fmt.bufPrint(buf, "Hello, {s}", .{n});
}

pub fn main() !void {
    var buf: [64]u8 = undefined;
    const s = try greet("KHOEM", &buf);
    std.debug.print("{s}\n", .{s});
}

test "greet" {
    var buf: [64]u8 = undefined;
    try std.testing.expectEqualStrings("Hello, A", try greet("A", &buf));
}
