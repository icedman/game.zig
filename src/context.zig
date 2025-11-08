const std = @import("std");
const za = @import("za");
const game = @import("game.zig");
const Font = game.font.Font;

const Vec3 = za.Vec3;
const Mat4 = za.Mat4;
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

pub const Rgb = game.renderer.Rgb;

const Renderer = game.renderer.Renderer;

pub const Context = struct {
    color: Rgb = .{},
    border: f32 = 1,
    matrix: Mat4 = Mat4.identity(),
    font: Font = .{},
};

pub const ContextStack = struct {
    allocator: Allocator,
    stack: ArrayList(Context),
    current_context: Context = Context{},

    pub fn init(allocator: Allocator) !ContextStack {
        return ContextStack{
            .allocator = allocator,
            .stack = try ArrayList(Context).initCapacity(allocator, 32),
        };
    }

    pub fn deinit(self: *ContextStack) void {
        self.stack.deinit(self.allocator);
    }

    pub fn save(self: *ContextStack) !void {
        try self.stack.append(self.allocator, self.current_context);
    }

    pub fn restore(self: *ContextStack) void {
        if (self.stack.items.len > 0) {
            self.current_context = self.stack.pop().?;
        }
    }

    pub fn translate(self: *ContextStack, tx: f32, ty: f32, tz: f32) void {
        const mat = Mat4.fromSlice(&[_]f32{ 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, tx, ty, tz, 1 });
        self.current_context.matrix = self.current_context.matrix.mul(mat);
    }
    pub fn rotate(self: *ContextStack, ax: f32, ay: f32, az: f32) void {
        const mat = rotationMatrix(std.math.degreesToRadians(ax), std.math.degreesToRadians(ay), std.math.degreesToRadians(az));
        self.current_context.matrix = self.current_context.matrix.mul(mat);
    }

    pub fn scale(self: *ContextStack, sx: f32, sy: f32, sz: f32) void {
        const mat = Mat4.fromSlice(&[_]f32{ sx, 0, 0, 0, 0, sy, 0, 0, 0, 0, sz, 0, 0, 0, 0, 1 });
        self.current_context.matrix = self.current_context.matrix.mul(mat);
    }

    pub fn perspective(self: *ContextStack, fovy_in_degrees: f32, aspect_ratio: f32, z_near: f32, z_far: f32) void {
        const mat = Mat4.perspective(fovy_in_degrees, aspect_ratio, z_near, z_far);
        self.current_context.matrix = self.current_context.matrix.mul(mat);
    }

    pub fn lookAt(self: *ContextStack, eye: za.Vec3, target: za.Vec3, up: za.Vec3) void {
        const mat = Mat4.lookAt(eye, target, up);
        self.current_context.matrix = self.current_context.matrix.mul(mat);
    }

    pub fn setColor(self: *ContextStack, color: Rgb) void {
        self.current_context.color = color;
    }

    pub fn setFont(self: *ContextStack, font: Font) void {
        self.current_context.font = font;
    }

    pub fn renderer(self: *ContextStack) *Renderer {
        _ = self;
        return &game.engine.instance().renderer;
    }
};

pub fn rotationMatrix(ax: f32, ay: f32, az: f32) za.Mat4 {
    // build rotation matrices
    const hasX = ax != 0.0;
    const hasY = ay != 0.0;
    const hasZ = az != 0.0;

    var mx = za.Mat4.identity();
    var my = za.Mat4.identity();
    var mz = za.Mat4.identity();

    if (hasX) {
        const cosTheta = @cos(ax);
        const sinTheta = @sin(ax);
        mx = za.Mat4.fromSlice(&[_]f32{ 1, 0, 0, 0, 0, cosTheta, sinTheta, 0, 0, -sinTheta, cosTheta, 0, 0, 0, 0, 1 });
        if (!hasY and !hasZ) return mx;
    }

    if (hasY) {
        const cosTheta = @cos(ay);
        const sinTheta = @sin(ay);
        my = za.Mat4.fromSlice(&[_]f32{ cosTheta, 0, -sinTheta, 0, 0, 1, 0, 0, sinTheta, 0, cosTheta, 0, 0, 0, 0, 1 });
        if (!hasX and !hasZ) return my;
    }

    if (hasZ) {
        const cosTheta = @cos(az);
        const sinTheta = @sin(az);
        mz = za.Mat4.fromSlice(&[_]f32{ cosTheta, sinTheta, 0, 0, -sinTheta, cosTheta, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1 });
        if (!hasX and !hasY) return mz;
    }

    // combine rotations (X→Y→Z like original C code)
    if (hasX and hasY and hasZ) {
        return mx.mul(my).mul(mz);
    } else if (hasX and hasY) {
        return mx.mul(my);
    } else if (hasX and hasZ) {
        return mx.mul(mz);
    } else if (hasY and hasZ) {
        return my.mul(mz);
    }

    return za.Mat4.identity();
}
