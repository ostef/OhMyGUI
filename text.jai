#import "freetype";

// https://freetype.org/freetype2/docs/glyphs/glyphs-3.html

FontID :: u16;

Font :: struct {
    prev: *Font;
    next: *Font;

    id: FontID;

    filename: string;
    name: string;
    glyph_map: HashMap(u32, Glyph);
    resolution: u32;
    ascent, descent: float;
    space_advance: float;
    desired_underline_position: float;
    desired_underline_thickness: float;
    sdf_range: float;
    texture: TextureHandle;

    unicode_replacement_glyph: Glyph;
    ascii_glyphs: [128]Glyph;
}

FontConfig :: struct {
    resolution: u32 = 32;
    glyph_ranges: []GlyphRange = .[.{0x20, 0x7f}];
    atlas_width: u32 = 1024;
    atlas_height: u32 = 1024;
}

GlyphRange :: struct {
    start: u32;
    end: u32;
}

Glyph :: struct {
    codepoint: u32;
    texture_size: Vec2f;
    size: Vec2f;
    hori_bearing: Vec2f;
    vert_bearing: Vec2f;
    hori_advance: float;
    vert_advance: float;
    uv_rect: Vec4f;
}

g_ft_lib: FT_Library;

GetDefaultFont :: inline () -> *Font {
    return GetFont("__default");
}

GetDefaultFontMedium :: inline () -> *Font {
    return GetFont("__default_medium");
}

GetDefaultFontBold :: inline () -> *Font {
    return GetFont("__default_bold");
}

GetLineHeight :: inline (font: *Font, size: float) -> float {
    return (font.descent + font.ascent) * size;
}

Roboto_Regular :: #run EmbedFileContents("Assets/Roboto-Regular.ttf");
Roboto_Medium :: #run EmbedFileContents("Assets/Roboto-Medium.ttf");
Roboto_Bold :: #run EmbedFileContents("Assets/Roboto-Bold.ttf");

LoadDefaultFonts :: () {
    config: FontConfig;
    config.glyph_ranges = .[
        .{0x20, 0x7f}, // ASCII
        .{0xa0, 0x24f}, // Latin
        .{0x20A0, 0x20CF}, // Currency symbols
    ];

    regular := LoadFontFromMemory("__default", Roboto_Regular, config);
    assert(regular != null, "Could not load default regular font");

    medium := LoadFontFromMemory("__default_medium", Roboto_Medium, config);
    assert(medium != null, "Could not load default medium font");

    bold := LoadFontFromMemory("__default_bold", Roboto_Bold, config);
    assert(bold != null, "Could not load default bold font");
} @Profile

LoadFontFromFile :: (filename: string, config: FontConfig) -> *Font {
    return LoadFontFromFile(basename(filename), filename, config);
}

LoadFontFromFile :: (name: string, filename: string, config: FontConfig) -> *Font {
    contents, ok := read_entire_file(filename);
    if !ok {
        return null;
    }

    defer free(contents.data);

    font := LoadFontFromMemory(name, contents, config);
    if font {
        font.filename = filename;
    }

    return font;
} @Profile

