/**
 * @brief Base theme struct
 *
 * Base theme struct. Simple record of name to Any value.
 *
 * @see DefaultTheme
 * @see Context.theme
 */
Theme :: struct {
    styles: HashMap(string, Any); ///> Record of style name to Any value. Values are not owned by this map.
}

/**
 * @brief Set a value in the Theme's styles map
 */
SetStyle :: (theme: *Theme, name: string, value: Any) {
    HashMapInsert(*theme.styles, name, value);
}

/**
 * @brief Ensure the provided style is not null.
 *
 * Fetch the style inside the active theme if it's null. Asserts that the result exists and is of the correct type.
 */
EnsureStyle :: inline (style: **$T, name: string) {
    if !style.* {
        style.* = GetStyle(name, T);
        assert(style.* != null, "Theme has no style named '%' of type %", name, T);
    }
}

/**
 * @brief Find a style by name in the active Theme.
 */
GetStyle :: inline (name: string, $T: Type) -> *T {
    return GetStyle(GetTheme(), name, T);
}

/**
 * @brief Find a style by name in the specified Theme.
 */
GetStyle :: (theme: *Theme, name: string, $T: Type) -> *T {
    if !theme {
        return null;
    }

    any, exists := HashMapGet(*theme.styles, name);
    if !exists {
        return null;
    }

    if any.type != type_info(T) {
        return null;
    }

    return xx any.value_pointer;
}

/**
 * @brief List of colors for a box
 *
 * Colors for each corners of a box.
 */
BoxColors :: struct {
    top_left: RGBA8;
    top_right: RGBA8;
    bottom_left: RGBA8;
    bottom_right: RGBA8;

    #overlay(top_left)
    corners: [4]RGBA8;
}

MakeBoxColors :: inline (color: RGBA8) -> BoxColors {
    return .{color, color, color, color};
}

/**
 * @brief Set the color of all corners of a BoxColors.
 */
SetColors :: inline (colors: *BoxColors, color: RGBA8) {
    colors.corners[0] = color;
    colors.corners[1] = color;
    colors.corners[2] = color;
    colors.corners[3] = color;
}

/**
 * @brief Interpolate corner colors.
 *
 * @param x Interpolation factor on the X axis between 0 and 1.
 * @param y Interpolation factor on the Y axis between 0 and 1.
 * @returns The interpolated color between all corners of the BoxColors.
 */
GetColor :: inline (colors: BoxColors, x: float, y: float) -> RGBA8 {
    x = clamp(x, 0, 1);
    y = clamp(y, 0, 1);

    a := MixColors(colors.top_left, colors.top_right, x);
    b := MixColors(colors.bottom_left, colors.bottom_right, x);
    return MixColors(a, b, y);
}

SetAlpha :: inline (colors: *BoxColors, alpha: float) {
    colors.* = SetAlpha(colors.*, alpha);
}

SetAlpha :: inline (colors: BoxColors, alpha: float) -> BoxColors {
    return .{
        SetAlpha(colors.corners[0], alpha),
        SetAlpha(colors.corners[1], alpha),
        SetAlpha(colors.corners[2], alpha),
        SetAlpha(colors.corners[3], alpha),
    };
}

/**
 * @brief Styling properties for a box.
 *
 * Styling properties for a box. Reflects what exists in the Node struct.
 */
BoxStyle :: struct {
    padding: Vec4b;   ///> Node padding, this affects layout.
    child_gap: Vec2b; ///> Node child gap, this affects layout.

    corner_radiuses: Vec4f;       ///> Radius for the top-left, top-right, bottom-left and bottom-right corners.
    background_colors: BoxColors; ///> Colors for each corner of the background.
    border_colors: BoxColors;     ///> Colors for each corner of the border.
    border_size: float;           ///> Thickness of the border.
    border_inset: float;          ///> Amount of inset applied to the border, positive means the border will be smaller than the background, negative means it will go outside.
    outer_shadow_size: float;
    outer_shadow_offset: Vec2f;
    outer_shadow_color: RGBA8;
    inner_shadow_size: float;
    inner_shadow_color: RGBA8;    ///> Size of the inner shadow. Warning: Currently a size greater than the smallest corner radius will produce visual artifacts (except for a size or min corner radius of 0)
    background_blur_size: float;
    styling_flags: NodeStylingFlags;
}

