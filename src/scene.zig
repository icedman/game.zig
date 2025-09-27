const std = @import("std");
const za = @import("za");
const game = @import("game.zig");
const context = game.context;
const Context = context.ContextStack;

const Vec3 = za.Vec3;
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

pub const SceneError = error{
    OutOfMemory,
};

pub fn Scene(comptime T: type) type {
    return struct {
        const Self = @This();
        allocator: Allocator = undefined,
        data: ?*T = null,
        vtable: *const SceneVTable = undefined,

        pub const SceneVTable = struct {
            init: ?*const fn (*Self) SceneError!void = null,
            update: ?*const fn (*Self, f32) SceneError!void = null,
            draw: ?*const fn (*Self, *Context) SceneError!void = null,
            cleanup: ?*const fn (*Self) void = null,
            enter: ?*const fn (*Self) SceneError!void = null,
            leave: ?*const fn (*Self) void = null,
        };

        pub fn init(allocator: Allocator, data: ?*T, vtable: *const SceneVTable) !*Self {
            const e = try allocator.create(Self);
            e.* = Self{
                .allocator = allocator,
                .data = data,
                .vtable = vtable,
            };
            if (vtable.init) |f| {
                try f(e);
            }
            return e;
        }

        pub fn deinit(self: *Self) void {
            if (self.vtable.cleanup) |f| {
                f(self);
            }
            self.allocator.destroy(self);
        }

        pub fn enter(self: *Self) !void {
            if (self.vtable.enter) |f| {
                try f(self);
            }
        }

        pub fn leave(self: *Self) void {
            if (self.vtable.leave) |f| {
                f(self);
            }
        }

        pub fn update(self: *Self, delta: f32) !void {
            if (self.vtable.update) |f| {
                try f(self, delta);
            }
        }

        pub fn draw(self: *Self, ctx: *Context) !void {
            if (self.vtable.draw) |f| {
                try f(self, ctx);
            }
        }
    };
}

pub const BaseSceneData = struct {
    id: usize = 0,
};

pub const BaseScene = Scene(BaseSceneData);
fn init(self: *BaseScene) !void {
    _ = self;
}
fn update(self: *BaseScene, delta: f32) !void {
    _ = self;
    _ = delta;
}
fn draw(self: *BaseScene, ctx: *Context) !void {
    _ = self;
    _ = ctx;
}
fn cleanup(self: *BaseScene) void {
    _ = self;
}
fn enter(self: *BaseScene) !void {
    _ = self;
}
fn leave(self: *BaseScene) void {
    _ = self;
}

pub const BaseSceneVTable: BaseScene.SceneVTable = .{
    .init = &init,
    .update = &update,
    .draw = &draw,
    .cleanup = &cleanup,
    .enter = &enter,
    .leave = &leave,
};