LoadFontFromMemory :: (name: string, data: string, config: FontConfig) -> *Font {
    if !g_ft_lib {
        ft_err := FT_Init_FreeType(*g_ft_lib);
        if ft_err != xx FT_Err.Ok {
            log_error("Could not initialize FreeType");
            return null;
        }
    }

    existing_font := GetFont(name);
    if existing_font {
        return existing_font;
    }

    if config.resolution == 0 {
        return null;
    }

    ft_face: FT_Face;
    ft_err := FT_New_Memory_Face(g_ft_lib, data.data, xx data.count, 0, *ft_face);
    if ft_err != xx FT_Err.Ok {
        return null;
    }

    defer FT_Done_Face(ft_face);

    FT_Set_Pixel_Sizes(ft_face, 0, config.resolution);

    font := New(Font);
    font.id = context.omg.font_id_counter;
    context.omg.font_id_counter += 1;
    font.name = name;
    font.resolution = config.resolution;
    font.ascent = FractToFloat(ft_face.size.metrics.ascender) / cast(float, config.resolution);
    font.descent = -FractToFloat(ft_face.size.metrics.descender) / cast(float, config.resolution);
    font.desired_underline_position = ft_face.underline_position * Fract16ToFloat(ft_face.size.metrics.y_scale);
    font.desired_underline_position = -FractToFloat(xx font.desired_underline_position) / cast(float, config.resolution);
    font.desired_underline_thickness = ft_face.underline_thickness * Fract16ToFloat(ft_face.size.metrics.y_scale);
    font.desired_underline_thickness = FractToFloat(xx font.desired_underline_thickness) / cast(float, config.resolution);

    sdf_spread: s32 = 8;
    font.sdf_range = sdf_spread / cast(float, font.resolution);

    packer: RectPacker;
    packer.width = config.atlas_width;
    packer.height = config.atlas_height;
    packer.data = xx alloc(packer.width * packer.height * size_of(RGBA8));
    memset(packer.data, 0, packer.width * packer.height * size_of(RGBA8));
    defer free(packer.data);

    // Reserve a 1px by 1px white square
    packed, white_x, white_y := PackRect(*packer, 1, 1);
    assert(packed && white_x == 0 && white_y == 0);
    BlitPixel(*packer, 0xffffffff, white_x, white_y);

    space_glyph := LoadGlyph(font, #char " ", ft_face, *packer);
    if space_glyph {
        font.space_advance = space_glyph.hori_advance;
    }

    LoadGlyph(font, Unicode_Replacement, ft_face, *packer);

    for range: config.glyph_ranges {
        for i: range.start..range.end {
            LoadGlyph(font, i, ft_face, *packer);
        }
    }

    if context.omg.renderer_funcs.CreateRGBA8Texture {
        font.texture = context.omg.renderer_funcs.CreateRGBA8Texture(tprint("Font SDF Texture '%'", font.name), packer.data, packer.width, packer.height);
    }

    font.next = context.omg.fonts;
    if font.next {
        font.next.prev = font;
    }
    context.omg.fonts = font;

    return font;
} @Profile

DestroyFont :: (font: *Font) {
    if font.prev {
        font.prev.next = font.next;
    }
    if font.next {
        font.next.prev = font.prev;
    }

    if context.omg.fonts == font {
        context.omg.fonts = font.next;
    }

    if context.omg.renderer_funcs.DestroyTexture {
        context.omg.renderer_funcs.DestroyTexture(font.texture);
    }

    HashMapFree(*font.glyph_map);

    free(font);
} @Profile

GetFont :: (id: FontID) -> *Font {
    if !id {
        return null;
    }

    font := context.omg.fonts;
    while font {
        if font.id == id {
            return font;
        }

        font = font.next;
    }

    return null;
}

GetFont :: (name: string) -> *Font {
    font := context.omg.fonts;
    while font {
        if font.name == name {
            return font;
        }

        font = font.next;
    }

    return null;
}

GetFontID :: (name: string) -> FontID {
    font := context.omg.fonts;
    while font {
        if font.name == name {
            return font.id;
        }

        font = font.next;
    }

    return 0;
}

GetGlyph :: (font: *Font, codepoint: u32, replace_if_missing := true) -> *Glyph {
    if codepoint < 128 #no_abc {
        glyph := *font.ascii_glyphs[codepoint];
        if glyph.codepoint != codepoint {
            return ifx replace_if_missing then *font.unicode_replacement_glyph else null;
        }

        return glyph;
    } else if codepoint == Unicode_Replacement {
        if font.unicode_replacement_glyph.codepoint == codepoint {
            return *font.unicode_replacement_glyph;
        }

        return null;
    }

    glyph := HashMapGetPtr(*font.glyph_map, codepoint);
    if !glyph && replace_if_missing {
        return *font.unicode_replacement_glyph;
    }

    return glyph;
} @Profile

#scope_file

RectPacker :: struct {
    data: *RGBA8;
    width: u32;
    height: u32;
    cursor_x: u32;
    cursor_y: u32;
    row_end: u32;
}