SetColors :: (using style: *StateStyle(BoxStyle), base_background_color: RGBA8) {
    SetColors(*normal.background_colors, base_background_color);
    SetColors(*focused.background_colors, Whiten(base_background_color, 0.05));
    SetColors(*hot.background_colors, Darken(base_background_color, 0.05));
    SetColors(*active.background_colors, Whiten(base_background_color, 0.1));
    SetColors(*disabled.background_colors, Darken(base_background_color, 0.1));
}

/**
 * @brief Apply the BoxStyle onto the Node.
 */
Apply :: inline (node: *Node, style: BoxStyle) {
    node.padding = style.padding;
    node.child_gap = style.child_gap;
    node.corner_radiuses = style.corner_radiuses;
    node.background_colors = style.background_colors;
    node.border_colors = style.border_colors;
    node.border_size = style.border_size;
    node.border_inset = style.border_inset;
    node.outer_shadow_size = style.outer_shadow_size;
    node.outer_shadow_offset = style.outer_shadow_offset;
    node.outer_shadow_color = style.outer_shadow_color;
    node.inner_shadow_size = style.inner_shadow_size;
    node.inner_shadow_color = style.inner_shadow_color;
    node.styling_flags |= style.styling_flags;
    SetBackgroundBlurSize(node, style.background_blur_size);
}

/**
 * @brief Styling properties for text.
 *
 * Styling properties for text. Reflects what exists in the Node struct.
 */
TextStyle :: struct {
    font: *Font;
    text_size: float;
    text_color: RGBA8;
    text_effects: TextEffects;
    outer_shadow_size: float;
    outer_shadow_offset: Vec2f;
    outer_shadow_color: RGBA8;
}

/**
 * @brief Apply the TextStyle onto the Node.
 */
Apply :: inline (node: *Node, style: TextStyle) {
    node.font = style.font;
    node.text_size = style.text_size;
    node.text_color = style.text_color;
    node.styling_flags |= GetNodeStylingFlags(style.text_effects);
    node.outer_shadow_size = style.outer_shadow_size;
    node.outer_shadow_offset = style.outer_shadow_offset;
}

/**
 * @brief Styles for each state of a Node.
 */
StateStyle :: struct(T: Type) {
    disabled: T;
    active: T;
    hot: T;
    focused: T;
    normal: T;

    #overlay(disabled)
    states: [Num_Node_States]T;
}

/**
 * List of cursors loaded and available by default.
 */
SystemCursor :: enum u8 {
    Arrow;
    IBeam;
    Busy;
    Crosshair;
    ArrowBusy;
    ResizeNWSE;
    ResizeNESW;
    ResizeHorizontal;
    ResizeVertical;
    ResizeAll;
    Forbidden;
    Hand;
    EyeDropper;

    Count;
}

/**
 * @brief Set the cursor for the current frame.
 *
 * Set the cursor for the current frame. The cursor is reset each frame.
 */
SetCursor :: inline (cursor: PlatformCursorHandle) {
    context.omg.cursor_this_frame = cursor;
}

#scope_file

g_system_cursors: [SystemCursor.Count]PlatformCursorHandle;

#scope_export

Eyedropper_Contents :: #run EmbedFileContents("eyedropper-cursor.png");

