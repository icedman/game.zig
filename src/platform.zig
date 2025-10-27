const std = @import("std");
const image = @import("image.zig");
const sound = @import("sound.zig");
const Image = image.Image;
const Sound = sound.Sound;

const Allocator = std.mem.Allocator;
pub const PlatformError = error{
    OutOfMemory,
    NoImageLoader,
    NoSoundLoader,
};

pub const ImageLoader = ?*const fn (platform: *Platform, []const u8) PlatformError!Image;
pub const SoundLoader = ?*const fn (platform: *Platform, []const u8) PlatformError!Sound;

pub const Platform = struct {
    allocator: Allocator,
    platform_context: ?*anyopaque = null,

    image_loader: ImageLoader = null,
    sound_loader: SoundLoader = null,

    pub fn init(allocator: Allocator, context: ?*anyopaque) !Platform {
        return Platform{
            .allocator = allocator,
            .platform_context = context,
        };
    }

    pub fn deinit(self: *Platform) void {
        _ = self;
    }

    pub fn loadImage(self: *Platform, path: []const u8) PlatformError!Image {
        if (self.image_loader) |loader| {
            return loader(self, path);
        }
        return PlatformError.NoImageLoader;
    }
    
    pub fn loadSound(self: *Platform, path: []const u8) PlatformError!Sound{
        if (self.sound_loader) |loader| {
            return loader(self, path);
        }
        return PlatformError.NoSoundLoader;
    }
};
