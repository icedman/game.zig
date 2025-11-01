//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

pub fn bufferedPrint() !void {
    // Stdout is for the actual output of your application, for example if you
    // are implementing gzip, then only the compressed bytes should be sent to
    // stdout, not any debugging messages.
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.fs.File.stdout().writer(&stdout_buffer);
    const stdout = &stdout_writer.interface;

    try stdout.print("Run `zig build test` to run the tests.\n", .{});

    try stdout.flush(); // Don't forget to flush!
}

pub fn add(a: i32, b: i32) i32 {
    return a + b;
}

test "basic add functionality" {
    try std.testing.expect(add(3, 7) == 10);
}

pub const game = @import("game.zig");
pub const za = @import("za");
pub const scene = game.scene;
pub const entity = game.entity;
pub const context = game.context;
pub const camera = game.camera;
pub const engine = game.engine;
pub const renderer = game.renderer;
pub const svg = game.svg;
pub const font = game.font;
pub const input = game.input;
pub const image = game.image;
pub const sound = game.sound;
pub const file = game.file;
pub const random = game.random;
pub const platform = game.platform;
pub const Rgb = renderer.Rgb;
pub const Vec2 = za.Vec2;
pub const Vec3 = za.Vec3;
pub const Mat3 = za.Mat3;
pub const Mat4 = za.Mat4;