PackRect :: (packer: *RectPacker, width: u32, height: u32) -> bool, x: u32, y: u32 {
    if width > packer.width || height > packer.height {
        return false, 0, 0;
    }

    if packer.cursor_y + height > packer.height {
        return false, 0, 0;
    }

    if packer.cursor_x + width > packer.width {
        packer.cursor_x = 0;
        packer.cursor_y = packer.row_end;
    }

    if packer.cursor_y + height > packer.height {
        return false, 0, 0;
    }

    x := packer.cursor_x;
    y := packer.cursor_y;

    packer.row_end = max(packer.row_end, packer.cursor_y + height);
    packer.cursor_x += width;

    return true, x, y;
}

BlitPixel :: (packer: *RectPacker, pixel: RGBA8, x: u32, y: u32) {
    if x >= packer.width || y >= packer.height {
        return;
    }

    index := y * packer.width + x;
    packer.data[index] = pixel;
}

BlitGlyph :: (packer: *RectPacker, bitmap_data: *u8, bitmap_x: u32, bitmap_y: u32, bitmap_width: u32, bitmap_height: u32, bitmap_pitch: u32) {
    if bitmap_width == 0 || bitmap_height == 0 {
        return;
    }

    for y: 0..bitmap_height - 1 {
        for x: 0..bitmap_width - 1 {
            index := (bitmap_y + y) * packer.width + (bitmap_x + x);
            value := bitmap_data[y * bitmap_pitch + x];
            packer.data[index] = PackRGBA8(255, 0, 0, value);
        }
    }
}

FractToFloat :: inline (value: s64) -> float {
    return cast(float, value) / 64.0;
}

Fract16ToFloat :: inline (value: s64) -> float {
    return cast(float, value) / 65536.0;
}

LoadGlyph :: (font: *Font, codepoint: u32, ft_face: FT_Face, packer: *RectPacker) -> *Glyph {
    if codepoint == Unicode_Replacement {
        existing_glyph := *font.unicode_replacement_glyph;
        if existing_glyph.codepoint == Unicode_Replacement {
            return existing_glyph;
        }
    } else if codepoint < 128 #no_abc {
        existing_glyph := *font.ascii_glyphs[codepoint];
        if existing_glyph.codepoint == codepoint {
            return existing_glyph;
        }
    } else {
        existing_glyph := HashMapGetPtr(*font.glyph_map, codepoint);
        if existing_glyph {
            return existing_glyph;
        }
    }

    char_index := FT_Get_Char_Index(ft_face, codepoint);
    if char_index == 0 {
        return null;
    }

    ft_err := FT_Load_Char(ft_face, codepoint, FT_LOAD_DEFAULT);
    if ft_err != xx FT_Err.Ok {
        log_error("Could not load glyph for codepoint %", codepoint);
        return null;
    }

    FT_Render_Glyph(ft_face.glyph, .NORMAL); // We want the SDF rendering to be based off the bitmap
    FT_Render_Glyph(ft_face.glyph, .SDF);

    slot := ft_face.glyph;

    glyph: Glyph;
    glyph.codepoint = codepoint;

    glyph.texture_size.x = slot.bitmap.width / cast(float, font.resolution);
    glyph.texture_size.y = slot.bitmap.rows / cast(float, font.resolution);
    glyph.size.x = FractToFloat(slot.metrics.width) / cast(float, font.resolution);
    glyph.size.y = FractToFloat(slot.metrics.height) / cast(float, font.resolution);
    glyph.hori_bearing.x =  FractToFloat(slot.metrics.horiBearingX) / cast(float, font.resolution);
    glyph.hori_bearing.y = -FractToFloat(slot.metrics.horiBearingY) / cast(float, font.resolution);
    glyph.vert_bearing.x =  FractToFloat(slot.metrics.vertBearingX) / cast(float, font.resolution);
    glyph.vert_bearing.y = -FractToFloat(slot.metrics.vertBearingY) / cast(float, font.resolution);
    glyph.hori_advance = FractToFloat(slot.metrics.horiAdvance) / cast(float, font.resolution);
    glyph.vert_advance = FractToFloat(slot.metrics.vertAdvance) / cast(float, font.resolution);

    assert(slot.bitmap.pixel_mode == xx FT_Pixel_Mode_.GRAY);
    bitmap_width := slot.bitmap.width;
    bitmap_height := slot.bitmap.rows;
    bitmap_pitch := cast(u32, slot.bitmap.pitch);
    packed, bitmap_x, bitmap_y := PackRect(packer, bitmap_width, bitmap_height);
    if !packed {
        log_error("Could not pack glyph for codepoint % into atlas (size is %, %)", codepoint, bitmap_width, bitmap_height);
        return null;
    }

    BlitGlyph(packer, slot.bitmap.buffer, bitmap_x, bitmap_y, bitmap_width, bitmap_height, bitmap_pitch);

    glyph.uv_rect = .{
        bitmap_x / cast(float, packer.width), bitmap_y / cast(float, packer.height),
        bitmap_width / cast(float, packer.width), bitmap_height / cast(float, packer.height),
    };
    glyph.uv_rect.zw += glyph.uv_rect.xy;

    if codepoint == Unicode_Replacement {
        font.unicode_replacement_glyph = glyph;
        return *font.unicode_replacement_glyph;
    } else if codepoint < 128 #no_abc {
        font.ascii_glyphs[codepoint] = glyph;
        return *font.ascii_glyphs[codepoint];
    } else {
        return HashMapInsert(*font.glyph_map, codepoint, glyph);
    }
} @Profile

