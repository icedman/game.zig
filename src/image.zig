const std = @import("std");

pub const Image = struct {
    id: usize = 0,
    width: u32 = 0,
    height: u32 = 0,
};

pub const ImageRect = struct {
    image: Image,
    x: u32 = 0,
    y: u32 = 0,
    width: u32 = 0,
    height: u32 = 0,

    pub fn fromImage(image: Image, tile_width: u32, tile_height: u32, index: usize) ImageRect {
        const cols = image.width / tile_width;
        const y = @as(u32, @intCast(index / cols));
        const x = @as(u32, @intCast(@mod(index, cols))); // simpler and clearer than manual mod
        return ImageRect{
            .image = image,
            .x = x * tile_width,
            .y = y * tile_height,
            .width = tile_width,
            .height = tile_height,
        };
    }
};

