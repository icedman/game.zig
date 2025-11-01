const std = @import("std");
const image = @import("image.zig");
const sound = @import("sound.zig");
const file = @import("file.zig");
const Image = image.Image;
const Sound = sound.Sound;
const File = file.File;

const Allocator = std.mem.Allocator;
pub const PlatformError = error{
    OutOfMemory,
    NoImageLoader,
    NoSoundLoader,
    NoFileLoader,
};

const ArrayList = std.ArrayList;

pub const ImageLoader = ?*const fn (platform: *Platform, []const u8) PlatformError!Image;
pub const SoundLoader = ?*const fn (platform: *Platform, []const u8) PlatformError!Sound;
pub const MusicLoader = ?*const fn (platform: *Platform, []const u8) PlatformError!Sound;

pub const FileOpener = ?*const fn (platform: *Platform, []const u8, mode: u8) PlatformError!File;
pub const FileReader = ?*const fn (platform: *Platform, File, *ArrayList(u8)) PlatformError!usize;
pub const FileWriter = ?*const fn (platform: *Platform, File, []const u8) PlatformError!usize;
pub const FileCloser = ?*const fn (platform: *Platform, File) void;

pub const Platform = struct {
    allocator: Allocator,
    platform_context: ?*anyopaque = null,

    image_loader: ImageLoader = null,
    sound_loader: SoundLoader = null,
    music_loader: MusicLoader = null,
    file_opener: FileOpener = null,
    file_reader: FileReader = null,
    file_writer: FileWriter = null,
    file_closer: FileCloser = null,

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

    pub fn loadSound(self: *Platform, path: []const u8) PlatformError!Sound {
        if (self.sound_loader) |loader| {
            return loader(self, path);
        }
        return PlatformError.NoSoundLoader;
    }
    
    pub fn loadMusic(self: *Platform, path: []const u8) PlatformError!Sound {
        if (self.music_loader) |loader| {
            return loader(self, path);
        }
        return PlatformError.NoSoundLoader;
    }

    pub fn openFile(self: *Platform, path: []const u8, mode: u8) PlatformError!File {
        if (self.file_opener) |loader| {
            return loader(self, path, mode);
        }
        return PlatformError.NoFileLoader;
    }

    pub fn readFile(self: *Platform, fl: File, data: *ArrayList(u8)) !usize {
        if (self.file_reader) |reader| {
            return reader(self, fl, data);
        }
        return 0;
    }

    pub fn writeFile(self: *Platform, fl: File, data: []const u8) !usize {
        if (self.file_writer) |writer| {
            return writer(self, fl, data);
        }
        return 0;
    }
    pub fn closeFile(self: *Platform, fl: File) void {
        if (self.file_closer) |closer| {
            return closer(self, fl);
        }
    }
};
