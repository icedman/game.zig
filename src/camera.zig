const std = @import("std");
const za = @import("za");
const game = @import("game.zig");

const Context = game.context.ContextStack;

const Vec3 = za.Vec3;
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

pub const CameraEntityData = struct {
    id: usize = 0,
    zoom: f32 = 1,
    follow_entity: ?*game.entity.BaseEntity = null,
};

pub const CameraEntity = game.entity.Entity(CameraEntityData);
const BaseEntityVTable = game.entity.BaseEntityVTable;

fn init(self: *CameraEntity) !void {
    const data = try self.allocator.create(CameraEntityData);
    data.* = CameraEntityData{};
    self.data = data;
}

fn update(self: *CameraEntity, delta: f32) game.entity.EntityError!void {
    if (self.data) |data| {
        if (data.follow_entity) |en| {
            self.pos = en.pos;
            self.dir = en.vel.norm();
        }
    }
    try BaseEntityVTable.update.?(@ptrCast(self), delta);
}

fn cleanup(self: *CameraEntity) void {
    if (self.data) |data| {
        self.allocator.destroy(data);
    }
}

const CameraEntityVTable: CameraEntity.EntityVTable = .{
    .init = &init,
    .update = &update,
    .cleanup = &cleanup,
};

pub fn createCamera(allocator: Allocator) !*CameraEntity {
    return try CameraEntity.init(allocator, null, @ptrCast(&CameraEntityVTable));
}
