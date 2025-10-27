const std = @import("std");

pub const Sound = struct {
    id: usize = 0,
    playing: bool = false,
    loop: bool = false,
};

