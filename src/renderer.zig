const std = @import("std");
const za = @import("za");
const game = @import("game.zig");
const context = game.context;
const Image = game.image.Image;
const ImageRect = game.image.ImageRect;
const Context = context.ContextStack;

const Vec3 = za.Vec3;
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

pub const Rgb = struct {
    r: u8 = 0,
    g: u8 = 0,
    b: u8 = 0,
};

pub const DrawType = enum(u8) {
    none = 0,
    point = 1,
    line = 2,
    triangle = 3,
    rect = 4,
    circle = 5,
    arc = 6,
    text = 7,
    image = 8,
    imageRect = 9,
};

pub const DrawCommand = struct {
    type: DrawType = .none,
    points: [8]Vec3 = [_]Vec3{Vec3.zero()} ** 8,
    count: u8 = 2,
    radius: f32 = 0,
    length: f32 = 0,
    color: Rgb = Rgb{},
    text: []const u8 = undefined,
    points_array: ?*ArrayList(Vec3) = null,
    image: Image = undefined,

    pub fn point(self: *const DrawCommand, p: Vec3) DrawCommand {
        var d = self.*;
        d.points[0] = p;
        d.count = 1;
        d.type = .point;
        return d;
    }

    pub fn line(self: *const DrawCommand, p1: Vec3, p2: Vec3) DrawCommand {
        var d = self.*;
        d.points[0] = p1;
        d.points[1] = p2;
        d.count = 2;
        d.type = .line;
        return d;
    }

    pub fn triangle(self: *const DrawCommand, p1: Vec3, p2: Vec3, p3: Vec3) DrawCommand {
        var d = self.*;
        d.points[0] = p1;
        d.points[1] = p2;
        d.points[2] = p3;
        d.count = 3;
        d.type = .triangle;
        return d;
    }

    pub fn rectangle(self: *const DrawCommand, p1: Vec3, p2: Vec3) DrawCommand {
        var d = self.*;
        d.points[0] = p1;
        d.points[1] = p2;
        d.count = 2;
        d.type = .rect;
        return d;
    }
};

pub const RenderList = struct {
    allocator: Allocator,
    commands: ArrayList(DrawCommand),

    pub fn init(allocator: Allocator) !RenderList {
        return RenderList{
            .allocator = allocator,
            .commands = try ArrayList(DrawCommand).initCapacity(allocator, 128),
        };
    }

    pub fn deinit(self: *RenderList) void {
        self.commands.deinit(self.allocator);
    }

    pub fn clear(self: *RenderList) void {
        self.commands.clearRetainingCapacity();
    }

    pub fn command(self: *RenderList, cmd: DrawCommand) !void {
        try self.commands.append(self.allocator, cmd);
    }
};

pub inline fn transformVec3(mat: za.Mat4, vec: Vec3) Vec3 {
    const v = za.Vec4.new(vec.x(), vec.y(), vec.z(), 1);
    const t = mat.mulByVec4(v);
    return Vec3.new(t.x(), t.y(), t.z());
}

pub const Screen = struct {
    width: u16 = 800,
    height: u16 = 600,
};