#scope_export

TextGlyphIterator :: struct {
    text: string;
    font: *Font;
    font_size: float;
    bounds: Vec2f;
    include_newlines: bool;
    include_all_characters: bool;
    justify: bool;
    new_line := true;
    pen: Vec2f;
    computed_size: Vec2f;
}

ResetPen :: (using iter: *TextGlyphIterator) {
    new_line = true;
    pen = .{};
    computed_size = .{};
}

IterText :: inline (node: *Node) -> TextGlyphIterator {
    return .{
        text=node.text,
        font=GetFont(node.font_id),
        font_size=xx node.text_size,
    };
}

Newline :: (iter: *TextGlyphIterator) {
    iter.new_line = true;

    iter.computed_size.x = max(iter.computed_size.x, iter.pen.x);

    iter.pen.x = 0;
    iter.pen.y += (iter.font.descent + iter.font.ascent) * iter.font_size;

    iter.computed_size.y = max(iter.computed_size.y, iter.pen.y + iter.font.descent * iter.font_size);
}

/**
 * @brief Iterate over text glyphs.
 */
for_expansion :: (iter: *TextGlyphIterator, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    it: *Glyph;

    if !iter.font {
        return;
    }

    // @Todo @Hack
    if iter.pen == .{} {
        iter.pen.y = iter.font.ascent * iter.font_size;
    }

    for codepoint, it_index: MakeUtf8String(iter.text) {
        #scope_bind(iterators)(it, it_index);

        if codepoint == {
        case #char "\n";
            if iter.include_newlines || iter.include_all_characters {
                dummy_glyph := Glyph.{codepoint=codepoint};
                it = *dummy_glyph;
                #insert,scope(#scope_make(body_scope)) body;
            }

            Newline(iter);

        case #char "\t";
            if iter.include_all_characters {
                dummy_glyph := Glyph.{codepoint=codepoint};
                it = *dummy_glyph;
                #insert,scope(#scope_make(body_scope)) body;
            }

            iter.pen.x = SnapUp(iter.pen.x + iter.font.space_advance * iter.font_size, iter.font.space_advance * 4 * iter.font_size);
            iter.computed_size.x = max(iter.computed_size.x, iter.pen.x);
            iter.computed_size.y = max(iter.computed_size.y, iter.pen.y + iter.font.descent * iter.font_size);

        case;
            glyph := GetGlyph(iter.font, codepoint);
            if !glyph {
                continue;
            }

            it = glyph;
            #insert,scope(#scope_make(body_scope)) body;

            iter.computed_size.x = max(iter.computed_size.x, iter.pen.x + glyph.hori_advance * iter.font_size, iter.pen.x + (glyph.hori_bearing.x + glyph.size.x) * iter.font_size);
            iter.computed_size.y = max(iter.computed_size.y, iter.pen.y + iter.font.descent * iter.font_size);

            iter.pen.x += glyph.hori_advance * iter.font_size;

            iter.new_line = false;
        }
    }

    iter.computed_size.y = max(iter.computed_size.y, iter.pen.y + iter.font.descent * iter.font_size);
}

