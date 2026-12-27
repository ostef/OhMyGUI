/**
 * @brief Struct containing all styles for the default widgets.
 */
DefaultTheme :: struct {
    #as theme: Theme;

    // Theme stores pointers so the styles need to be stored somewhere persistent
    base: BoxStyle;
    accent: BoxStyle;
    text: TextStyle;
    header: TextStyle;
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
    color_preview: ColorPreviewStyle;
    combo: ComboStyle;
    tooltip: TooltipStyle;
    table: TableStyle;
    progress_bar: ProgressBarStyle;
    tree_node: TreeNodeStyle;
    collapsing_header: TreeNodeStyle;
    tab_bar: BoxStyle;
    tab: TabStyle;
    dock_space: DockSpaceStyle;
    container: ContainerStyle;
    debug_view: DebugViewStyle;
    grid_view: GridViewStyle;
}

/**
 * @brief General values used for setting up a default theme.
 */
DefaultThemeParameters :: struct {
    surface_color: RGBA8;
    accent_color: RGBA8;
    positive_color: RGBA8 = 0x10c94eff;
    negative_color: RGBA8 = 0xc92610ff;
    text_dark_color: RGBA8 = 0x0d0d0dff;
    text_light_color: RGBA8 = 0xf2f2f2ff;
    base_text_size: u8 = 16;
    rounding_factor: float = 1;
    border_factor: float = 1;
    font_regular: *Font;
    font_medium: *Font;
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
SetupDefaultTheme :: (
    theme: *DefaultTheme,
    using params: DefaultThemeParameters,
) {
    // Reset styles but keep the Theme struct intact
    old_theme := theme.theme;
    theme.* = .{};
    theme.theme = old_theme;

    button_base_background_color := MakeTone(surface_color, 0.25);

    {
        using theme.base;

        SetColors(*fill_colors, surface_color);
        corner_radiuses = .{rounding_factor,rounding_factor,rounding_factor,rounding_factor};
    }
    SetStyle(theme, "base", theme.base);

    {
        using theme.accent;

        SetColors(*fill_colors, accent_color);
        corner_radiuses = .{rounding_factor,rounding_factor,rounding_factor,rounding_factor};
    }
    SetStyle(theme, "accent", theme.accent);

    {
        using theme.text;

        font = ifx font_regular then font_regular else GetDefaultFont();
        text_size = base_text_size;
        text_color = ChooseTextColor(surface_color, text_dark_color, text_light_color);
    }
    SetStyle(theme, "text", theme.text);

    {
        using theme.header;

        font = ifx font_medium then font_medium else GetDefaultFontMedium();
        text_size = xx ceil(base_text_size * 1.1);
        text_color = ChooseTextColor(surface_color, text_dark_color, text_light_color);
    }
    SetStyle(theme, "header", theme.header);

    {
        using theme.clickable_text;

        normal.text.font = theme.text.font;
        normal.text.text_size = theme.text.text_size;
        disabled = normal;

        focused = normal;
        focused.text.text_effects |= .Underline;
        focused.cursor = GetSystemCursor(.Hand);

        hot = focused;
        active = focused;

        normal.text.text_color = accent_color;
        focused.text.text_color = Whiten(accent_color, 0.05);
        hot.text.text_color = Whiten(accent_color, 0.1);
        active.text.text_color = Whiten(accent_color, 0.1);
        disabled.text.text_color = SetAlpha(theme.text.text_color, 0.5);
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

        SetColors(*theme.button, button_base_background_color, ChooseTextColor(button_base_background_color, text_dark_color, text_light_color));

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
        SetColors(*focused.background.fill_colors, SetAlpha(theme.text.text_color, 0.25));

        hot = normal;
        SetColors(*hot.background.fill_colors, SetAlpha(theme.text.text_color, 0.15));

        active = normal;
        SetColors(*active.background.fill_colors, SetAlpha(theme.text.text_color, 0.2));

        disabled = normal;
        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button_small", theme.button_small);

    {
        using theme.button_accent;

        theme.button_accent = theme.button;

        SetColors(*theme.button_accent, accent_color, ChooseTextColor(accent_color, text_dark_color, text_light_color));

        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button_accent", theme.button_accent);

    {
        using theme.button_positive;

        theme.button_positive = theme.button;

        SetColors(*theme.button_positive, positive_color, ChooseTextColor(positive_color, text_dark_color, text_light_color));

        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button_positive", theme.button_positive);

    {
        using theme.button_negative;

        theme.button_negative = theme.button;

        SetColors(*theme.button_negative, negative_color, ChooseTextColor(negative_color, text_dark_color, text_light_color));

        SetAlpha(*disabled.text.text_color, 0.5);
    }
    SetStyle(theme, "button_negative", theme.button_negative);

    {
        theme.toggle = theme.button;

        using theme.toggle;

        active.background.fill_colors = MixColors(normal.background.fill_colors, accent_color, 0.25);
        active.background.border_size = border_factor * 2;
        SetColors(*active.background.border_colors, accent_color);
    }
    SetStyle(theme, "toggle", theme.toggle);

    {
        using theme.slider;

        background_size = 25;
        handle_size = .{15,19};

        normal.background.corner_radiuses = rounding_factor * Vec4f.{5,5,5,5};
        normal.background.padding = .{3,3,3,3};
        normal.background.border_size = border_factor * 1;
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.inner_shadow_size = 5;
        normal.background.inner_shadow_color = SetAlpha(Darken(button_base_background_color, 0.2), 0.4);
        normal.fill.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        normal.handle.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        normal.text = theme.text;
        normal.text.text_size = xx ceil(normal.text.text_size * 0.8);

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.slider, MakeTone(surface_color, 0.3), 0, accent_color);
    }
    SetStyle(theme, "slider", theme.slider);

    {
        using theme.fill_slider;

        background_size = 25;

        normal.background.corner_radiuses = rounding_factor * Vec4f.{5,5,5,5};
        normal.background.padding = .{3,3,3,3};
        normal.background.border_size = border_factor * 1;
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.inner_shadow_size = 5;
        normal.background.inner_shadow_color = SetAlpha(Darken(button_base_background_color, 0.2), 0.4);
        normal.fill.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        normal.handle.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        normal.text = theme.text;
        normal.text.text_size = xx ceil(normal.text.text_size * 0.8);

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.fill_slider, MakeTone(surface_color, 0.3), Whiten(accent_color, 0.1), 0);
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

        SetColors(*theme.knob_slider, MakeTone(surface_color, 0.3), Whiten(accent_color, 0.1), accent_color);
    }
    SetStyle(theme, "knob_slider", theme.knob_slider);

    {
        using theme.scrollbar;

        handle_size = .{32,8};

        normal.handle.corner_radiuses = Vec4f.{5,5,5,5} * rounding_factor;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.scrollbar, MakeTone(surface_color, 0.05), MakeTone(surface_color, 0.5));

        SetColors(*active.handle.fill_colors, Whiten(accent_color, 0.1));
    }
    SetStyle(theme, "scrollbar", theme.scrollbar);

    {
        using theme.text_input;

        SetColors(*cursor.fill_colors, ChooseTextColor(surface_color, text_dark_color, text_light_color));

        normal.background.corner_radiuses = rounding_factor * Vec4f.{6,6,6,6};
        normal.background.padding = .{10,6,10,6};
        normal.background.child_gap = .{4,4};
        normal.background.border_size = border_factor * 1;
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.inner_shadow_size = 5;
        normal.background.inner_shadow_color = SetAlpha(Darken(button_base_background_color, 0.2), 0.4);

        normal.text.font = theme.text.font;
        normal.text.text_size = theme.text.text_size;
        normal.preview = normal.text;
        normal.prefix = normal.text;
        normal.suffix = normal.text;

        focused = normal;
        focused.cursor = GetSystemCursor(.IBeam);
        hot = focused;
        active = hot;
        disabled = active;

        active.background.border_size = border_factor * 2;

        SetColors(*theme.text_input, button_base_background_color, accent_color, ChooseTextColor(button_base_background_color, text_dark_color, text_light_color));

        SetAlpha(*disabled.text.text_color, 0.5);
        SetAlpha(*disabled.preview.text_color, 0.25);
        SetAlpha(*disabled.prefix.text_color, 0.5);
        SetAlpha(*disabled.suffix.text_color, 0.5);
        SetAlpha(*disabled.background.fill_colors, 0.5);
    }
    SetStyle(theme, "text_input", theme.text_input);

    {
        using theme.checkbox;

        normal.background.corner_radiuses = rounding_factor * Vec4f.{4,4,4,4};
        normal.background.padding = .{2,2,2,2};
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.border_size = border_factor * 1;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.checkbox, button_base_background_color, accent_color);

        SetAlpha(*disabled.background.fill_colors, 0.5);
        SetAlpha(*disabled.checkmark.background_color, 0.5);
    }
    SetStyle(theme, "checkbox", theme.checkbox);

    {
        using theme.radio_button;

        normal.background.corner_radiuses = .{FLOAT32_INFINITY, FLOAT32_INFINITY, FLOAT32_INFINITY, FLOAT32_INFINITY};
        normal.active_mark.corner_radiuses = .{FLOAT32_INFINITY, FLOAT32_INFINITY, FLOAT32_INFINITY, FLOAT32_INFINITY};
        normal.background.padding = .{4,4,4,4};
        SetColors(*normal.background.border_colors, MakeTone(button_base_background_color, 0.3));
        normal.background.border_size = border_factor * 1;

        focused = normal;
        hot = normal;
        active = normal;
        disabled = normal;

        SetColors(*theme.radio_button, button_base_background_color, accent_color);

        SetAlpha(*disabled.background.fill_colors, 0.5);
        SetAlpha(*disabled.active_mark.fill_colors, 0.5);
    }
    SetStyle(theme, "radio_button", theme.radio_button);

    {
        using theme.menu_bar;

        child_gap = .{3,3};
        padding = .{2,2,2,2};

        SetColors(*fill_colors, surface_color);

        SetColors(*border_colors, MakeTone(surface_color, 0.3));
        border_size = border_factor * 1;
    }
    SetStyle(theme, "menu_bar", theme.menu_bar);

    {
        using theme.menu_item;

        button.normal.background.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        button.normal.background.padding = .{4,4,4,4};
        button.normal.background.child_gap = .{4,4};
        button.normal.text.font = theme.text.font;
        button.normal.text.text_size = xx Round(theme.text.text_size * 0.9);

        button.focused = button.normal;
        button.hot = button.normal;
        button.active = button.normal;
        button.disabled = button.normal;

        SetColors(*theme.menu_item.button, Darken(button_base_background_color, 0.1), ChooseTextColor(surface_color, text_dark_color, text_light_color));
        SetColors(*button.normal.background.fill_colors, 0);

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

        SetColors(*fill_colors, surface_color);
        SetColors(*border_colors, MakeTone(surface_color, 0.3));
        border_size = border_factor * 1;

        outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        outer_shadow_offset = .{0,3};
        outer_shadow_size = 5;
    }
    SetStyle(theme, "menu", theme.menu);

    {
        using theme.separator;

        padding = .{4,0,6,0};
        color_start = MakeRGBA8(0.5, 0.5, 0.5, 1);
        color_end = MakeRGBA8(0.5, 0.5, 0.5, 1);
        text = theme.text;
    }
    SetStyle(theme, "separator", theme.separator);

    {
        using theme.subwindow;

        background.padding = .{10,10,10,10};
        background.child_gap = .{6,6};

        background.corner_radiuses = rounding_factor * Vec4f.{6,6,6,6};

        SetColors(*background.fill_colors, surface_color);
        SetColors(*background.border_colors, MakeTone(surface_color, 0.3));
        background.border_size = border_factor * 1;

        background.outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        background.outer_shadow_offset = .{6,6};
        background.outer_shadow_size = 10;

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
            normal.background.border_size = border_factor * 1;
            normal.background.border_colors = theme.subwindow.background.border_colors;
            normal.background.styling_flags |= .NoBottomBorder;

            normal.text.font = theme.text.font;
            normal.text.text_size = theme.text.text_size;

            SetColors(*normal.background.fill_colors, MakeTone(surface_color, 0.1));
            normal.text.text_color = ChooseTextColor(normal.background.fill_colors.top_left, text_dark_color, text_light_color);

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

        popup = theme.menu.background;
        popup.padding = .{6,6,6,6};

        tab_bar.child_gap = .{6,6};
        tab_bar.padding = .{6,6,6,6};

        tab.animate = 0;
        tab.button = theme.menu_item.button;
        tab.close_button = theme.button_small;
        tab.min_width = -FLOAT32_INFINITY;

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
        label_and_slider.text_align = 1;

        dynamic_rgb_slider_color = true;
        dynamic_hsv_slider_color = true;
        dynamic_opacity_slider_color = true;

        slider_base: SliderStyle;
        slider_base.background_size = 21;
        slider_base.handle_size = .{8,25};
        slider_base.handle_outside_background = true;

        slider_base.normal.background.corner_radiuses = rounding_factor * Vec4f.{4,4,4,4};
        slider_base.normal.background.border_size = border_factor * 1;
        slider_base.normal.background.border_inset = -1;
        SetColors(*slider_base.normal.background.border_colors, MakeTone(surface_color, 0.3));

        // slider_base.normal.handle.background_color = 0;
        // slider_base.normal.handle.corner_radiuses = rounding_factor * Vec4f.{3,3,3,3};
        // slider_base.normal.handle.border_color = wheel.border_color;
        // slider_base.normal.handle.border_size = border_factor * 2;
        SetColors(*slider_base.normal.handle.fill_colors, wheel.border_color);
        // slider_base.normal.handle.border_color = MakeTone(button_base_background_color, 0.3);
        // slider_base.normal.handle.border_size = border_factor * 1;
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
    }
    SetStyle(theme, "color_picker", theme.color_picker);

    {
        using theme.color_input;

        number_input_gap = 4;
        preview_gap = 8;

        label_and_content = theme.label_and_content;
        red_input = theme.text_input;
        green_input = theme.text_input;
        blue_input = theme.text_input;
        alpha_input = theme.text_input;

        for * red_input.states {
            it.prefix.text_color = MakeRGBA8(1, 0, 0, 1);
        }
        for * green_input.states {
            it.prefix.text_color = MakeRGBA8(0, 1, 0, 1);
        }
        for * blue_input.states {
            it.prefix.text_color = MakeRGBA8(0, 0, 1, 1);
        }

        SetAlpha(*red_input.disabled.prefix.text_color, 0.5);
        SetAlpha(*green_input.disabled.prefix.text_color, 0.5);
        SetAlpha(*blue_input.disabled.prefix.text_color, 0.5);
    }
    SetStyle(theme, "color_input", theme.color_input);

    {
        using theme.color_preview;

        border_size = border_factor * 1;
        SetColors(*border_colors, MakeTone(button_base_background_color, 0.3));
        opacity_checkerboard_white = MakeTone(0xffffffff, 0.5);
        opacity_checkerboard_black = MakeTone(0x000000ff, 0.5);
    }
    SetStyle(theme, "color_preview", theme.color_preview);

    {
        using theme.combo;

        button = theme.button;
        menu = theme.menu;
        menu.max_width_px = FLOAT32_INFINITY;
        item = theme.menu_item;

        for * button.states {
            it.background.border_size = border_factor * 1;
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

        SetColors(*background.fill_colors, surface_color);
        SetColors(*background.border_colors, MakeTone(surface_color, 0.3));
        background.border_size = border_factor * 1;

        background.outer_shadow_color = MakeRGBA8(0,0,0,0.25);
        background.outer_shadow_offset = .{3,3};
        background.outer_shadow_size = 5;

        text = theme.text;
        text.text_size = xx Round(text.text_size * 0.9);
    }
    SetStyle(theme, "tooltip", theme.tooltip);

    {
        using theme.table;

        padding = .{1,1,1,1};
        corner_radiuses = rounding_factor * Vec4f.{4,4,4,4};
        SetColors(*border_colors, MakeTone(surface_color, 0.5));
        border_size = border_factor * 1;
        SetColors(*vertical_inner_border_colors, MakeTone(surface_color, 0.5));
        vertical_inner_border_size = border_factor * 3;

        header_sort_icon_size = 10;

        header_text = theme.text;
        header_text.font = ifx font_medium then font_medium else GetDefaultFontMedium();
        header_line_height := (header_text.font.ascent + header_text.font.descent) * header_text.text_size;

        header_row.cell_padding = .{8,8,8,8};
        header_row.cell_child_align = .{0, 0.5};
        SetColors(*header_row.background_colors, MakeTone(surface_color, 0.05));
        SetColors(*header_row.alternate_background_colors, MakeTone(surface_color, 0.05));
        header_row.height = header_line_height + header_row.cell_padding.y + header_row.cell_padding.w;
        header_row.border_color = MakeTone(surface_color, 0.5);
        header_row.border_size = border_factor * 1;

        rows.cell_padding = .{8,8,8,8};
        rows.cell_child_align = .{0, 0.5};
        SetColors(*rows.background_colors, MakeTone(surface_color, 0.1));
        SetColors(*rows.alternate_background_colors, MakeTone(surface_color, 0.2));

        rows.height = header_row.height;
    }
    SetStyle(theme, "table", theme.table);

    {
        using theme.progress_bar;

        height = 6;

        SetColors(*background.fill_colors, MakeTone(surface_color, 0.1));
        SetColors(*background.border_colors, MakeTone(surface_color, 0.4));
        background.border_size = border_factor * 1;
        background.corner_radiuses = Vec4f.{1,1,1,1} * height * 0.5;

        SetColors(*fill.fill_colors, accent_color);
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

        SetColors(*tree_item.focused.background.fill_colors, accent_color);
        SetColors(*tree_item.hot.background.fill_colors, Darken(accent_color, 0.1));
        SetColors(*tree_item.active.background.fill_colors, accent_color);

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

            it.text.font = ifx font_medium then font_medium else GetDefaultFontMedium();
        }

        indent = 0;
    }
    SetStyle(theme, "collapsing_header", theme.collapsing_header);

    {
        using theme.tab_bar;

        child_gap = .{4,0};
        padding = .{6,6,6,0};
        SetColors(*fill_colors, surface_color);

        styling_flags |= .NoTopBorder | .NoLeftBorder | .NoRightBorder;
        border_size = border_factor * 1;
        SetColors(*border_colors, MakeTone(surface_color, 0.4));
    }
    SetStyle(theme, "tab_bar", theme.tab_bar);

    {
        using theme.tab;

        button_color := MakeTone(surface_color, 0.1);
        button = theme.button;
        SetColors(*button, button_color, ChooseTextColor(button_color, text_dark_color, text_light_color));

        close_button = theme.button_small;
        close_button_size = 20.0;

        for * close_button.states {
            it.text.text_color = button.states[it_index].text.text_color;
        }

        for * button.states {
            it.background.padding = .{8,6,8,6};
            it.background.corner_radiuses = rounding_factor * Vec4f.{8,8,0,0};

            it.background.border_size = border_factor * 1;
            SetColors(*it.background.border_colors, MakeTone(button_color, 0.3));
            it.background.styling_flags |= .NoBottomBorder;

            it.background.outer_shadow_offset = .{5,4};
            it.background.outer_shadow_size = 10;
            it.background.outer_shadow_color = SetAlpha(0, 0.15);
        }

        button.active.background.border_size = border_factor * 2;
        button.active.background.styling_flags |= .NoBottomBorder;
        SetColors(*button.active.background.border_colors, accent_color);

        button.active.background.outer_shadow_color = SetAlpha(0, 0.3);
    }
    SetStyle(theme, "tab", theme.tab);

    {
        using theme.dock_space;

        tab_bar = theme.tab_bar;
        tab = theme.tab;

        SetColors(*resize_handle.focused.fill_colors, MakeTone(surface_color, 0.1));
        SetColors(*resize_handle.hot.fill_colors, MakeTone(surface_color, 0.1));
        SetColors(*resize_handle.active.fill_colors, Whiten(accent_color, 0.1));

        for * resize_handle.states {
            it.corner_radiuses = Vec4f.{1,1,1,1} * resize_handle_size * 0.5;
        }

        SetColors(*background.fill_colors, surface_color);

        SetColors(*target_split.fill_colors, SetAlpha(accent_color, 0.5));
        target_split.background_blur_size = 10;

        SetColors(*split_hint.border_colors, MakeRGBA8(0.7,0.7,0.7,1));
        split_hint.border_size = border_factor * 1;
        split_hint.border_inset = 2;
        SetColors(*split_hint.fill_colors, SetAlpha(accent_color, 0.5));
        split_hint.corner_radiuses = rounding_factor * Vec4f.{6,6,6,6};
        split_hint.outer_shadow_size = 4;
        split_hint.outer_shadow_color = MakeRGBA8(0,0,0,0.15);
        split_hint.background_blur_size = 10;
    }
    SetStyle(theme, "dock_space", theme.dock_space);

    {
        using theme.container;

        background.corner_radiuses = Vec4f.{6,6,6,6} * rounding_factor;
        background.padding = .{12,10,12,12};
        background.child_gap = .{6,6};

        SetColors(*background.border_colors, MakeTone(button_base_background_color, 0.3));
        SetAlpha(*background.border_colors, 0.25);
        background.border_size = border_factor * 1;

        header_padding = .{8, 8, 8, 0};

        horizontal_scrollbar = theme.scrollbar;
        vertical_scrollbar = theme.scrollbar;
    }
    SetStyle(theme, "container", theme.container);

    {
        using theme.debug_view;

        gap = 6;

        properties.padding = .{6,6,6,6};
        SetColors(*properties.fill_colors, MakeTone(surface_color, 0.1));
        SetColors(*properties.alternate_fill_colors, MakeTone(surface_color, 0.2));

        SetColors(*selected_overlay.fill_colors, SetAlpha(0x00ff00ff, 0.1));
        SetColors(*selected_overlay.border_colors, 0x00ff00ff);
        selected_overlay.border_size = border_factor * 1;

        SetColors(*hovered_overlay.fill_colors, SetAlpha(0x0000ffff, 0.1));
        SetColors(*hovered_overlay.border_colors, 0x0000ffff);
        hovered_overlay.border_size = border_factor * 1;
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
SetGlobalTextSize :: (theme: *Theme, new_size: u8) {
    Recurse :: (value: Any, ratio: float) {
        if value.type == type_info(TextStyle) {
            text_style := cast(*TextStyle, value.value_pointer);
            text_style.text_size = xx ifx ratio < 1 then floor(text_style.text_size * ratio) else ceil(text_style.text_size * ratio);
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

    ratio := new_size / cast(float, text.text_size);

    for theme.styles {
        Recurse(it, ratio);
    }
}
