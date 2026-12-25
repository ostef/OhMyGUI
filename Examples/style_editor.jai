g_style_editor: struct {
    opened := false;
    theme_parameters: OMG.DefaultThemeParameters;
    overall_blur_size := 10.0;
    overall_opacity := 0.3;
    apply_blur_and_transparency_on: enum_flags {
        Menus;
        Subwindows;
        Inputs;
        ComboPopups;
    };
};

g_theme: OMG.DefaultTheme;

ThemeColors :: struct {
    surface_color: OMG.RGBA8;
    accent_color: OMG.RGBA8;

    pink_color: OMG.RGBA8;
    mauve_color: OMG.RGBA8;
    red_color: OMG.RGBA8;
    orange_color: OMG.RGBA8;
    yellow_color: OMG.RGBA8;
    green_color: OMG.RGBA8;
    blue_color: OMG.RGBA8;

    text_dark_color: OMG.RGBA8 = 0x0d0d0dff;
    text_light_color: OMG.RGBA8 = 0xf2f2f2ff;

    #overlay(pink_color)
    colors: [7]OMG.RGBA8;

    Color_Names: [7]string : .[
        "Pink", "Mauve", "Red", "Orange", "Yellow", "Green", "Blue",
    ];
}

g_themes: struct {
    default_dark: ThemeColors;
    default_light: ThemeColors;
    monokai: ThemeColors;
    monokai_light: ThemeColors;
    catppuccin_latte: ThemeColors;
    catppuccin_frappe: ThemeColors;
    catppuccin_macchiato: ThemeColors;
    catppuccin_mocha: ThemeColors;
    tokyo_night: ThemeColors;
    tokyo_night_light: ThemeColors;
    solarized_dark: ThemeColors;
}

SetThemeColors :: (params: *OMG.DefaultThemeParameters, colors: ThemeColors, accent_color_index := -1) {
    params.surface_color = colors.surface_color;
    params.accent_color = ifx accent_color_index < 0 then colors.accent_color else colors.colors[accent_color_index];
    params.positive_color = colors.green_color;
    params.negative_color = colors.red_color;
    params.text_dark_color = colors.text_dark_color;
    params.text_light_color = colors.text_light_color;
}

SetThemeColors :: (colors: ThemeColors, accent_color_index := -1) {
    SetThemeColors(*g_style_editor.theme_parameters, colors, accent_color_index);
    OMG.SetupDefaultTheme(*g_theme, g_style_editor.theme_parameters);
}

