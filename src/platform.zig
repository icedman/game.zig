const std = @import("std");
const image = @import("image.zig");
const Image = image.Image;

const Allocator = std.mem.Allocator;
pub const PlatformError = error{
    OutOfMemory,
    NoImageLoader,
};

pub const ImageLoader = ?*const fn (Allocator, []const u8) PlatformError!Image;

pub const Platform = struct {
    allocator: Allocator,
    
    image_loader: ImageLoader = null,

    pub fn init(allocator: Allocator) !Platform {
        return Platform{
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *Platform) void {
        _ = self;
    }

    pub fn loadImage(self: *Platform, path: []const u8) PlatformError!Image {
        if (self.image_loader) |loader| {
            return loader(path);
        }
        return .NoImageLoader;
    }
};

