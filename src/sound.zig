const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

pub const Sound = struct {
    pub const PURGE = 0;
    pub const PLAY = 1;
    pub const STOP = 2;
    pub const PAUSE = 3;

    id: usize = 0,
    request: u8 = 0,
    loop: bool = false,

    music: bool = false,
};

pub const SoundEngine = struct {
    allocator: Allocator,
    playlist: ArrayList(Sound),

    pub fn init(allocator: Allocator) !SoundEngine {
        return SoundEngine{
            .allocator = allocator,
            .playlist = try ArrayList(Sound).initCapacity(allocator, 16),
        };
    }

    pub fn deinit(self: *SoundEngine) void {
        self.playlist.deinit(self.allocator);
    }

    pub fn play(self: *SoundEngine, snd: Sound, loop: bool) void {
        var sound = snd;
        sound.loop = loop;
        sound.request = Sound.PLAY;
        for (0..self.playlist.items.len) |idx| {
            if (self.playlist.items[idx].id == sound.id) {
                self.playlist.items[idx] = sound;
                return;
            }
        }
        self.playlist.append(self.allocator, sound) catch {};
    }

    pub fn pause(self: *SoundEngine, snd: Sound) void {
        var sound = snd;
        sound.request = Sound.PAUSE;
        for (0..self.playlist.items.len) |idx| {
            if (self.playlist.items[idx].id == sound.id) {
                self.playlist.items[idx] = sound;
                return;
            }
        }
        self.playlist.append(self.allocator, sound) catch {};
    }

    pub fn stop(self: *SoundEngine, snd: Sound) void {
        var sound = snd;
        sound.request = Sound.STOP;
        for (0..self.playlist.items.len) |idx| {
            if (self.playlist.items[idx].id == sound.id) {
                self.playlist.items[idx] = sound;
                return;
            }
        }
        self.playlist.append(self.allocator, sound) catch {};
    }

    pub fn update(self: *SoundEngine) void {
        for (0..self.playlist.items.len) |idx| {
            if (self.playlist.items[idx].request == Sound.PURGE and !self.playlist.items[idx].loop) {
                _ = self.playlist.orderedRemove(idx);
                return;
            }
        }
    }
};