InitThemes :: () {
    using g_themes;

    default_dark.red_color = OMG.MakeRGBA8(0.8, 0.3, 0.2, 1);
    default_dark.green_color = OMG.MakeRGBA8(0.2, 0.8, 0.3, 1);
    default_dark.blue_color = OMG.MakeRGBA8(0.3, 0.5, 0.8, 1);
    default_dark.surface_color = OMG.MakeRGBA8(0.08, 0.08, 0.08, 1);
    default_dark.accent_color = default_dark.blue_color;

    default_light.red_color = OMG.MakeRGBA8(0.8, 0.3, 0.2, 1);
    default_light.green_color = OMG.MakeRGBA8(0.2, 0.8, 0.3, 1);
    default_light.blue_color = OMG.MakeRGBA8(0.3, 0.5, 0.8, 1);
    default_light.surface_color = OMG.MakeRGBA8(0.8, 0.8, 0.8, 1);
    default_light.accent_color = default_light.blue_color;

    monokai.red_color = 0xff6188ff;
    monokai.orange_color = 0xfc9867ff;
    monokai.yellow_color = 0xffd866ff;
    monokai.green_color = 0xa9dc76ff;
    monokai.blue_color = 0x78dce8ff;
    monokai.mauve_color = 0xab9df2ff;
    monokai.surface_color = 0x221f22ff;
    monokai.accent_color = monokai.blue_color;
    monokai.text_dark_color = 0x221f22ff;
    monokai.text_light_color = 0xfefaf9ff;

    monokai_light.red_color = 0xe14775ff;
    monokai_light.orange_color = 0xe16032ff;
    monokai_light.yellow_color = 0xcc7a0aff;
    monokai_light.green_color = 0x269d69ff;
    monokai_light.blue_color = 0x1c8ca8ff;
    monokai_light.mauve_color = 0x7058beff;
    monokai_light.surface_color = 0xfefaf9ff;
    monokai_light.accent_color = monokai_light.blue_color;
    monokai_light.text_dark_color = 0x221f22ff;
    monokai_light.text_light_color = 0xfefaf9ff;

    catppuccin_latte.pink_color = 0xea76cbff;
    catppuccin_latte.mauve_color = 0x8839efff;
    catppuccin_latte.red_color = 0xd20f39ff;
    catppuccin_latte.orange_color = 0xfe640bff;
    catppuccin_latte.yellow_color = 0xdf8e1dff;
    catppuccin_latte.green_color = 0x40a02bff;
    catppuccin_latte.blue_color = 0x1e66f5ff;
    catppuccin_latte.surface_color = 0xeff1f5ff;
    catppuccin_latte.accent_color = catppuccin_latte.blue_color;
    catppuccin_latte.text_dark_color = 0x4c4f69ff;
    catppuccin_latte.text_light_color = 0xeff1f5ff;

    catppuccin_frappe.pink_color = 0xf4b8e4ff;
    catppuccin_frappe.mauve_color = 0xca9ee6ff;
    catppuccin_frappe.red_color = 0xe78284ff;
    catppuccin_frappe.orange_color = 0xef9f76ff;
    catppuccin_frappe.yellow_color = 0xe5c890ff;
    catppuccin_frappe.green_color = 0xa6d189ff;
    catppuccin_frappe.blue_color = 0x8caaeeff;
    catppuccin_frappe.surface_color = 0x303446ff;
    catppuccin_frappe.accent_color = catppuccin_frappe.blue_color;
    catppuccin_frappe.text_dark_color = 0x303446ff;
    catppuccin_frappe.text_light_color = 0xc6d0f5ff;

    catppuccin_macchiato.pink_color = 0xf5bde6ff;
    catppuccin_macchiato.mauve_color = 0xc6a0f6ff;
    catppuccin_macchiato.red_color = 0xed8796ff;
    catppuccin_macchiato.orange_color = 0xf5a97fff;
    catppuccin_macchiato.yellow_color = 0xeed49fff;
    catppuccin_macchiato.green_color = 0xa6da95ff;
    catppuccin_macchiato.blue_color = 0x8aadf4ff;
    catppuccin_macchiato.surface_color = 0x24273aff;
    catppuccin_macchiato.accent_color = catppuccin_macchiato.blue_color;
    catppuccin_macchiato.text_dark_color = 0x24273aff;
    catppuccin_macchiato.text_light_color = 0xcad3f5ff;

    catppuccin_mocha.pink_color = 0xf5c2e7ff;
    catppuccin_mocha.mauve_color = 0xcba6f7ff;
    catppuccin_mocha.red_color = 0xf38ba8ff;
    catppuccin_mocha.orange_color = 0xfab387ff;
    catppuccin_mocha.yellow_color = 0xf9e2afff;
    catppuccin_mocha.green_color = 0xa6e3a1ff;
    catppuccin_mocha.blue_color = 0x89b4faff;
    catppuccin_mocha.surface_color = 0x1e1e2eff;
    catppuccin_mocha.accent_color = catppuccin_mocha.blue_color;
    catppuccin_mocha.text_dark_color = 0x1e1e2eff;
    catppuccin_mocha.text_light_color = 0xcdd6f4ff;

    tokyo_night.pink_color = 0xf7768eff;
    tokyo_night.mauve_color = 0xbb9af7ff;
    tokyo_night.red_color = 0xdb4b4bff;
    tokyo_night.orange_color = 0xff9e64ff;
    tokyo_night.yellow_color = 0xe0af68ff;
    tokyo_night.green_color = 0x9ece6aff;
    tokyo_night.blue_color = 0x7aa2f7ff;
    tokyo_night.surface_color = 0x1a1b26ff;
    tokyo_night.accent_color = tokyo_night.blue_color;
    tokyo_night.text_dark_color = 0x1a1b26ff;
    tokyo_night.text_light_color = 0xc0caf5ff;

    tokyo_night_light.pink_color = 0x8c4351ff;
    tokyo_night_light.mauve_color = 0x5a3e8eff;
    tokyo_night_light.red_color = 0x8c4351ff;
    tokyo_night_light.orange_color = 0x965027ff;
    tokyo_night_light.yellow_color = 0x8f5e15ff;
    tokyo_night_light.green_color = 0x385f0dff;
    tokyo_night_light.blue_color = 0x2959aaff;
    tokyo_night_light.surface_color = 0xd5d6dbff;
    tokyo_night_light.accent_color = tokyo_night_light.blue_color;
    tokyo_night_light.text_dark_color = 0x1a1b26ff;
    tokyo_night_light.text_light_color = 0xc0caf5ff;

    solarized_dark.pink_color = 0xd33682ff;
    solarized_dark.mauve_color = 0x6c71c4ff;
    solarized_dark.red_color = 0xdc322fff;
    solarized_dark.orange_color = 0xcb4b16ff;
    solarized_dark.yellow_color = 0xb58900ff;
    solarized_dark.green_color = 0x859900ff;
    solarized_dark.blue_color = 0x268bd2ff;
    solarized_dark.surface_color = 0x002b36ff;
    solarized_dark.accent_color = solarized_dark.blue_color;
    solarized_dark.text_dark_color = 0x002b36ff;
    solarized_dark.text_light_color = 0xfdf6e3ff;

    SetThemeColors(default_dark);

    OMG.SetTheme(*g_theme);
}

