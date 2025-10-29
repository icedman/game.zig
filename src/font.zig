const std = @import("std");
const za = @import("za");
const game = @import("game.zig");
const Image = game.image.Image;
const ImageRect = game.image.ImageRect;

const Context = game.context.ContextStack;

const Vec3 = za.Vec3;
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

pub const FONT_LAST: i32 = -1;
pub const FONT_UP: i32 = -2;

pub const Font = struct {
    image: Image = .{},
    char_width: u32 = 0,
    char_height: u32 = 0,
    charset: []const u8 = " *+,-./0123!456789:;<=\">?@ABCDEFG#HIJKLMNOPQ$RSTUVWXYZ%&_'()",

    pub fn init(allocator: std.mem.Allocator, image: Image, char_width: u32, char_height: u32) !Font {
        _ = allocator;
        return Font{
            .image = image,
            .char_width = char_width,
            .char_height = char_height,
        };
    }

    pub fn imageRectForChar(self: *Font, character: u8) ImageRect {
        var index: usize = 0;
        var cc = character;
        if (cc >= 'a' and cc <= 'z') {
            cc -= 'a';
            cc += 'A';
        }
        if (std.mem.indexOfScalar(u8, self.charset, cc)) |i| {
            index = i;
            // std.debug.print("{c} {}\n", .{character, i});
        }
        return ImageRect.fromImage(self.image, self.char_width, self.char_height, index);
    }

    // " *+,-./0123!456789:;<=\">?@ABCDEFG#HIJKLMNOPQ$RSTUVWXYZ%&_'()";
};

inline fn P(x: i32, y: i32) i32 {
    return ((x & 0xF) << 4) | ((y & 0xF) << 0);
}