ComputeJustifiedLineSpacing :: (iter: *TextGlyphIterator, text: string) -> extra_spacing: float, num_gaps: int {
    pen_x := iter.pen.x;
    line_end_x := pen_x;
    num_gaps := 0;
    pending_gap := false;
    has_word := false;

    for :ByWord word: MakeUtf8String(text) {
        if word.spaces {
            for word.str {
                if it == #char "\n" || it == #char "\t" {
                    return 0, 0;
                }

                glyph := GetGlyph(iter.font, it);
                if glyph {
                    pen_x += glyph.hori_advance * iter.font_size;
                }
            }

            pending_gap = has_word;
        } else {
            word_text_length := 0.0;
            for word.str {
                glyph := GetGlyph(iter.font, it);
                if glyph {
                    word_text_length += glyph.hori_advance * iter.font_size;
                }
            }

            if word_text_length < iter.bounds.x && pen_x + word_text_length > iter.bounds.x {
                if num_gaps == 0 {
                    return 0, 0;
                }

                return max((iter.bounds.x - line_end_x) / num_gaps, 0), num_gaps;
            }

            if pending_gap {
                num_gaps += 1;
                pending_gap = false;
            }

            pen_x += word_text_length;
            line_end_x = pen_x;
            has_word = true;
        }
    }

    return 0, 0;
} @Profile

/**
 * @brief Iterate over word wrapped text glyphs.
 */
WordWrap :: (iter: *TextGlyphIterator, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    if !iter.font {
        return;
    }

    original_text := iter.text;
    defer iter.text = original_text;

    // @Todo @Hack
    if iter.pen == .{} {
        iter.pen.y = iter.font.ascent * iter.font_size;
    }

    justify_line_computed := false;
    justify_line_y := 0.0;
    justify_extra_spacing := 0.0;
    justify_gaps_left := 0;
    justify_line_has_word := false;
    justify_word_fits := false;

    it: *Glyph;
    it_index := 0;
    #scope_bind(iterators)(it, it_index);

    for :ByWord word, word_index: MakeUtf8String(original_text) {
        if !word.spaces {
            word_text_length := 0.0;
            for word.str {
                glyph := GetGlyph(iter.font, it);
                if !glyph {
                    continue;
                }

                word_text_length += glyph.hori_advance * iter.font_size;
            }

            if !justify_word_fits && word_text_length < iter.bounds.x && iter.pen.x + word_text_length > iter.bounds.x {
                Newline(iter);
            }

            justify_word_fits = false;
        }

        if iter.justify && (!justify_line_computed || iter.pen.y != justify_line_y) {
            remaining_text := string.{original_text.count - (word.str.data - original_text.data), word.str.data};

            justify_line_computed = true;
            justify_line_y = iter.pen.y;
            justify_extra_spacing, justify_gaps_left = ComputeJustifiedLineSpacing(iter, remaining_text);
            justify_line_has_word = false;
        }

        iter.text = word.str.as_string;
        for glyph, char_index: iter {
            defer it_index += 1;

            it = glyph;
            #insert,scope(#scope_make(body_scope)) body;
        }

        if iter.justify {
            if !word.spaces {
                justify_line_has_word = true;
            } else if justify_line_has_word && justify_gaps_left > 0 && iter.pen.y == justify_line_y {
                iter.pen.x += justify_extra_spacing;
                iter.computed_size.x = max(iter.computed_size.x, iter.pen.x);
                justify_gaps_left -= 1;
                justify_word_fits = true;
            }
        }
    }

    iter.computed_size.y = max(iter.computed_size.y, iter.pen.y + iter.font.descent * iter.font_size);
}

