/**
 * @brief Base theme struct
 *
 * Base theme struct. Simple record of name to Any value.
 *
 * @see DefaultTheme
 * @see Context.theme
 */
Theme :: struct {
    styles: HT.Table(string, Any); ///> Record of style name to Any value. Values are not owned by this table.
}

/**
 * @brief Set a value in the Theme's styles table
 */
SetStyle :: (theme: *Theme, name: string, value: Any) {
    HT.table_set(*theme.styles, name, value);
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

    exists, any := HT.table_find(*theme.styles, name);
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
    node.text_effects = style.text_effects;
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
    g_system_cursors[SystemCursor.Arrow] = PlatformCreateSystemCursor(.Arrow);
    g_system_cursors[SystemCursor.IBeam] = PlatformCreateSystemCursor(.IBeam);
    g_system_cursors[SystemCursor.Busy] = PlatformCreateSystemCursor(.Busy);
    g_system_cursors[SystemCursor.Crosshair] = PlatformCreateSystemCursor(.Crosshair);
    g_system_cursors[SystemCursor.ArrowBusy] = PlatformCreateSystemCursor(.ArrowBusy);
    g_system_cursors[SystemCursor.ResizeNWSE] = PlatformCreateSystemCursor(.ResizeNWSE);
    g_system_cursors[SystemCursor.ResizeNESW] = PlatformCreateSystemCursor(.ResizeNESW);
    g_system_cursors[SystemCursor.ResizeHorizontal] = PlatformCreateSystemCursor(.ResizeHorizontal);
    g_system_cursors[SystemCursor.ResizeVertical] = PlatformCreateSystemCursor(.ResizeVertical);
    g_system_cursors[SystemCursor.ResizeAll] = PlatformCreateSystemCursor(.ResizeAll);
    g_system_cursors[SystemCursor.Forbidden] = PlatformCreateSystemCursor(.Forbidden);
    g_system_cursors[SystemCursor.Hand] = PlatformCreateSystemCursor(.Hand);

    g_system_cursors[SystemCursor.EyeDropper] = CreateCursorFromFileContents(Eyedropper_Contents, 0, 1);

    SetCursor(g_system_cursors[SystemCursor.Arrow]);
}