BoxColorsInput :: (parent: *OMG.Node, colors: *OMG.BoxColors, location := #caller_location) -> bool {
    container := OMG.GetNode(parent, location);
    OMG.SetLayout(container, .LeftToRight);
    OMG.SetSize(container, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetChildGap(container, OMG.GetStyle("label_and_content", OMG.LabelAndContentStyle).child_gap);
    OMG.SetChildAlign(container, 0, 0.5);

    modified: bool;
    modified |= OMG.ColorPreviewInput(container, *colors.top_left);
    modified |= OMG.ColorPreviewInput(container, *colors.top_right);
    modified |= OMG.ColorPreviewInput(container, *colors.bottom_left);
    modified |= OMG.ColorPreviewInput(container, *colors.bottom_right);

    OMG.Spacing(container, 20);

    OMG.ColorPreview(container, colors.*);

    return modified;
}

ThemeEditorSubwindow :: (window: *OMG.Window) {
    using g_style_editor;

    subwindow := OMG.Subwindow(window, "Edit Theme", "theme_editor", opened=*opened, initial_size=.{500,600});
    if !subwindow {
        return;
    }

    if Inspect(subwindow, "", theme_parameters) {
        OMG.SetupDefaultTheme(*g_theme, theme_parameters);
    }
}

StyleEditorSubwindow :: (window: *OMG.Window) {
    /*
    if !g_style_editor.custom_theme_initialized {
        OMG.SetupDefaultTheme(*g_style_editor.custom_theme, g_style_editor.base_text_size, g_style_editor.base_background_color, g_style_editor.base_accent_color, g_style_editor.rounding_factor);
        g_style_editor.custom_theme_initialized = true;
    }

    subwindow := OMG.Subwindow(window, "Style Editor", "style_editor", initial_size=.{500,600}, opened=*g_style_editor.opened);
    if !subwindow {
        return;
    }

    light_theme, dark_theme := OMG.GetDefaultThemes();
    current_theme := OMG.GetTheme();

    current_theme_version: enum {
        Custom;
        Light;
        Dark;
    };

    if current_theme == light_theme {
        current_theme_version = .Light;
    } else if current_theme == dark_theme {
        current_theme_version = .Dark;
    } else {
        current_theme_version = .Custom;
    }

    current_theme_container := OMG.LabelAndContent(subwindow, "Current Theme");
    if OMG.EnumCombo(current_theme_container, *current_theme_version) {
        if current_theme_version == {
        case .Light;  OMG.SetTheme(light_theme);
        case .Dark;   OMG.SetTheme(dark_theme);
        case .Custom; OMG.SetTheme(*g_style_editor.custom_theme);
        }
    }

    if current_theme == *g_style_editor.custom_theme {
        OMG.HorizontalSeparatorText(subwindow, "Quick Setup");

        base_text_size := OMG.LabelAndContent(subwindow, "Base Text Size");
        OMG.IntInput(base_text_size, *g_style_editor.base_text_size, 2, 100, 1);

        base_background_color := OMG.LabelAndContent(subwindow, "Base Background Color");
        OMG.ColorInput(base_background_color, *g_style_editor.base_background_color);

        base_accent_color := OMG.LabelAndContent(subwindow, "Base Accent Color");
        OMG.ColorInput(base_accent_color, *g_style_editor.base_accent_color);

        rounding_factor := OMG.LabelAndContent(subwindow, "Rounding Factor");
        OMG.FloatInput(rounding_factor, *g_style_editor.rounding_factor, 0, 5, 0.1);

        border_factor := OMG.LabelAndContent(subwindow, "Border Factor");
        OMG.FloatInput(border_factor, *g_style_editor.border_factor, 0, 5, 0.1);

        overall_blur_size := OMG.LabelAndContent(subwindow, "Overall Blur Size");
        OMG.FloatInput(overall_blur_size, *g_style_editor.overall_blur_size, 0, 32, 0.1);

        overall_opacity := OMG.LabelAndContent(subwindow, "Overall Opacity");
        OMG.FloatInput(overall_opacity, *g_style_editor.overall_opacity, 0, 1, 0.1);

        apply_blur_effect_on := OMG.LabelAndContent(subwindow, "Apply Blur & Transparency On");
        OMG.EnumCombo(apply_blur_effect_on, *g_style_editor.apply_blur_and_transparency_on);

        setup, setup_btn := OMG.Button(subwindow, "Apply", style=OMG.GetStyle("button_accent", OMG.ButtonStyle));
        OMG.SetWidth(setup_btn, OMG.SizeFill());

        if setup {
            OMG.SetupDefaultTheme(
                *g_style_editor.custom_theme,
                g_style_editor.base_text_size,
                g_style_editor.base_background_color,
                g_style_editor.base_accent_color,
                g_style_editor.rounding_factor,
                g_style_editor.border_factor
            );

            {
                using g_style_editor.custom_theme;

                if g_style_editor.apply_blur_and_transparency_on & .Menus {
                    for * menu_item.button.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor.overall_opacity);
                    }
                    OMG.SetAlpha(*menu_item.button.normal.background.fill_colors, 0);

                    OMG.SetAlpha(*menu.fill_colors, g_style_editor.overall_opacity);
                    menu.background_blur_size = g_style_editor.overall_blur_size;

                    OMG.SetAlpha(*color_picker.popup.fill_colors, g_style_editor.overall_opacity);
                    color_picker.popup.background_blur_size = g_style_editor.overall_blur_size;

                    OMG.SetAlpha(*tooltip.background.fill_colors, g_style_editor.overall_opacity);
                    tooltip.background.background_blur_size = g_style_editor.overall_blur_size;
                }

                if g_style_editor.apply_blur_and_transparency_on & .Subwindows {
                    OMG.SetAlpha(*subwindow.background.fill_colors, g_style_editor.overall_opacity);
                    subwindow.background.background_blur_size = g_style_editor.overall_blur_size;

                    for * subwindow.title_bar.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor.overall_opacity);
                    }
                }

                if g_style_editor.apply_blur_and_transparency_on & .ComboPopups {
                    for * combo.item.button.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor.overall_opacity);
                    }
                    OMG.SetAlpha(*combo.item.button.normal.background.fill_colors, 0);

                    OMG.SetAlpha(*combo.menu.fill_colors, g_style_editor.overall_opacity);
                    combo.menu.background_blur_size = g_style_editor.overall_blur_size;
                }

                if g_style_editor.apply_blur_and_transparency_on & .Inputs {
                    for * text_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor.overall_opacity);
                    }

                    for * color_input.red_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor.overall_opacity);
                    }
                    for * color_input.green_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor.overall_opacity);
                    }
                    for * color_input.blue_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor.overall_opacity);
                    }
                    for * color_input.alpha_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor.overall_opacity);
                    }
                }
            }
        }
    }

    OMG.Separator(subwindow);

    current_theme = OMG.GetTheme();

    styles: [..]struct{name: string; value: Any;};
    array_reserve(*styles, current_theme.styles.count ,, temp);

    for :OMG.for_expansion current_theme.styles {
        array_add(*styles, .{it_index, it});
    }

    quick_sort(styles, (a, b) => compare_strings(a.name, b.name));

    for styles {
        OMG.PushID(OMG.GetID(it.name));
        defer OMG.PopID();

        Inspect(subwindow, OMG.Capitalize(it.name ,, temp), it.value);
    }
    */
}

Inspect :: (parent: *OMG.Node, name: string, any: Any) -> bool {
    OMG.PushID(OMG.GetID(any.value_pointer));
    defer OMG.PopID();

    type := any.type;
    ptr := any.value_pointer;

    modified: bool;
    if type == type_info(OMG.Vec2f) {
        v := cast(*OMG.Vec2f, ptr);
        container := OMG.LabelAndContent(parent, name);
        modified |= OMG.FloatInput(container, *v.x, -1000, 1000, 1, prefix="X");
        modified |= OMG.FloatInput(container, *v.y, -1000, 1000, 1, prefix="Y");
    } else if type == type_info(OMG.Vec4f) {
        v := cast(*OMG.Vec4f, ptr);
        container := OMG.LabelAndContent(parent, name);
        modified |= OMG.FloatInput(container, *v.x, -1000, 1000, 1, prefix="X");
        modified |= OMG.FloatInput(container, *v.y, -1000, 1000, 1, prefix="Y");
        modified |= OMG.FloatInput(container, *v.z, -1000, 1000, 1, prefix="Z");
        modified |= OMG.FloatInput(container, *v.w, -1000, 1000, 1, prefix="W");
    } else if type == type_info(OMG.Vec2b) {
        v := cast(*OMG.Vec2b, ptr);
        container := OMG.LabelAndContent(parent, name);
        modified |= OMG.IntInput(container, *v.x, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="X");
        modified |= OMG.IntInput(container, *v.y, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="Y");
    } else if type == type_info(OMG.Vec4b) {
        v := cast(*OMG.Vec4b, ptr);
        container := OMG.LabelAndContent(parent, name);
        modified |= OMG.IntInput(container, *v.x, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="X");
        modified |= OMG.IntInput(container, *v.y, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="Y");
        modified |= OMG.IntInput(container, *v.z, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="Z");
        modified |= OMG.IntInput(container, *v.w, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="W");
    } else if type == type_info(OMG.RGBA8) {
        color := cast(*OMG.RGBA8, ptr);
        container := OMG.LabelAndContent(parent, name);
        modified |= OMG.ColorInput(container, color);
    } else if type == type_info(OMG.BoxColors) {
        color := cast(*OMG.BoxColors, ptr);
        container := OMG.LabelAndContent(parent, name);
        modified |= BoxColorsInput(container, color);
    } else if type.type == {
    case .FLOAT;
        container := OMG.LabelAndContent(parent, name);
        if type.runtime_size == 4 {
            modified |= OMG.FloatInput(container, cast(*float32, ptr), -1000, 1000, 0.1);
        } else {
            modified |= OMG.FloatInput(container, cast(*float64, ptr), -1000, 1000, 0.1);
        }

    case .INTEGER;
        container := OMG.LabelAndContent(parent, name);

        int_type := cast(*Type_Info_Integer, type);
        if int_type.signed {
            if int_type.runtime_size == {
            case 1; modified |= OMG.IntInput(container, cast(*s8, ptr), OMG.MinValue(s8), OMG.MaxValue(s8), 1);
            case 2; modified |= OMG.IntInput(container, cast(*s16, ptr), OMG.MinValue(s16), OMG.MaxValue(s16), 1);
            case 4; modified |= OMG.IntInput(container, cast(*s32, ptr), OMG.MinValue(s32), OMG.MaxValue(s32), 1);
            case 8; modified |= OMG.IntInput(container, cast(*s64, ptr), OMG.MinValue(s64), OMG.MaxValue(s64), 1);
            }
        } else {
            if int_type.runtime_size == {
            case 1; modified |= OMG.IntInput(container, cast(*u8, ptr), OMG.MinValue(u8), OMG.MaxValue(u8), 1);
            case 2; modified |= OMG.IntInput(container, cast(*u16, ptr), OMG.MinValue(u16), OMG.MaxValue(u16), 1);
            case 4; modified |= OMG.IntInput(container, cast(*u32, ptr), OMG.MinValue(u32), OMG.MaxValue(u32), 1);
            case 8; modified |= OMG.IntInput(container, cast(*u64, ptr), OMG.MinValue(u64), OMG.MaxValue(u64), 1);
            }
        }

    case .BOOL;
        container := OMG.LabelAndContent(parent, name);
        modified |= OMG.Checkbox(container, cast(*bool, ptr));

    case .ENUM;
        container := OMG.LabelAndContent(parent, name);
        modified |= OMG.EnumCombo(container, xx type, ptr);

    case .STRUCT;
        container := ifx name then OMG.TreeNode(parent, name) else parent;
        if !container {
            return false;
        }

        struct_type := cast(*Type_Info_Struct, type);
        highest_offset := -1;
        for struct_type.members {
            if it.offset_in_bytes <= highest_offset {
                continue;
            }

            highest_offset = it.offset_in_bytes;

            member: Any;
            member.value_pointer = ptr + it.offset_in_bytes;
            member.type = it.type;
            modified |= Inspect(container, OMG.Capitalize(it.name ,, temp), member);
        }
    }

    return modified;
}
