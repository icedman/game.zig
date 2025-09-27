const std = @import("std");
const za = @import("za");

const Vec3 = za.Vec3;

pub const SVGCommand = struct {
    cmd: usize,
    absolute: bool = false,
    v1: Vec3 = Vec3.zero(),
    v2: Vec3 = Vec3.zero(),
};

pub fn parseSVGPath(allocator: std.mem.Allocator, commands: *std.ArrayList(SVGCommand), line: []const u8) !void {
    const length: usize = line.len;
    if (length == 0) return;

    const cmds = "mlvhqsza?????";
    const acmds = "MLVHQSZA?????";

    // copy string (null terminator not needed in Zig)
    const path = try allocator.dupe(u8, line);
    defer allocator.free(path);

    var s: []u8 = path;
    var cmd: ?*SVGCommand = null;
    var numbersIdx: usize = 0;

    // tokenizer loop
    while (s.len > 0) {
        // skip leading spaces
        const start = std.mem.indexOfNone(u8, s, " ") orelse s.len;
        s = s[start..];
        if (s.len == 0) break;

        const len = std.mem.indexOfAny(u8, s, " ") orelse s.len;
        const token = s[0..len];

        if (std.mem.indexOfScalar(u8, "mMlLvVhHqQsSzZaA", token[0])) |_| {
            var new_cmd = SVGCommand{ .cmd = 0 };
            if (std.mem.indexOfScalar(u8, cmds, token[0])) |idx| {
                new_cmd.cmd = idx;
                new_cmd.absolute = false;
            } else if (std.mem.indexOfScalar(u8, acmds, token[0])) |idx| {
                new_cmd.cmd = idx;
                new_cmd.absolute = true;
            }
            numbersIdx = 0;
            try commands.append(new_cmd);

            cmd = &commands.items[commands.items.len - 1];

            if (new_cmd.cmd == 7) { // SVG_CLOSE
                cmd = null;
            }
            s = s[len..];
            continue;
        }

        if (cmd) |c| {
            if (numbersIdx > 1) {
                // start a new command repeating the last type
                const last = commands.items[commands.items.len - 1];
                const new_cmd = SVGCommand{
                    .cmd = last.cmd,
                    .absolute = last.absolute,
                };
                numbersIdx = 0;
                try commands.append(new_cmd);
                cmd = &commands.items[commands.items.len - 1];
            }

            // parse numbers (split on comma or space)
            var it = std.mem.tokenizeAny(u8, token, ", ");
            var number1: f32 = 0;
            var number2: f32 = 0;
            if (it.next()) |t1| {
                number1 = try std.fmt.parseFloat(f32, t1);
            }
            if (it.next()) |t2| {
                number2 = try std.fmt.parseFloat(f32, t2);
            }

            if (numbersIdx == 0) {
                c.v1 = .{ .x = number1, .y = number2 };
                if (c.cmd == 0) { // SVG_MOVE
                    c.v2 = c.v1;
                }
            } else {
                c.v2 = .{ .x = number1, .y = number2 };
            }

            numbersIdx += 1;
        }

        s = s[len..];
    }
}