DestroySystemCursors :: () {
    for * g_system_cursors {
        PlatformDestroyCursor(it.*);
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
    #import "stb_image";

    w, h: s32;
    stbi_set_flip_vertically_on_load(0);
    data := stbi_load_from_memory(contents.data, xx contents.count, *w, *h, null, 4);
    if !data {
        log_error("Could not create cursor image");
        return null;
    }

    defer stbi_image_free(data);

    return PlatformCreateRGBA8Cursor(data, xx w, xx h, hot_x_01, hot_y_01);
}

/**
 * @param hot_x_01 X offset of the cursor tip between 0 and 1.
 * @param hot_y_01 Y offset of the cursor tip between 0 and 1.
 */
CreateCursorFromFile :: (filename: string, hot_x_01: float, hot_y_01: float) -> PlatformCursorHandle {
    #import "stb_image";

    w, h: s32;
    stbi_set_flip_vertically_on_load(0);
    data := stbi_load(tprint("%\0", filename).data, *w, *h, null, 4);
    if !data {
        log_error("Could not create cursor image '%'", filename);
        return null;
    }

    defer stbi_image_free(data);

    return PlatformCreateRGBA8Cursor(data, xx w, xx h, hot_x_01, hot_y_01);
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

/**
 * @brief Struct containing all styles for the default widgets.
 */
DefaultTheme :: struct {
    #as theme: Theme;

    // Theme stores pointers so the styles need to be stored somewhere persistent
    base: BoxStyle;
    accent: BoxStyle;
    text: TextStyle;
    label_and_content: LabelAndContentStyle;
    clickable_text: ClickableTextStyle;
    button: ButtonStyle;
    button_small: ButtonStyle;
    button_accent: ButtonStyle;
    button_positive: ButtonStyle;
    button_negative: ButtonStyle;
    toggle: ButtonStyle;
    slider: SliderStyle;
    fill_slider: SliderStyle;
    knob_slider: SliderStyle;
    scrollbar: ScrollbarStyle;
    text_input: TextInputStyle;
    checkbox: CheckboxStyle;
    radio_button: RadioButtonStyle;
    menu_bar: BoxStyle;
    menu_item: MenuItemStyle;
    menu: MenuStyle;
    separator: SeparatorStyle;
    subwindow: SubwindowStyle;
    color_picker: ColorPickerStyle;
    color_input: ColorInputStyle;
    combo: ComboStyle;
    tooltip: TooltipStyle;
    table: TableStyle;
    progress_bar: ProgressBarStyle;
    tree_node: TreeNodeStyle;
    collapsing_header: TreeNodeStyle;
    tab_bar: TabBarStyle;
    tab: TabStyle;
    dock_space: DockSpaceStyle;
    scroll_view: ScrollViewStyle;
    debug_view: DebugViewStyle;
    grid_view: GridViewStyle;
}

g_default_theme_light: DefaultTheme;
g_default_theme_dark: DefaultTheme;

/**
 * @brief Retrieve the default light and dark themes.
 */
GetDefaultThemes :: inline () -> light: *Theme, dark: *Theme {
    return *g_default_theme_light, *g_default_theme_dark;
}

/**
 * @brief Easy setup of the DefaultTheme.
 *
 * Setup a DefaultTheme using a text size, a base color for the background and a base color for accentuation.
 */
SetupDefaultTheme :: (theme: *DefaultTheme, base_text_size: float, base_background_color: RGBA8, base_accent_color: RGBA8, rounding_factor := 1.0) {
    button_base_background_color := MakeTone(base_background_color, 0.25);

    {
        using theme.base;

        SetColors(*background_colors, base_background_color);
        corner_radiuses = .{rounding_factor,rounding_factor,rounding_factor,rounding_factor};
    }
    SetStyle(theme, "base", theme.base);

    {
        using theme.accent;

        SetColors(*background_colors, base_accent_color);
        corner_radiuses = .{rounding_factor,rounding_factor,rounding_factor,rounding_factor};
    }
    SetStyle(theme, "accent", theme.accent);

    {
        using theme.text;

        font = GetDefaultFont();
        text_size = base_text_size;
        text_color = ChooseTextColor(base_background_color);
    }
    SetStyle(theme, "text", theme.text);

    {
        using theme.clickable_text;

        normal.text.font = theme.text.font;
        normal.text.text_size = theme.text.text_size;

        focused = normal;
        focused.text.text_effects |= .Underline;
        focused.cursor = GetSystemCursor(.Hand);

        hot = focused;
        active = focused;
        disabled = focused;

        normal.text.text_color = ChooseTextColor(base_background_color);
        focused.text.text_color = base_accent_color;
        hot.text.text_color = Whiten(base_accent_color, 0.05);
        active.text.text_color = Whiten(base_accent_color, 0.1);
    }
    SetStyle(theme, "clickable_text", theme.clickable_text);

    {
        using theme.label_and_content;

        text = theme.text;
        child_gap = .{6,6};
    }
    SetStyle(theme, "label_and_content", theme.label_and_content);

    {
        using theme.button;

        normal.background.corner_radiuses = rounding_factor * Vec4f.{6,6,6,6};
        normal.background.padding = .{10,6,10,6};
        normal.background.child_gap = .{4,4};

        normal.text.font = theme.text.font;
        normal.text.text_size = theme.text.text_size;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.button, button_base_background_color);

        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button", theme.button);

    {
        using theme.button_small;

        normal.background.padding = .{5,5,5,5};
        normal.background.child_gap = .{4,4};
        normal.background.corner_radiuses = rounding_factor * Vec4f.{6,6,6,6};
        normal.text = theme.text;

        focused = normal;
        SetColors(*focused.background.background_colors, SetAlpha(theme.text.text_color, 0.25));

        hot = normal;
        SetColors(*hot.background.background_colors, SetAlpha(theme.text.text_color, 0.15));

        active = normal;
        SetColors(*active.background.background_colors, SetAlpha(theme.text.text_color, 0.2));

        disabled = normal;
        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button_small", theme.button_small);

    {
        using theme.button_accent;

        theme.button_accent = theme.button;

        SetColors(*theme.button_accent, base_accent_color);

        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button_accent", theme.button_accent);

    {
        using theme.button_positive;

        theme.button_positive = theme.button;

        SetColors(*theme.button_positive, 0x10c94eff);

        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button_positive", theme.button_positive);

    {
        using theme.button_negative;

        theme.button_negative = theme.button;

        SetColors(*theme.button_negative, 0xc92610ff);

        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button_negative", theme.button_negative);

    {
        theme.toggle = theme.button;

        using theme.toggle;

        active.background.background_colors = normal.background.background_colors;
        active.background.border_size = 2;
        SetColors(*active.background.border_colors, base_accent_color);
    }
    SetStyle(theme, "toggle", theme.toggle);

    {
        using theme.slider;

        background_size = 25;
        handle_size = .{15,19};

        normal.background.corner_radiuses = rounding_factor * Vec4f.{5,5,5,5};
        normal.background.padding = .{3,3,3,3};
        normal.background.border_size = 1;
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.inner_shadow_size = 5;
        normal.background.inner_shadow_color = SetAlpha(Darken(button_base_background_color, 0.2), 0.4);
        normal.fill.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        normal.handle.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        normal.text = theme.text;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.slider, MakeTone(base_background_color, 0.3), 0, base_accent_color);
    }
    SetStyle(theme, "slider", theme.slider);

    {
        using theme.fill_slider;

        background_size = 25;

        normal.background.corner_radiuses = rounding_factor * Vec4f.{5,5,5,5};
        normal.background.padding = .{3,3,3,3};
        normal.background.border_size = 1;
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.inner_shadow_size = 5;
        normal.background.inner_shadow_color = SetAlpha(Darken(button_base_background_color, 0.2), 0.4);
        normal.fill.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        normal.handle.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        normal.text = theme.text;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.fill_slider, MakeTone(base_background_color, 0.3), Whiten(base_accent_color, 0.1), 0);
    }
    SetStyle(theme, "fill_slider", theme.fill_slider);

    {
        using theme.knob_slider;

        background_size = 8;
        handle_size = .{15,15};
        handle_outside_background = true;

        normal.background.corner_radiuses = Vec4f.{1,1,1,1} * background_size * 0.5;
        normal.fill.corner_radiuses = Vec4f.{1,1,1,1} * background_size * 0.5;
        normal.handle.corner_radiuses = Vec4f.{1,1,1,1} * handle_size.x * 0.5;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.knob_slider, MakeTone(base_background_color, 0.3), Whiten(base_accent_color, 0.1), base_accent_color);
    }
    SetStyle(theme, "knob_slider", theme.knob_slider);

    {
        using theme.scrollbar;

        handle_size = .{32,8};

        normal.background.corner_radiuses = Vec4f.{1,1,1,1} * background_size * 0.5;
        normal.handle.corner_radiuses = Vec4f.{1,1,1,1} * handle_size.y * 0.5;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.scrollbar, MakeTone(base_background_color, 0.05), MakeTone(base_background_color, 0.5));

        SetColors(*active.handle.background_colors, Whiten(base_accent_color, 0.1));
    }
    SetStyle(theme, "scrollbar", theme.scrollbar);

    {
        using theme.text_input;

        SetColors(*cursor.background_colors, ChooseTextColor(base_background_color));

        normal.background.corner_radiuses = rounding_factor * Vec4f.{6,6,6,6};
        normal.background.padding = .{10,6,10,6};
        normal.background.child_gap = .{4,4};
        normal.background.border_size = 1;
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.inner_shadow_size = 5;
        normal.background.inner_shadow_color = SetAlpha(Darken(button_base_background_color, 0.2), 0.4);
        normal.text.font = theme.text.font;
        normal.text.text_size = theme.text.text_size;

        focused = normal;
        focused.cursor = GetSystemCursor(.IBeam);
        hot = focused;
        active = hot;
        disabled = active;

        active.background.border_size = 2;

        SetColors(*theme.text_input, button_base_background_color, base_accent_color);

        SetAlpha(*disabled.text.text_color, 0.5);
        SetAlpha(*disabled.background.background_colors, 0.5);
    }
    SetStyle(theme, "text_input", theme.text_input);

    {
        using theme.checkbox;

        normal.background.corner_radiuses = rounding_factor * Vec4f.{4,4,4,4};
        normal.background.padding = .{2,2,2,2};
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.border_size = 1;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.checkbox, button_base_background_color, base_accent_color);

        SetAlpha(*disabled.background.background_colors, 0.5);
        SetAlpha(*disabled.checkmark.background_color, 0.5);
    }
    SetStyle(theme, "checkbox", theme.checkbox);

    {
        using theme.radio_button;

        normal.background.corner_radiuses = rounding_factor * Vec4f.{1,1,1,1};
        normal.active_mark.corner_radiuses = rounding_factor * Vec4f.{1,1,1,1};
        normal.background.padding = .{2,2,2,2};
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.border_size = 1;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.radio_button, button_base_background_color, base_accent_color);

        SetAlpha(*disabled.background.background_colors, 0.5);
        SetAlpha(*disabled.active_mark.background_colors, 0.5);
    }
    SetStyle(theme, "radio_button", theme.radio_button);

    {
        using theme.menu_bar;

        child_gap = .{3,3};
        SetColors(*background_colors, base_background_color);
    }
    SetStyle(theme, "menu_bar", theme.menu_bar);

    {
        using theme.menu_item;

        button.normal.background.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        button.normal.background.padding = .{4,4,4,4};
        button.normal.background.child_gap = .{4,4};
        button.normal.text.font = theme.text.font;
        button.normal.text.text_size = Round(theme.text.text_size * 0.9);

        button.focused = button.normal;
        button.hot = button.normal;
        button.active = button.normal;
        button.disabled = button.normal;

        SetColors(*theme.menu_item.button, Darken(button_base_background_color, 0.1), ChooseTextColor(base_background_color));
        SetColors(*button.normal.background.background_colors, 0);

        SetAlpha(*button.disabled.text.text_color, 0.5);

        checkmark = theme.checkbox.active.checkmark;
        checkmark.background_color = button.active.text.text_color;
    }
    SetStyle(theme, "menu_item", theme.menu_item);

    {
        using theme.menu;

        max_height_px = 200;
        corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        padding = .{2,2,2,2};

        SetColors(*background_colors, base_background_color);
        SetColors(*border_colors, MakeTone(base_background_color, 0.3));
        border_size = 1;

        outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        outer_shadow_offset = .{0,3};
        outer_shadow_size = 5;
    }
    SetStyle(theme, "menu", theme.menu);

    {
        using theme.separator;

        color_start = MakeRGBA8(0.5, 0.5, 0.5, 1);
        color_end = MakeRGBA8(0.5, 0.5, 0.5, 1);
        text = theme.text;
    }
    SetStyle(theme, "separator", theme.separator);

    {
        using theme.subwindow;

        background.padding = .{10,10,10,10};
        background.child_gap = .{4,4};

        background.corner_radiuses = rounding_factor * Vec4f.{6,6,6,6};

        SetColors(*background.background_colors, base_background_color);
        SetColors(*background.border_colors, MakeTone(base_background_color, 0.3));
        background.border_size = 1;

        background.outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        background.outer_shadow_offset = .{6,6};
        background.outer_shadow_size = 5;

        docked_background = background;
        docked_background.corner_radiuses = rounding_factor * Vec4f.{0,0,0,0};
        docked_background.outer_shadow_color = 0;
        docked_background.outer_shadow_size = 0;
        docked_background.outer_shadow_offset = .{};

        {
            using title_bar;

            normal.background.padding = .{6,6,6,6};
            normal.background.child_gap = .{2,2};
            normal.background.corner_radiuses = rounding_factor * Vec4f.{6,6,0,0};

            normal.text.font = theme.text.font;
            normal.text.text_size = theme.text.text_size;

            SetColors(*normal.background.background_colors, MakeTone(base_background_color, 0.1));
            normal.text.text_color = ChooseTextColor(normal.background.background_colors.top_left);

            focused = normal;
            hot = normal;
            active = normal;
            disabled = normal;
        }

        title_bar.collapse_button = theme.button_small;
        title_bar.close_button = theme.button_small;

        horizontal_scrollbar = theme.scrollbar;
        vertical_scrollbar = theme.scrollbar;
    }
    SetStyle(theme, "subwindow", theme.subwindow);

    {
        using theme.color_picker;

        wheel.padding = .{5,5,5,5};

        wheel.border_color = MakeTone(0xffffffff, 0.3);
        wheel.outer_shadow_offset = .{wheel.border_size * 0.5, wheel.border_size * 0.5};
        wheel.outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        wheel.outer_shadow_size = 5;

        SetColors(*wheel.wheel_cursor.normal.border_colors, wheel.border_color);
        wheel.wheel_cursor.normal.outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        wheel.wheel_cursor.normal.outer_shadow_size = 2;

        wheel.wheel_cursor.focused = wheel.wheel_cursor.normal;

        wheel.wheel_cursor.hot = wheel.wheel_cursor.focused;
        wheel.wheel_cursor.hot.radius += 5;

        wheel.wheel_cursor.active = wheel.wheel_cursor.hot;

        wheel.triangle_cursor.normal.radius = 6;
        SetColors(*wheel.triangle_cursor.normal.border_colors, wheel.border_color);
        wheel.triangle_cursor.normal.outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        wheel.triangle_cursor.normal.outer_shadow_size = 2;

        wheel.triangle_cursor.focused = wheel.triangle_cursor.normal;

        wheel.triangle_cursor.hot = wheel.triangle_cursor.focused;
        wheel.triangle_cursor.hot.radius += 5;

        wheel.triangle_cursor.active = wheel.triangle_cursor.hot;

        label_and_slider = theme.label_and_content;
        label_and_slider.padding = .{2,2,2,2};
        label_and_slider.text_fill = 0.1;

        dynamic_rgb_slider_color = true;
        dynamic_hsv_slider_color = true;
        dynamic_opacity_slider_color = true;

        slider_base: SliderStyle;
        slider_base.background_size = 21;
        slider_base.handle_size = .{8,25};
        slider_base.handle_outside_background = true;

        slider_base.normal.background.corner_radiuses = rounding_factor * Vec4f.{4,4,4,4};
        slider_base.normal.background.border_size = 1;
        slider_base.normal.background.border_inset = -1;
        SetColors(*slider_base.normal.background.border_colors, MakeTone(base_background_color, 0.3));

        // slider_base.normal.handle.background_color = 0;
        // slider_base.normal.handle.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        // slider_base.normal.handle.border_color = wheel.border_color;
        // slider_base.normal.handle.border_size = 2;
        SetColors(*slider_base.normal.handle.background_colors, wheel.border_color);
        // slider_base.normal.handle.border_color = MakeTone(button_base_background_color, 0.3);
        // slider_base.normal.handle.border_size = 1;
        slider_base.normal.handle.outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        slider_base.normal.handle.outer_shadow_size = 2;

        slider_base.focused = slider_base.normal;
        slider_base.hot = slider_base.focused;
        slider_base.active = slider_base.hot;

        red_slider = slider_base;
        green_slider = slider_base;
        blue_slider = slider_base;
        hue_slider = slider_base;
        saturation_slider = slider_base;
        value_slider = slider_base;
        opacity_slider = slider_base;

        red_slider.focused.handle = red_slider.normal.handle;
        red_slider.hot.handle = red_slider.focused.handle;
        red_slider.active.handle = red_slider.hot.handle;

        green_slider.normal.handle = red_slider.normal.handle;
        green_slider.focused.handle = green_slider.normal.handle;
        green_slider.hot.handle = green_slider.focused.handle;
        green_slider.active.handle = green_slider.hot.handle;

        blue_slider.normal.handle = red_slider.normal.handle;
        blue_slider.focused.handle = blue_slider.normal.handle;
        blue_slider.hot.handle = blue_slider.focused.handle;
        blue_slider.active.handle = blue_slider.hot.handle;

        hue_slider.normal.handle = red_slider.normal.handle;
        hue_slider.focused.handle = hue_slider.normal.handle;
        hue_slider.hot.handle = hue_slider.focused.handle;
        hue_slider.active.handle = hue_slider.hot.handle;

        saturation_slider.normal.handle = red_slider.normal.handle;
        saturation_slider.focused.handle = saturation_slider.normal.handle;
        saturation_slider.hot.handle = saturation_slider.focused.handle;
        saturation_slider.active.handle = saturation_slider.hot.handle;

        value_slider.normal.handle = red_slider.normal.handle;
        value_slider.focused.handle = value_slider.normal.handle;
        value_slider.hot.handle = value_slider.focused.handle;
        value_slider.active.handle = value_slider.hot.handle;

        opacity_slider.normal.handle = red_slider.normal.handle;
        opacity_slider.focused.handle = opacity_slider.normal.handle;
        opacity_slider.hot.handle = opacity_slider.focused.handle;
        opacity_slider.active.handle = opacity_slider.hot.handle;

        opacity_checkerboard_white = MakeTone(0xffffffff, 0.5);
        opacity_checkerboard_black = MakeTone(0x000000ff, 0.5);

        preview.corner_radiuses = rounding_factor * Vec4f.{5,5,5,5};
        preview.border_size = 1;
        SetColors(*preview.border_colors, MakeTone(button_base_background_color, 0.3));
        preview.opacity_checkerboard_white = opacity_checkerboard_white;
        preview.opacity_checkerboard_black = opacity_checkerboard_black;
    }
    SetStyle(theme, "color_picker", theme.color_picker);

    {
        using theme.color_input;

        number_input_gap = 4;
        preview_gap = 8;

        label_and_content = theme.label_and_content;
        label_and_content.text_fill = 0.2;
        number_input = theme.text_input;
        preview = theme.color_picker.preview;
    }
    SetStyle(theme, "color_input", theme.color_input);

    {
        using theme.combo;

        button = theme.button;
        menu = theme.menu;
        menu.max_width_px = FLOAT32_INFINITY;
        item = theme.menu_item;

        for * button.states {
            it.background.border_size = 1;
            SetColors(*it.background.border_colors, MakeTone(button_base_background_color, 0.3));
        }

        menu.corner_radiuses.xy = .{};
        menu.corner_radiuses.zw = button.normal.background.corner_radiuses.zw;
        button.active.background.corner_radiuses.zw = .{};

        arrow_size = .{10, 6};
    }
    SetStyle(theme, "combo", theme.combo);

    {
        using theme.tooltip;

        background.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        background.padding = .{6,6,6,6};

        SetColors(*background.background_colors, base_background_color);
        SetColors(*background.border_colors, MakeTone(base_background_color, 0.3));
        background.border_size = 1;

        background.outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        background.outer_shadow_offset = .{3,3};
        background.outer_shadow_size = 5;

        text = theme.text;
        text.text_size = Round(text.text_size * 0.9);
    }
    SetStyle(theme, "tooltip", theme.tooltip);

    {
        using theme.table;

        padding = .{1,1,1,1};
        corner_radiuses = rounding_factor * Vec4f.{4,4,4,4};
        SetColors(*border_colors, MakeTone(base_background_color, 0.5));
        border_size = 1;
        SetColors(*vertical_inner_border_colors, MakeTone(base_background_color, 0.5));
        vertical_inner_border_size = 3;

        header_sort_icon_size = 10;

        header_text = theme.text;
        header_text.font = GetDefaultFontMedium();
        header_line_height := (header_text.font.ascent + header_text.font.descent) * header_text.text_size;

        header_row.cell_padding = .{8,8,8,8};
        header_row.cell_child_align = .{0, 0.5};
        SetColors(*header_row.background_colors, MakeTone(base_background_color, 0.05));
        SetColors(*header_row.alternate_background_colors, MakeTone(base_background_color, 0.05));
        header_row.height = header_line_height + header_row.cell_padding.y + header_row.cell_padding.w;
        header_row.border_color = MakeTone(base_background_color, 0.5);
        header_row.border_size = 1;

        rows.cell_padding = .{8,8,8,8};
        rows.cell_child_align = .{0, 0.5};
        SetColors(*rows.background_colors, MakeTone(base_background_color, 0.1));
        SetColors(*rows.alternate_background_colors, MakeTone(base_background_color, 0.2));

        rows.height = header_row.height;
    }
    SetStyle(theme, "table", theme.table);

    {
        using theme.progress_bar;

        height = 6;

        SetColors(*background.background_colors, MakeTone(base_background_color, 0.1));
        SetColors(*background.border_colors, MakeTone(base_background_color, 0.4));
        background.border_size = 1;
        background.corner_radiuses = Vec4f.{1,1,1,1} * height * 0.5;

        SetColors(*fill.background_colors, base_accent_color);
        fill.corner_radiuses = Vec4f.{1,1,1,1} * height * 0.5;
    }
    SetStyle(theme, "progress_bar", theme.progress_bar);

    {
        using theme.tree_node;

        for * tree_item.states {
            it.text = theme.text;
            it.background.padding = .{6,2,6,2};
            it.background.child_gap = .{8,0};
        }

        SetColors(*tree_item.focused.background.background_colors, base_accent_color);
        SetColors(*tree_item.hot.background.background_colors, Darken(base_accent_color, 0.1));
        SetColors(*tree_item.active.background.background_colors, base_accent_color);

        arrow_size = 8;
        arrow_style = .Chevron;

        indent = 10;
    }
    SetStyle(theme, "tree_node", theme.tree_node);

    {
        theme.collapsing_header = theme.tree_node;
        using theme.collapsing_header;

        tree_item = theme.button_accent;

        for * tree_item.states {
            it.background.child_gap = .{8,0};

            it.text.font = GetDefaultFontMedium();
        }

        indent = 0;
    }
    SetStyle(theme, "collapsing_header", theme.collapsing_header);

    {
        using theme.tab_bar;

        background.child_gap = .{2,0};
        background.padding = .{6,6,6,0};
        SetColors(*background.background_colors, base_background_color);

        child_align = .{0,1};
    }
    SetStyle(theme, "tab_bar", theme.tab_bar);

    {
        using theme.tab;

        button = theme.button_accent;
        close_button = theme.button_small;
        close_button_size = 20.0;

        for * button.states {
            it.background.padding = .{10,6,6,6};
            it.background.corner_radiuses = rounding_factor * Vec4f.{6,6,0,0};
        }
    }
    SetStyle(theme, "tab", theme.tab);

    {
        using theme.dock_space;

        tab_bar = theme.tab_bar;
        tab = theme.tab;

        SetColors(*resize_handle.focused.background_colors, MakeTone(base_background_color, 0.1));
        SetColors(*resize_handle.hot.background_colors, MakeTone(base_background_color, 0.1));
        SetColors(*resize_handle.active.background_colors, Whiten(base_accent_color, 0.1));

        for * resize_handle.states {
            it.corner_radiuses = Vec4f.{1,1,1,1} * resize_handle_size * 0.5;
        }

        SetColors(*background.background_colors, base_background_color);

        SetColors(*target_split.background_colors, SetAlpha(base_accent_color, 0.5));

        SetColors(*split_hint.border_colors, MakeRGBA8(0.7,0.7,0.7,1));
        split_hint.border_size = 1;
        split_hint.border_inset = 2;
        SetColors(*split_hint.background_colors, SetAlpha(base_accent_color, 0.5));
        split_hint.corner_radiuses = rounding_factor * Vec4f.{6,6,6,6};
        split_hint.outer_shadow_size = 4;
        split_hint.outer_shadow_color = MakeRGBA8(0,0,0,0.15);
    }
    SetStyle(theme, "dock_space", theme.dock_space);

    {
        using theme.scroll_view;

        background.corner_radiuses = Vec4f.{6,6,6,6} * rounding_factor;
        background.padding = .{1,1,1,1};

        SetColors(*background.border_colors, MakeTone(button_base_background_color, 0.3));
        SetAlpha(*background.border_colors, 0.25);
        background.border_size = 1;

        horizontal_scrollbar = theme.scrollbar;
        vertical_scrollbar = theme.scrollbar;
    }
    SetStyle(theme, "scroll_view", theme.scroll_view);

    {
        using theme.debug_view;

        gap = 6;

        properties.padding = .{6,6,6,6};
        SetColors(*properties.background_colors, MakeTone(base_background_color, 0.1));
        SetColors(*properties.alternate_background_colors, MakeTone(base_background_color, 0.2));

        SetColors(*selected_overlay.background_colors, SetAlpha(0x00ff00ff, 0.1));
        SetColors(*selected_overlay.border_colors, 0x00ff00ff);
        selected_overlay.border_size = 1;

        SetColors(*hovered_overlay.background_colors, SetAlpha(0x0000ffff, 0.1));
        SetColors(*hovered_overlay.border_colors, 0x0000ffff);
        hovered_overlay.border_size = 1;
    }
    SetStyle(theme, "debug_view", theme.debug_view);

    {
        using theme.grid_view;

        background.padding = .{6,6,6,6};
        background.child_gap = .{8,8};
    }
    SetStyle(theme, "grid_view", theme.grid_view);
}