pub const Renderer = struct {
    allocator: Allocator,
    render_list: RenderList,
    screen: Screen = Screen{},

    pub fn init(allocator: Allocator,  width: u16, height: u16) !Renderer {
        return Renderer{
            .allocator = allocator,
            .render_list = try RenderList.init(allocator),
            .screen = Screen {
                .width = width,
                .height = height
            }
        };
    }

    pub fn deinit(self: *Renderer) void {
        self.render_list.deinit();
    }

    pub fn drawLine(self: *Renderer, ctx: *Context, p1: Vec3, p2: Vec3) void {
        const t1 = transformVec3(ctx.current_context.matrix, p1);
        const t2 = transformVec3(ctx.current_context.matrix, p2);
        self.render_list.command((DrawCommand{
            .color = ctx.current_context.color,
        }).line(
            t1,
            t2,
        )) catch {};
    }

    pub fn drawRectangle(self: *Renderer, ctx: *Context, p1: Vec3, p2: Vec3) void {
        var points: [4]Vec3 = undefined;
        points[0] = transformVec3(ctx.current_context.matrix, p1);
        points[1] = transformVec3(ctx.current_context.matrix, Vec3.new(p2.x(), p1.y(), 0));
        points[2] = transformVec3(ctx.current_context.matrix, p2);
        points[3] = transformVec3(ctx.current_context.matrix, Vec3.new(p1.x(), p2.y(), 0));

        for (0..4) |idx| {
            const r1 = points[idx];
            const r2 = points[(idx + 1) % 4];
            self.render_list.command((DrawCommand{
                .color = ctx.current_context.color,
            }).line(
                r1,
                r2,
            )) catch {};
        }
    }

    pub fn drawTriangle(self: *Renderer, ctx: *Context, p1: Vec3, p2: Vec3, p3: Vec3) void {
        const t1 = transformVec3(ctx.current_context.matrix, p1);
        const t2 = transformVec3(ctx.current_context.matrix, p2);
        const t3 = transformVec3(ctx.current_context.matrix, p3);
        self.render_list.command((DrawCommand{
            .color = ctx.current_context.color,
        }).triangle(
            t1,
            t2,
            t3,
        )) catch {};

        // self.render_list.command((DrawCommand{
        //     .color = ctx.current_context.color,
        // }).line(
        //     t1,
        //     t2,
        // )) catch {};
        //
        // self.render_list.command((DrawCommand{
        //     .color = ctx.current_context.color,
        // }).line(
        //     t2,
        //     t3,
        // )) catch {};
        //
        // self.render_list.command((DrawCommand{
        //     .color = ctx.current_context.color,
        // }).line(
        //     t3,
        //     t1,
        // )) catch {};
    }

    pub fn drawCircle(self: *Renderer, ctx: *Context, center: Vec3, radius: f32, count: u8) void {
        const slices: u16 = @intCast(360 / @as(u16, count));
        var first: Vec3 = undefined;
        var prev: Vec3 = undefined;
        for (0..slices) |i| {
            const angle_deg: f32 = @as(f32, @floatFromInt(i * slices));
            const r: f32 = angle_deg * 0.0174532925; // degrees → radians
            const p1 = center.add(Vec3.new(@sin(r) * radius, @cos(r) * radius, 0));
            const t1 = transformVec3(ctx.current_context.matrix, p1);
            if (i != 0) {
                self.render_list.command((DrawCommand{
                    .color = ctx.current_context.color,
                }).line(
                    prev,
                    t1,
                )) catch {};
            } else {
                first = t1;
            }
            prev = t1;
        }
    }

    pub fn drawText(self: *Renderer, ctx: *Context, p: Vec3, text: []const u8) void {
        _ = self;
        
        if (ctx.current_context.font.image.id != 0) {
            
        }

        _ = game.font.drawText(ctx, text, p, 0.5, 0);
    }

    pub fn drawImage(self: *Renderer, ctx: *Context, p: Vec3, image: Image) void {
        const t1 = transformVec3(ctx.current_context.matrix, p);
        const t2 = transformVec3(ctx.current_context.matrix, Vec3.new(p.x() + @as(f32, @floatFromInt(image.width)), p.y() + @as(f32, @floatFromInt(image.height)), 0));
        var cmd = (DrawCommand{
            .color = ctx.current_context.color,
        }).rectangle(
            t1,
            t2,
        );
        cmd.type = .image;
        cmd.image = image;
        self.render_list.command(cmd) catch {};
    }
    
    pub fn drawImageRect(self: *Renderer, ctx: *Context, p1: Vec3, p2: Vec3, image_rect: ImageRect) void {
        const t1 = transformVec3(ctx.current_context.matrix, p1);
        const t2 = transformVec3(ctx.current_context.matrix, p2);
        var cmd = (DrawCommand{
            .color = ctx.current_context.color,
        }).rectangle(
            t1,
            t2,
        );
        cmd.type = .imageRect;
        cmd.image = image_rect.image;
        // source rect
        cmd.points[2] = Vec3.new(@floatFromInt(image_rect.x), @floatFromInt(image_rect.y), 0);
        cmd.points[3] = Vec3.new(@floatFromInt(image_rect.width), @floatFromInt(image_rect.height), 0);
        self.render_list.command(cmd) catch {};
    }
};