InitSystemCursors :: () {
    if context.omg.platform_funcs.CreateSystemCursor {
        CreateSystemCursor := context.omg.platform_funcs.CreateSystemCursor;

        g_system_cursors[SystemCursor.Arrow] = CreateSystemCursor(.Arrow);
        g_system_cursors[SystemCursor.IBeam] = CreateSystemCursor(.IBeam);
        g_system_cursors[SystemCursor.Busy] = CreateSystemCursor(.Busy);
        g_system_cursors[SystemCursor.Crosshair] = CreateSystemCursor(.Crosshair);
        g_system_cursors[SystemCursor.ArrowBusy] = CreateSystemCursor(.ArrowBusy);
        g_system_cursors[SystemCursor.ResizeNWSE] = CreateSystemCursor(.ResizeNWSE);
        g_system_cursors[SystemCursor.ResizeNESW] = CreateSystemCursor(.ResizeNESW);
        g_system_cursors[SystemCursor.ResizeHorizontal] = CreateSystemCursor(.ResizeHorizontal);
        g_system_cursors[SystemCursor.ResizeVertical] = CreateSystemCursor(.ResizeVertical);
        g_system_cursors[SystemCursor.ResizeAll] = CreateSystemCursor(.ResizeAll);
        g_system_cursors[SystemCursor.Forbidden] = CreateSystemCursor(.Forbidden);
        g_system_cursors[SystemCursor.Hand] = CreateSystemCursor(.Hand);
    }

    g_system_cursors[SystemCursor.EyeDropper] = CreateCursorFromFileContents(Eyedropper_Contents, 0, 1);

    SetCursor(g_system_cursors[SystemCursor.Arrow]);
}

DestroySystemCursors :: () {
    for * g_system_cursors {
        DestroyCursor(it.*);
        it.* = null;
    }
}

GetSystemCursor :: inline (cursor: SystemCursor) -> PlatformCursorHandle {
    return g_system_cursors[cursor];
}

/**
 * @brief Should a node be able to affect the cursor icon ?
 */
HasCursorControl :: (node: *Node) -> bool {
    if node.state_flags & .Disabled {
        return false;
    }
    if node.state_flags & .Active {
        return IsCapturingMouse(node) || (node.state_flags & .Focused) != 0;
    }

    return node.state_flags != 0;
}

/**
 * @param hot_x_01 X offset of the cursor tip between 0 and 1.
 * @param hot_y_01 Y offset of the cursor tip between 0 and 1.
 */
CreateCursorFromFileContents :: (contents: string, hot_x_01: float, hot_y_01: float) -> PlatformCursorHandle {
    if !context.omg.platform_funcs.CreateRGBA8Cursor {
        return null;
    }

    #import "stb_image";

    w, h: s32;
    stbi_set_flip_vertically_on_load(0);
    data := stbi_load_from_memory(contents.data, xx contents.count, *w, *h, null, 4);
    if !data {
        log_error("Could not create cursor image");
        return null;
    }

    defer stbi_image_free(data);

    return context.omg.platform_funcs.CreateRGBA8Cursor(data, xx w, xx h, hot_x_01, hot_y_01);
}

/**
 * @param hot_x_01 X offset of the cursor tip between 0 and 1.
 * @param hot_y_01 Y offset of the cursor tip between 0 and 1.
 */
CreateCursorFromFile :: (filename: string, hot_x_01: float, hot_y_01: float) -> PlatformCursorHandle {
    if !context.omg.platform_funcs.CreateRGBA8Cursor {
        return null;
    }

    #import "stb_image";

    w, h: s32;
    stbi_set_flip_vertically_on_load(0);
    data := stbi_load(tprint("%\0", filename).data, *w, *h, null, 4);
    if !data {
        log_error("Could not create cursor image '%'", filename);
        return null;
    }

    defer stbi_image_free(data);

    return context.omg.platform_funcs.CreateRGBA8Cursor(data, xx w, xx h, hot_x_01, hot_y_01);
}

DestroyCursor :: inline (cursor: PlatformCursorHandle) {
    if context.omg.platform_funcs.DestroyCursor {
        context.omg.platform_funcs.DestroyCursor(cursor);
    }
}

AnimFunc :: enum u8 {
    Linear;
    CubicIn;
    CubicOut;
    CubicInOut;
    ElasticIn;
    ElasticOut;
    ElasticInOut;
    BackIn;
    BackOut;
    BackInOut;
}