pub const fnt: [255][10]i32 = blk: {
    var table: [255][10]i32 = [_][10]i32{[_]i32{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }} ** 255;

    // Digits '0'..'9' (ASCII 48..57)
    table['0'] = [_]i32{ P(0, 0), P(8, 0), P(8, 12), P(0, 12), P(0, 0), P(8, 12), FONT_LAST, 0, 0, 0 };
    table['1'] = [_]i32{ P(4, 0), P(4, 12), P(3, 10), FONT_LAST, 0, 0, 0, 0, 0, 0 };
    table['2'] = [_]i32{ P(0, 12), P(8, 12), P(8, 7), P(0, 5), P(0, 0), P(8, 0), FONT_LAST, 0, 0, 0 };
    table['3'] = [_]i32{ P(0, 12), P(8, 12), P(8, 0), P(0, 0), FONT_UP, P(0, 6), P(8, 6), FONT_LAST, 0, 0 };
    table['4'] = [_]i32{ P(0, 12), P(0, 6), P(8, 6), FONT_UP, P(8, 12), P(8, 0), FONT_LAST, 0, 0, 0 };
    table['5'] = [_]i32{ P(8, 12), P(0, 12), P(0, 6), P(8, 6), P(8, 0), P(0, 0), FONT_LAST, 0, 0, 0 };
    table['6'] = [_]i32{ P(8, 12), P(0, 12), P(0, 0), P(8, 0), P(8, 6), P(0, 6), FONT_LAST, 0, 0, 0 };
    table['7'] = [_]i32{ P(0, 12), P(8, 12), P(8, 0), FONT_LAST, 0, 0, 0, 0, 0, 0 };
    table['8'] = [_]i32{ P(0, 0), P(8, 0), P(8, 12), P(0, 12), P(0, 0), FONT_UP, P(0, 6), P(8, 6), FONT_LAST, 0 };
    table['9'] = [_]i32{ P(8, 0), P(8, 12), P(0, 12), P(0, 7), P(8, 5), FONT_LAST, 0, 0, 0, 0 };

    table[' '] = [_]i32{ FONT_LAST, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    table['.'] = [_]i32{ P(3, 0), P(4, 0), FONT_LAST, 0, 0, 0, 0, 0, 0, 0 };
    table[','] = [_]i32{ P(2, 0), P(4, 2), FONT_LAST, 0, 0, 0, 0, 0, 0, 0 };
    table['-'] = [_]i32{ P(2, 6), P(6, 6), FONT_LAST, 0, 0, 0, 0, 0, 0, 0 };
    table['+'] = [_]i32{ P(1, 6), P(7, 6), FONT_UP, P(4, 9), P(4, 3), FONT_LAST, 0, 0, 0, 0 };
    table['!'] = [_]i32{ P(4, 0), P(3, 2), P(5, 2), P(4, 0), FONT_UP, P(4, 4), P(4, 12), FONT_LAST, 0, 0 };
    table['#'] = [_]i32{ P(0, 4), P(8, 4), P(6, 2), P(6, 10), P(8, 8), P(0, 8), P(2, 10), P(2, 2), FONT_LAST, 0 };
    table['^'] = [_]i32{ P(2, 6), P(4, 12), P(6, 6), FONT_LAST, 0, 0, 0, 0, 0, 0 };
    table['='] = [_]i32{ P(1, 4), P(7, 4), FONT_UP, P(1, 8), P(7, 8), FONT_LAST, 0, 0, 0, 0 };
    table['*'] = [_]i32{ P(0, 0), P(4, 12), P(8, 0), P(0, 8), P(8, 8), P(0, 0), FONT_LAST, 0, 0, 0 };
    table['_'] = [_]i32{ P(0, 0), P(8, 0), FONT_LAST, 0, 0, 0, 0, 0, 0, 0 };
    table['/'] = [_]i32{ P(0, 0), P(8, 12), FONT_LAST, 0, 0, 0, 0, 0, 0, 0 };
    table['\\'] = [_]i32{ P(0, 12), P(8, 0), FONT_LAST, 0, 0, 0, 0, 0, 0, 0 };
    table['@'] = [_]i32{ P(8, 4), P(4, 0), P(0, 4), P(0, 8), P(4, 12), P(8, 8), P(4, 4), P(3, 6), FONT_LAST, 0 };
    table['$'] = [_]i32{ P(6, 2), P(2, 6), P(6, 10), FONT_UP, P(4, 12), P(4, 0), FONT_LAST, 0, 0, 0 };
    table['&'] = [_]i32{ P(8, 0), P(4, 12), P(8, 8), P(0, 4), P(4, 0), P(8, 4), FONT_LAST, 0, 0, 0 };
    table['['] = [_]i32{ P(6, 0), P(2, 0), P(2, 12), P(6, 12), FONT_LAST, 0, 0, 0, 0, 0 };
    table[']'] = [_]i32{ P(2, 0), P(6, 0), P(6, 12), P(2, 12), FONT_LAST, 0, 0, 0, 0, 0 };
    table['('] = [_]i32{ P(6, 0), P(2, 4), P(2, 8), P(6, 12), FONT_LAST, 0, 0, 0, 0, 0 };
    table[')'] = [_]i32{ P(2, 0), P(6, 4), P(6, 8), P(2, 12), FONT_LAST, 0, 0, 0, 0, 0 };
    table['{'] = [_]i32{ P(6, 0), P(4, 2), P(4, 10), P(6, 12), FONT_UP, P(2, 6), P(4, 6), FONT_LAST, 0, 0 };
    table['}'] = [_]i32{ P(4, 0), P(6, 2), P(6, 10), P(4, 12), FONT_UP, P(6, 6), P(8, 6), FONT_LAST, 0, 0 };
    table['%'] = [_]i32{ P(0, 0), P(8, 12), FONT_UP, P(2, 10), P(2, 8), FONT_UP, P(6, 4), P(6, 2), FONT_LAST, 0 };
    table['<'] = [_]i32{ P(6, 0), P(2, 6), P(6, 12), FONT_LAST, 0, 0, 0, 0, 0, 0 };
    table['>'] = [_]i32{ P(2, 0), P(6, 6), P(2, 12), FONT_LAST, 0, 0, 0, 0, 0, 0 };
    table['|'] = [_]i32{ P(4, 0), P(4, 5), FONT_UP, P(4, 6), P(4, 12), FONT_LAST, 0, 0, 0, 0 };
    table[':'] = [_]i32{ P(4, 9), P(4, 7), FONT_UP, P(4, 5), P(4, 3), FONT_LAST, 0, 0, 0, 0 };
    table[';'] = [_]i32{ P(4, 9), P(4, 7), FONT_UP, P(4, 5), P(1, 2), FONT_LAST, 0, 0, 0, 0 };
    table['"'] = [_]i32{ P(2, 10), P(2, 6), FONT_UP, P(6, 10), P(6, 6), FONT_LAST, 0, 0, 0, 0 };
    table['\''] = [_]i32{ P(2, 6), P(6, 10), FONT_LAST, 0, 0, 0, 0, 0, 0, 0 };
    table['`'] = [_]i32{ P(2, 10), P(6, 6), FONT_LAST, 0, 0, 0, 0, 0, 0, 0 };
    table['~'] = [_]i32{ P(0, 4), P(2, 8), P(6, 4), P(8, 8), FONT_LAST, 0, 0, 0, 0, 0 };
    table['?'] = [_]i32{ P(0, 8), P(4, 12), P(8, 8), P(4, 4), FONT_UP, P(4, 1), P(4, 0), FONT_LAST, 0, 0 };

    // Letters 'A'..'Z' (ASCII 65..90)
    table['A'] = [_]i32{ P(0, 0), P(0, 12), P(8, 12), P(8, 0), FONT_UP, P(0, 6), P(8, 6), FONT_LAST, 0, 0 };
    table['B'] = [_]i32{ P(0, 0), P(0, 12), P(8, 12), P(8, 6), P(0, 6), FONT_UP, P(8, 6), P(8, 0), P(0, 0), FONT_LAST };
    table['C'] = [_]i32{ P(8, 12), P(0, 12), P(0, 0), P(8, 0), FONT_LAST, 0, 0, 0, 0, 0 };
    table['D'] = [_]i32{ P(0, 0), P(0, 12), P(8, 12), P(8, 0), P(0, 0), FONT_LAST, 0, 0, 0, 0 };
    table['E'] = [_]i32{ P(8, 12), P(0, 12), P(0, 0), P(8, 0), FONT_UP, P(0, 6), P(6, 6), FONT_LAST, 0, 0 };
    table['F'] = [_]i32{ P(0, 0), P(0, 12), P(8, 12), FONT_UP, P(0, 6), P(6, 6), FONT_LAST, 0, 0, 0 };
    table['G'] = [_]i32{ P(8, 12), P(0, 12), P(0, 0), P(8, 0), P(8, 6), P(4, 6), FONT_LAST, 0, 0, 0 };
    table['H'] = [_]i32{ P(0, 0), P(0, 12), FONT_UP, P(8, 0), P(8, 12), FONT_UP, P(0, 6), P(8, 6), FONT_LAST, 0 };
    table['I'] = [_]i32{ P(0, 12), P(8, 12), FONT_UP, P(4, 12), P(4, 0), FONT_UP, P(0, 0), P(8, 0), FONT_LAST, 0 };
    table['J'] = [_]i32{ P(8, 12), P(8, 0), P(0, 0), FONT_LAST, 0, 0, 0, 0, 0, 0 };
    table['K'] = [_]i32{ P(0, 0), P(0, 12), FONT_UP, P(8, 12), P(0, 6), P(8, 0), FONT_LAST, 0, 0, 0 };
    table['L'] = [_]i32{ P(0, 12), P(0, 0), P(8, 0), FONT_LAST, 0, 0, 0, 0, 0, 0 };
    table['M'] = [_]i32{ P(0, 0), P(0, 12), P(4, 6), P(8, 12), P(8, 0), FONT_LAST, 0, 0, 0, 0 };
    table['N'] = [_]i32{ P(0, 0), P(0, 12), P(8, 0), P(8, 12), FONT_LAST, 0, 0, 0, 0, 0 };
    table['O'] = [_]i32{ P(0, 0), P(8, 0), P(8, 12), P(0, 12), P(0, 0), FONT_LAST, 0, 0, 0, 0 };
    table['P'] = [_]i32{ P(0, 0), P(0, 12), P(8, 12), P(8, 6), P(0, 6), FONT_LAST, 0, 0, 0, 0 };
    table['Q'] = [_]i32{ P(0, 0), P(0, 12), P(8, 12), P(8, 4), P(0, 0), FONT_UP, P(4, 4), P(8, 0), FONT_LAST, 0 };
    table['R'] = [_]i32{ P(0, 0), P(0, 12), P(8, 12), P(8, 6), P(0, 5), FONT_UP, P(4, 5), P(8, 0), FONT_LAST, 0 };
    table['S'] = [_]i32{ P(8, 12), P(0, 12), P(0, 6), P(8, 6), P(8, 0), P(0, 0), FONT_LAST, 0, 0, 0 };
    table['T'] = [_]i32{ P(0, 12), P(8, 12), FONT_UP, P(4, 12), P(4, 0), FONT_LAST, 0, 0, 0, 0 };
    table['U'] = [_]i32{ P(0, 12), P(0, 0), P(8, 0), P(8, 12), FONT_LAST, 0, 0, 0, 0, 0 };
    table['V'] = [_]i32{ P(0, 12), P(4, 0), P(8, 12), FONT_LAST, 0, 0, 0, 0, 0, 0 };
    table['W'] = [_]i32{ P(0, 12), P(2, 0), P(4, 8), P(6, 0), P(8, 12), FONT_LAST, 0, 0, 0, 0 };
    table['X'] = [_]i32{ P(0, 0), P(8, 12), FONT_UP, P(0, 12), P(8, 0), FONT_LAST, 0, 0, 0, 0 };
    table['Y'] = [_]i32{ P(0, 12), P(4, 6), P(8, 12), FONT_UP, P(4, 6), P(4, 0), FONT_LAST, 0, 0, 0 };
    table['Z'] = [_]i32{ P(0, 12), P(8, 12), P(0, 0), P(8, 0), FONT_LAST, 0, 0, 0, 0, 0 };

    break :blk table;
};

pub fn drawCharWithFont(
    ctx: *Context,
    c: u8,
    pos: Vec3,
    size: f32,
    extents_only: bool,
) f32 {
    _ = size;

    const ir = ctx.current_context.font.imageRectForChar(c);
    const cw: f32 = @floatFromInt(ir.width);
    const ch: f32 = @floatFromInt(ir.height);

    if (!extents_only) {
        const engine = game.engine.instance();
        engine.renderer.drawImageRect(ctx, pos, Vec3.new(pos.x() + cw, pos.y() + ch, 0), ir);
    }

    return cw;
}

pub fn drawChar(
    ctx: *Context,
    c: u8,
    pos: Vec3,
    size: f32,
    extents_only: bool,
) f32 {
    const engine = game.engine.instance();

    if (ctx.current_context.font.image.id != 0) {
        return drawCharWithFont(ctx, c, pos, size, extents_only);
    }

    const pts = fnt[c];
    var next_moveto: bool = true;
    var start_position = Vec3.zero();

    var adv: f32 = 0;
    const x: f32 = 0;
    const y: f32 = 0;

    var i: usize = 0;
    while (i < 10) : (i += 1) {
        const delta = pts[i];
        if (delta == FONT_LAST) break;
        if (delta == FONT_UP) {
            next_moveto = true;
            continue;
        }

        const dx = @as(f32, @floatFromInt((delta >> 4) & 0xF)) * size;
        const dy = @as(f32, @floatFromInt((delta >> 0) & 0xF)) * -size;

        // if (c == '1') {
        //     std.debug.print("{} {}-{}\n", .{i, dx, dy});
        // }

        if (next_moveto) {
            start_position.data[0] = pos.x() + x + dx;
            start_position.data[1] = pos.y() + y + dy;
            if (x + dx > adv) {
                adv = x + dx + (size * 4);
            }
        } else {
            const next_position = Vec3.new(
                pos.x() + x + dx,
                pos.y() + y + dy,
                0,
            );

            if (x + dx > adv) {
                adv = x + dx + (size * 4);
            }

            if (!extents_only) {
                engine.renderer.drawLine(ctx, start_position, next_position);
            }

            start_position = next_position;
        }

        next_moveto = false;

        adv -= x;
        if (adv < 12 * size) {
            adv = 12 * size;
        }
    }

    return adv;
}

/// align: 0 = center, 1 = left (default), 2 = right
pub fn drawText(
    ctx: *Context,
    text: []const u8,
    pos: Vec3,
    size: f32,
    text_align: u8,
) f32 {
    var extents: f32 = 0;

    var x = pos.x();
    const y = pos.y();

    // get extents
    for (text) |c| {
        const p = Vec3.new(x, y, 0);
        var adv = drawChar(ctx, c, p, size, true);
        if (c == ' ') {
            adv = drawChar(ctx, '.', p, size, true) / 2.0;
        }
        extents += adv;
    }

    // center
    if (text_align == 0) {
        x -= extents / 2.0;
    }

    // right
    if (text_align == 2) {
        x -= extents;
    }

    // draw
    for (text) |c| {
        const p = Vec3.new(x, y + (-size * 0.5), 0);

        var adv = drawChar(ctx, c, p, size, false);
        if (c == ' ') {
            adv = drawChar(ctx, '.', p, size, true) / 2.0;
        }
        x += adv;
    }

    return x;
}
