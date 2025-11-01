const std = @import("std");
const za = @import("za");
const game = @import("game.zig");
const entity = game.entity;
const scene = game.scene;
const input = game.input;
const context = game.context;
const platform = game.platform;
const sound = game.sound;
const renderer = game.renderer;

const Vec3 = za.Vec3;
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

const Context = context.ContextStack;
const Renderer = renderer.Renderer;
const SoundEngine = sound.SoundEngine;

const BaseEntity = entity.BaseEntity;
const BaseEntityData = entity.BaseEntityData;
const BaseEntityVTable = entity.BaseEntityVTable;
const Scene = scene.BaseScene;
const Platform = platform.Platform;

pub const Callback = ?*const fn (engine: *Engine) void;

pub const Engine = struct {
    const Self = @This();

    allocator: Allocator,
    entities: ArrayList(*BaseEntity),
    entities_query: ArrayList(*BaseEntity),
    scene: ?*Scene = null,
    next_scene: ?*Scene = null,
    context: Context = undefined,
    renderer: Renderer = undefined,
    sound: SoundEngine = undefined,
    platform: Platform = undefined,

    input: input.InputState = undefined,

    on_scene_enter: Callback = null,
    on_scene_leave: Callback = null,

    pub fn init(allocator: Allocator, width: u16, height: u16) !*Self {
        const e = try allocator.create(Self);
        e.* = Self{
            .allocator = allocator,
            .entities = try ArrayList(*BaseEntity).initCapacity(allocator, 128),
            .entities_query = try ArrayList(*BaseEntity).initCapacity(allocator, 128),
            .context = try Context.init(allocator),
            .renderer = try Renderer.init(allocator, width, height),
            .sound = try SoundEngine.init(allocator),
            .platform = try Platform.init(allocator, null),
            .input = try input.InputState.init(allocator),
        };
        return e;
    }

    pub fn deinit(self: *Self) void {
        for (self.entities.items) |en| {
            en.deinit();
        }
        self.entities.deinit(self.allocator);
        self.entities_query.deinit(self.allocator);
        self.context.deinit();
        self.renderer.deinit();
        self.sound.deinit();
        self.input.deinit();
        self.allocator.destroy(self);
    }

    // this is to emphasize that entity is your data and your vTable
    pub fn createEntity(self: *Self, data: ?*BaseEntityData, vtable: *const BaseEntity.EntityVTable) !*BaseEntity {
        for (self.entities.items) |en| {
            if (en.is_unused) {
                en.is_unused = false;
                en.data = @ptrCast(data);
                en.vtable = @ptrCast(vtable);
                if (vtable.init) |f| {
                    try f(en);
                }
                try BaseEntityVTable.init.?(en);
                return en;
            }
        }
        const en = try BaseEntity.init(self.allocator, data, vtable);
        try self.entities.append(self.allocator, en);
        try BaseEntityVTable.init.?(en);
        return en;
    }

    pub fn removeEntity(self: *Self, en: *BaseEntity) void {
        if (en.is_unused) {
            return;
        }
        _ = self;
        BaseEntityVTable.cleanup.?(en);
        if (en.vtable.cleanup) |f| {
            f(en);
        }
        en.is_unused = true;
    }

    pub fn queryEntities(self: *Self, group: u32) !*ArrayList(*BaseEntity) {
        self.entities_query.clearRetainingCapacity();
        for (self.entities.items) |en| {
            if (en.is_unused) {
                continue;
            }
            if (group > 0) {
                if (en.group & group == 0) {
                    continue;
                }
            }
            try self.entities_query.append(self.allocator, en);
        }
        return &self.entities_query;
    }

    pub fn addEntity(self: *Self, en: *BaseEntity) !*BaseEntity {
        try self.entities.append(self.allocator, en);
        try BaseEntityVTable.init.?(en);
        return en;
    }

    pub fn clearEntities(self: *Engine) void {
        for (self.entities.items) |en| {
            self.removeEntity(en);
        }
    }

    pub fn update(self: *Self, delta: f32) !void {
        if (self.next_scene != self.scene) {
            self.clearEntities();
            if (self.scene) |scn| {
                if (self.on_scene_leave) |cb| {
                    cb(self);
                }
                scn.leave();
            }
            self.scene = self.next_scene;
            if (self.scene) |scn| {
                try scn.enter();
                if (self.on_scene_enter) |cb| {
                    cb(self);
                }
            }
        }

        if (self.scene) |scn| {
            try scn.update(delta);
        }

        for (self.entities.items) |en| {
            if (en.is_unused) continue;
            try en.update(delta);
        }
        self.input.resetState();
        self.sound.update();
    }

    pub fn draw(self: *Self) !void {
        self.renderer.render_list.clear();

        if (self.scene) |scn| {
            try scn.draw(&self.context);
        }
        // sort by z
        for (self.entities.items) |en| {
            if (en.is_unused) continue;
            try en.draw(&self.context);
        }
    }

    pub fn setScene(self: *Self, next: *Scene) void {
        self.next_scene = next;
    }

    pub fn currentScene(self: *Self) ?*Scene {
        return self.scene;
    }
};

var engine: ?*Engine = null;

pub fn instance() *Engine {
    return engine.?;
}

pub fn init(allocator: Allocator, width: u16, height: u16) !*Engine {
    if (engine == null) {
        engine = try Engine.init(allocator, width, height);
    }
    return engine.?;
}

pub fn cleanup() void {
    if (engine) |e| {
        e.deinit();
    }
}