Animate :: inline (a: float, b: float, t: float, func: AnimFunc) -> float {
    if #complete func == {
    case .Linear;
        // t = t
    case .CubicIn;
        t = t * t * t;
    case .CubicOut;
        t = 1 - t;
        t = 1 - (t * t * t);
    case .CubicInOut;
        if t < 0.5 {
            t = 4 * t * t * t;
        } else {
            t = -2 * t;
            t = 1 - (t * t * t) * 0.5;
        }
    case .ElasticIn;
        if t > 0 && t < 1 {
            t = -pow(2, 10 * t - 10) * sin(t * 10 - 10.75) * (2 * PI / 3);
        }
    case .ElasticOut;
        if t > 0 && t < 1 {
            t = 1 + pow(2, -10 * t) * sin((t * 10 - 10.75) * (2 * PI / 3));
        }
    case .ElasticInOut;
        if t > 0 {
            if t < 0.5 {
                t = -pow(2, 20 * t - 10) * sin(t * 20 - 11.125) * (2 * PI / 4.5) / 2;
            } else if t < 1 {
                t = 1 + pow(2, -20 * t + 10) * sin(t * 20 - 11.125) * (2 * PI / 4.5) / 2;
            }
        }
    case .BackIn;
        C1 :: 1.70158;
        C3 :: C1 + 1;
        t = C3 * t * t * t - C1 * t * t;
    case .BackOut;
        C1 :: 1.70158;
        C3 :: C1 + 1;
        t -= 1;
        t = 1 + C3 * t * t * t + C1 * t * t;
    case .BackInOut;
        C1 :: 1.70158;
        C2 :: C1 * 1.525;
        if t < 0.5 {
            t = t * 2;
            t = (t * t * ((C2 + 1) * t - C2)) / 2;
        } else {
            t = t * 2 - 2;
            t = (t * t * ((C2 + 1) * t + C2) + 2) / 2;
        }
    }

    return a * (1 - t) + b * t;
}

Animate :: inline (a: Vec2f, b: Vec2f, t: float, func: AnimFunc) -> Vec2f {
    return .{
        Animate(a.x, b.x, t, func),
        Animate(a.y, b.y, t, func),
    };
}

Animate :: inline (a: Vec4f, b: Vec4f, t: float, func: AnimFunc) -> Vec4f {
    return .{
        Animate(a.x, b.x, t, func),
        Animate(a.y, b.y, t, func),
        Animate(a.z, b.z, t, func),
        Animate(a.w, b.w, t, func),
    };
}

Animate :: inline (a: RGBA8, b: RGBA8, t: float, func: AnimFunc) -> RGBA8 {
    a4f := ToVec4f(a);
    b4f := ToVec4f(b);

    return MakeRGBA8(
        Animate(a4f.x, b4f.x, t, func),
        Animate(a4f.y, b4f.y, t, func),
        Animate(a4f.z, b4f.z, t, func),
        Animate(a4f.w, b4f.w, t, func),
    );
}

AnimateStyle :: (a: $T, b: T, t: float, func: AnimFunc) -> T {
    if t < 0 {
        return a;
    }
    if t > 1 {
        return b;
    }

    result: T;

    #insert -> string {
        AppendAnimate :: (builder: *String_Builder, name: string, type: *Type_Info) {
            if type == type_info(Vec2f) || type == type_info(Vec4f) || type == type_info(RGBA8) {
                print_to_builder(*builder, "result.%1 = Animate(a.%1, b.%1, t, func);\n", name);
            } else if type.kind == {
            case .VARIANT;
                variant := cast(*Type_Info_Variant, type);
                AppendAnimate(builder, name, variant.variant_of);
            case .FLOAT;
                print_to_builder(*builder, "result.%1 = xx Animate(xx a.%1, b.%1, t, func);\n", name);
            case .INTEGER;
                print_to_builder(*builder, "result.%1 = xx Animate(xx a.%1, b.%1, t, func);\n", name);
            case .STRUCT;
                struct_type := cast(*Type_Info_Struct, type);
                for struct_type.members {
                    AppendAnimate(builder, tprint("%.%", name, it.name), it.type);
                }
            case .ARRAY;
                array_type := cast(*Type_Info_Array, type);
                if array_type.array_type != .FIXED {
                    return;
                }

                print_to_builder(*builder, "for result.%1 {\n", name);
                AppendAnimate(builder, tprint("%[it_index]", name), array_type.element_type);
                print_to_builder(*builder, "}\n");
            }
        }

        builder: String_Builder;

        info := type_info(T);
        for info.members {
            AppendAnimate(*builder, it.name, it.type);
        }

        return builder_to_string(*builder);
    }

    return result;
}