/**
 * @brief Set a Theme's global text size.
 *
 * Set a Theme's global text size. Iterate over all the styles and scale all text_size fields in TextStyles accordingly.
 * The function fetches the "text" TextStyle as a base for how much scaling needs to be applied.
 */
SetGlobalTextSize :: (theme: *Theme, new_size: float) {
    Recurse :: (value: Any, ratio: float) {
        if value.type == type_info(TextStyle) {
            text_style := cast(*TextStyle, value.value_pointer);
            text_style.text_size = ifx ratio < 1 then floor(text_style.text_size * ratio) else ceil(text_style.text_size * ratio);
        } else if value.type.type == .STRUCT {
            struct_info := cast(*Type_Info_Struct, value.type);

            highest_offset := -1;
            for struct_info.members {
                if it.offset_in_bytes <= highest_offset {
                    continue;
                }

                highest_offset = it.offset_in_bytes;

                member: Any;
                member.value_pointer = value.value_pointer + it.offset_in_bytes;
                member.type = it.type;

                Recurse(member, ratio);
            }
        } else if value.type.type == .ARRAY {
            array_info := cast(*Type_Info_Array, value.type);

            for i: 0..array_info.array_count - 1 {
                member: Any;
                member.value_pointer = value.value_pointer + i * array_info.element_type.runtime_size;
                member.type = array_info.element_type;

                Recurse(member, ratio);
            }
        }
    }

    text := GetStyle(theme, "text", TextStyle);

    ratio := new_size / text.text_size;

    for theme.styles {
        Recurse(it, ratio);
    }
}
