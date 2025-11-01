const std = @import("std");

var r: std.Random.DefaultPrng = std.Random.DefaultPrng.init(0);
var rand: std.Random = r.random();

/// Seed the random number generator to a particular state
pub fn randSeed(seed: u64) void {
    r = std.Random.DefaultPrng.init(seed);
    rand = r.random();
}

/// A random `u64`
pub fn randU64() u64 {
    return rand.int(u64);
}

/// A random float between min and max
pub fn randFloat(min: f32, max: f32) f32 {
    return min + rand.float(f32) * (max - min);
}

/// A random int between min and max (inclusive)
pub fn randInt(min: i32, max: i32) i32 {
    return rand.intRangeAtMost(i32, min, max);
}