/**
 * @brief Iterate over text lines.
 */
Lines :: (iter: *TextGlyphIterator, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    it: struct {
        line_pen_start: Vec2f;
        line_pen_end: Vec2f;
    };
    it_index := 0;
    #scope_bind(iterators)(it, it_index);

    prev_include_newlines := iter.include_newlines;
    defer iter.include_newlines = prev_include_newlines;

    iter.include_newlines = true;

    // @Todo @Hack
    if iter.pen == .{} {
        iter.pen.y = iter.font.ascent * iter.font_size;
    }

    it.line_pen_start = iter.pen;
    it.line_pen_end = iter.pen;

    prev_pen := iter.pen;
    for glyph, glyph_index: iter {
        if it.line_pen_end != iter.pen && iter.pen.x == 0 {
            #insert,scope(#scope_make(body_scope)) body;

            it.line_pen_start = iter.pen;
        }

        it.line_pen_end = iter.pen;
        prev_pen = iter.pen;
    }

    if it.line_pen_end != iter.pen && iter.pen.x == 0 {
        #insert,scope(#scope_make(body_scope)) body;
    } else if it.line_pen_start != it.line_pen_end {
        it.line_pen_end = iter.pen;

        #insert,scope(#scope_make(body_scope)) body;
    }
}

/**
 * @brief Iterate over text word wrapped lines.
 */
WordWrappedLines :: (iter: *TextGlyphIterator, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    it: struct {
        line_pen_start: Vec2f;
        line_pen_end: Vec2f;
    };
    it_index := 0;
    #scope_bind(iterators)(it, it_index);

    prev_include_newlines := iter.include_newlines;
    defer iter.include_newlines = prev_include_newlines;

    iter.include_newlines = true;

    // @Todo @Hack
    if iter.pen == .{} {
        iter.pen.y = iter.font.ascent * iter.font_size;
    }

    it.line_pen_start = iter.pen;
    it.line_pen_end = iter.pen;

    prev_pen := iter.pen;
    for :WordWrap glyph, glyph_index: iter {
        if it.line_pen_end != iter.pen && iter.pen.x == 0 {
            #insert,scope(#scope_make(body_scope)) body;

            it.line_pen_start = iter.pen;
        }

        it.line_pen_end = iter.pen;
        prev_pen = iter.pen;
    }

    if it.line_pen_end != iter.pen && iter.pen.x == 0 {
        #insert,scope(#scope_make(body_scope)) body;
    } else if it.line_pen_start != it.line_pen_end {
        it.line_pen_end = iter.pen;

        #insert,scope(#scope_make(body_scope)) body;
    }
}

CalculateTextSize :: (font: *Font, size: float, text: string) -> Vec2f {
    iter: TextGlyphIterator;
    iter.font = font;
    iter.font_size = size;
    iter.text = text;
    for iter {}

    return iter.computed_size;
} @Profile

// WIP and untested
EllipsizeText :: (font: *Font, size: float, text: string, max_width: float, ellipsis := "...") -> string {
    ellipsis_size := CalculateTextSize(font, size, ellipsis);

    iter: TextGlyphIterator;
    iter.text = text;
    iter.font = font;
    iter.font_size = size;
    iter.include_all_characters = true;

    buffer: [..]u8;
    buffer.allocator = temp;
    array_reserve(*buffer, text.count);

    added_ellipses := false;
    for iter {
        if added_ellipses {
            if it.codepoint == #char "\n" {
                added_ellipses = false;
            }

            continue;
        }

        if iter.pen.x + it.hori_advance * size + ellipsis_size.x > max_width {
            array_add(*buffer, ..cast([]u8, ellipsis));
            added_ellipses = true;
        } else {
            EncodeCharacterAsUtf8(it.codepoint, *buffer);
        }
    }

    return xx buffer;
}
