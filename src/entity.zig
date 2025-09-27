const std = @import("std");
const za = @import("za");
const game = @import("game.zig");
const context = game.context;
const Context = context.ContextStack;

const Vec3 = za.Vec3;
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

pub const EntityError = error{
    OutOfMemory,
};

pub const EntityGroups = enum(u16) {
    none = 0,
    player = (1 << 0),
    npc = (1 << 1),
    enemy = (1 << 2),
    item = (1 << 3),
    projectile = (1 << 4),
    pickup = (1 << 5),
    breakable = (1 << 6),
    other1 = (1 << 7),
    other2 = (1 << 8),
};

pub fn Entity(comptime T: type) type {
    return struct {
        const Self = @This();
        allocator: Allocator = undefined,
        data: ?*T = null,
        vtable: *const EntityVTable = undefined,

        group: u8 = 0,
        check_against: u32 = 0,

        pos: Vec3 = Vec3.zero(),
        dir: Vec3 = Vec3.zero(),
        vel: Vec3 = Vec3.zero(),
        accel: Vec3 = Vec3.zero(),
        friction: Vec3 = Vec3.zero(),
        gravity: Vec3 = Vec3.zero(),

        is_unused: bool = false,

        pub const EntityVTable = struct {
            init: ?*const fn (*Self) EntityError!void = null,
            update: ?*const fn (*Self, f32) EntityError!void = null,
            draw: ?*const fn (*Self, *Context) EntityError!void = null,
            cleanup: ?*const fn (*Self) void = null,
        };

        pub fn init(allocator: Allocator, data: ?*T, vtable: *const EntityVTable) !*Self {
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
            // std.debug.print("{*} {*}!\n", .{self.data, self.v_table});
            if (!self.is_unused) {
                if (self.vtable.cleanup) |f| {
                    f(self);
                }
            }
            self.allocator.destroy(self);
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

pub const BaseEntityData = struct {
    id: usize = 0,
};

pub const BaseEntity = Entity(BaseEntityData);
fn init(self: *BaseEntity) !void {
    _ = self;
}
fn update(self: *BaseEntity, delta: f32) !void {
    const tick = delta;
    const g = self.gravity;
    const v = self.vel;

    // apply gravity
    self.vel = self.vel.add(g.scale(tick));

    // friction per axis, clamped to 1
    const fx = @min(self.friction.x() * tick, 1.0);
    const fy = @min(self.friction.y() * tick, 1.0);
    const friction = Vec3.new(fx, fy, 0);

    const accel_step = self.accel.scale(tick);
    const friction_step = self.vel.mul(friction);
    self.vel = self.vel.add(accel_step).sub(friction_step);

    const vstep = v.add(self.vel).scale(tick * 0.5);

    self.pos = self.pos.add(vstep);
}
fn draw(self: *BaseEntity, ctx: *Context) !void {
    _ = self;
    _ = ctx;
}
fn cleanup(self: *BaseEntity) void {
    _ = self;
}

pub const BaseEntityVTable: BaseEntity.EntityVTable = .{
    .init = &init,
    .update = &update,
    .draw = &draw,
    .cleanup = &cleanup,
};
