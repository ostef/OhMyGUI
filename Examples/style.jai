g_style_editor_opened := true;
g_style_editor_custom_theme: OMG.DefaultTheme;
g_style_editor_custom_theme_initialized := false;
g_style_editor_base_text_size: u8 = 14;
g_style_editor_base_background_color := #run OMG.MakeRGBA8(0.05, 0.05, 0.05, 1);
g_style_editor_base_accent_color := #run OMG.MakeRGBA8(0.3, 0.5, 0.8, 1);
g_style_editor_rounding_factor := 1.0;
g_style_editor_border_factor := 1.0;
g_style_editor_overall_blur_size := 10.0;
g_style_editor_overall_opacity := 0.3;
g_style_editor_apply_blur_and_transparency_on: enum_flags {
    Menus;
    Subwindows;
    Inputs;
    ComboPopups;
};

BoxColorsInput :: (parent: *OMG.Node, colors: *OMG.BoxColors, location := #caller_location) -> bool {
    container := OMG.GetNode(parent, location);
    OMG.SetLayout(container, .LeftToRight);
    OMG.SetSize(container, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetChildGap(container, OMG.GetStyle("label_and_content", OMG.LabelAndContentStyle).child_gap);
    OMG.SetChildAlign(container, 0, 0.5);

    OMG.ColorPreviewInput(container, *colors.top_left);
    OMG.ColorPreviewInput(container, *colors.top_right);
    OMG.ColorPreviewInput(container, *colors.bottom_left);
    OMG.ColorPreviewInput(container, *colors.bottom_right);

    OMG.Spacing(container, 20);

    preview := OMG.ColorPreview(container, colors.*);

    return false;
}

StyleEditorSubwindow :: (window: *OMG.Window) {
    if !g_style_editor_custom_theme_initialized {
        OMG.SetupDefaultTheme(*g_style_editor_custom_theme, g_style_editor_base_text_size, g_style_editor_base_background_color, g_style_editor_base_accent_color, g_style_editor_rounding_factor);
        g_style_editor_custom_theme_initialized = true;
    }

    subwindow := OMG.Subwindow(window, "Style Editor", "style_editor", initial_size=.{500,600}, opened=*g_style_editor_opened);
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
        case .Custom; OMG.SetTheme(*g_style_editor_custom_theme);
        }
    }

    if current_theme == *g_style_editor_custom_theme {
        OMG.HorizontalSeparatorText(subwindow, "Quick Setup");

        base_text_size := OMG.LabelAndContent(subwindow, "Base Text Size");
        OMG.IntInput(base_text_size, *g_style_editor_base_text_size, 2, 100, 1);

        base_background_color := OMG.LabelAndContent(subwindow, "Base Background Color");
        OMG.ColorInput(base_background_color, *g_style_editor_base_background_color);

        base_accent_color := OMG.LabelAndContent(subwindow, "Base Accent Color");
        OMG.ColorInput(base_accent_color, *g_style_editor_base_accent_color);

        rounding_factor := OMG.LabelAndContent(subwindow, "Rounding Factor");
        OMG.FloatInput(rounding_factor, *g_style_editor_rounding_factor, 0, 5, 0.1);

        border_factor := OMG.LabelAndContent(subwindow, "Border Factor");
        OMG.FloatInput(border_factor, *g_style_editor_border_factor, 0, 5, 0.1);

        overall_blur_size := OMG.LabelAndContent(subwindow, "Overall Blur Size");
        OMG.FloatInput(overall_blur_size, *g_style_editor_overall_blur_size, 0, 32, 0.1);

        overall_opacity := OMG.LabelAndContent(subwindow, "Overall Opacity");
        OMG.FloatInput(overall_opacity, *g_style_editor_overall_opacity, 0, 1, 0.1);

        apply_blur_effect_on := OMG.LabelAndContent(subwindow, "Apply Blur & Transparency On");
        OMG.EnumCombo(apply_blur_effect_on, *g_style_editor_apply_blur_and_transparency_on);

        setup, setup_btn := OMG.Button(subwindow, "Apply", style=OMG.GetStyle("button_accent", OMG.ButtonStyle));
        OMG.SetWidth(setup_btn, OMG.SizeFill());

        if setup {
            OMG.SetupDefaultTheme(
                *g_style_editor_custom_theme,
                g_style_editor_base_text_size,
                g_style_editor_base_background_color,
                g_style_editor_base_accent_color,
                g_style_editor_rounding_factor,
                g_style_editor_border_factor
            );

            {
                using g_style_editor_custom_theme;

                if g_style_editor_apply_blur_and_transparency_on & .Menus {
                    for * menu_item.button.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor_overall_opacity);
                    }
                    OMG.SetAlpha(*menu_item.button.normal.background.fill_colors, 0);

                    OMG.SetAlpha(*menu.fill_colors, g_style_editor_overall_opacity);
                    menu.background_blur_size = g_style_editor_overall_blur_size;

                    OMG.SetAlpha(*color_picker.popup.fill_colors, g_style_editor_overall_opacity);
                    color_picker.popup.background_blur_size = g_style_editor_overall_blur_size;

                    OMG.SetAlpha(*tooltip.background.fill_colors, g_style_editor_overall_opacity);
                    tooltip.background.background_blur_size = g_style_editor_overall_blur_size;
                }

                if g_style_editor_apply_blur_and_transparency_on & .Subwindows {
                    OMG.SetAlpha(*subwindow.background.fill_colors, g_style_editor_overall_opacity);
                    subwindow.background.background_blur_size = g_style_editor_overall_blur_size;

                    for * subwindow.title_bar.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor_overall_opacity);
                    }
                }

                if g_style_editor_apply_blur_and_transparency_on & .ComboPopups {
                    for * combo.item.button.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor_overall_opacity);
                    }
                    OMG.SetAlpha(*combo.item.button.normal.background.fill_colors, 0);

                    OMG.SetAlpha(*combo.menu.fill_colors, g_style_editor_overall_opacity);
                    combo.menu.background_blur_size = g_style_editor_overall_blur_size;
                }

                if g_style_editor_apply_blur_and_transparency_on & .Inputs {
                    for * text_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor_overall_opacity);
                    }

                    for * color_input.red_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor_overall_opacity);
                    }
                    for * color_input.green_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor_overall_opacity);
                    }
                    for * color_input.blue_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor_overall_opacity);
                    }
                    for * color_input.alpha_input.states {
                        OMG.SetAlpha(*it.background.fill_colors, g_style_editor_overall_opacity);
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

        Inspect(subwindow, Capitalize(it.name ,, temp), it.value);
    }
}

Inspect :: (parent: *OMG.Node, name: string, any: Any) {
    OMG.PushID(OMG.GetID(any.value_pointer));
    defer OMG.PopID();

    type := any.type;
    ptr := any.value_pointer;

    if type == type_info(OMG.Vec2f) {
        v := cast(*OMG.Vec2f, ptr);
        container := OMG.LabelAndContent(parent, name);
        OMG.FloatInput(container, *v.x, -1000, 1000, 1, prefix="X");
        OMG.FloatInput(container, *v.y, -1000, 1000, 1, prefix="Y");
    } else if type == type_info(OMG.Vec4f) {
        v := cast(*OMG.Vec4f, ptr);
        container := OMG.LabelAndContent(parent, name);
        OMG.FloatInput(container, *v.x, -1000, 1000, 1, prefix="X");
        OMG.FloatInput(container, *v.y, -1000, 1000, 1, prefix="Y");
        OMG.FloatInput(container, *v.z, -1000, 1000, 1, prefix="Z");
        OMG.FloatInput(container, *v.w, -1000, 1000, 1, prefix="W");
    } else if type == type_info(OMG.Vec2b) {
        v := cast(*OMG.Vec2b, ptr);
        container := OMG.LabelAndContent(parent, name);
        OMG.IntInput(container, *v.x, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="X");
        OMG.IntInput(container, *v.y, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="Y");
    } else if type == type_info(OMG.Vec4b) {
        v := cast(*OMG.Vec4b, ptr);
        container := OMG.LabelAndContent(parent, name);
        OMG.IntInput(container, *v.x, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="X");
        OMG.IntInput(container, *v.y, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="Y");
        OMG.IntInput(container, *v.z, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="Z");
        OMG.IntInput(container, *v.w, OMG.MinValue(s8), OMG.MaxValue(s8), 1, prefix="W");
    } else if type == type_info(OMG.RGBA8) {
        color := cast(*OMG.RGBA8, ptr);
        container := OMG.LabelAndContent(parent, name);
        OMG.ColorInput(container, color);
    } else if type == type_info(OMG.BoxColors) {
        color := cast(*OMG.BoxColors, ptr);
        container := OMG.LabelAndContent(parent, name);
        BoxColorsInput(container, color);
    } else if type.type == {
    case .FLOAT;
        container := OMG.LabelAndContent(parent, name);
        if type.runtime_size == 4 {
            OMG.FloatInput(container, cast(*float32, ptr), -1000, 1000, 1);
        } else {
            OMG.FloatInput(container, cast(*float64, ptr), -1000, 1000, 1);
        }

    case .INTEGER;
        container := OMG.LabelAndContent(parent, name);

        int_type := cast(*Type_Info_Integer, type);
        if int_type.signed {
            if int_type.runtime_size == {
            case 1; OMG.IntInput(container, cast(*s8, ptr), OMG.MinValue(s8), OMG.MaxValue(s8), 1);
            case 2; OMG.IntInput(container, cast(*s16, ptr), OMG.MinValue(s16), OMG.MaxValue(s16), 1);
            case 4; OMG.IntInput(container, cast(*s32, ptr), OMG.MinValue(s32), OMG.MaxValue(s32), 1);
            case 8; OMG.IntInput(container, cast(*s64, ptr), OMG.MinValue(s64), OMG.MaxValue(s64), 1);
            }
        } else {
            if int_type.runtime_size == {
            case 1; OMG.IntInput(container, cast(*u8, ptr), OMG.MinValue(u8), OMG.MaxValue(u8), 1);
            case 2; OMG.IntInput(container, cast(*u16, ptr), OMG.MinValue(u16), OMG.MaxValue(u16), 1);
            case 4; OMG.IntInput(container, cast(*u32, ptr), OMG.MinValue(u32), OMG.MaxValue(u32), 1);
            case 8; OMG.IntInput(container, cast(*u64, ptr), OMG.MinValue(u64), OMG.MaxValue(u64), 1);
            }
        }

    case .BOOL;
        container := OMG.LabelAndContent(parent, name);
        OMG.Checkbox(container, cast(*bool, ptr));

    case .ENUM;
        container := OMG.LabelAndContent(parent, name);
        OMG.EnumCombo(container, xx type, ptr);

    case .STRUCT;
        container := OMG.TreeNode(parent, name);
        if !container {
            return;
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
            Inspect(container, Capitalize(it.name ,, temp), member);
        }
    }
}

Capitalize :: (str: string) -> string {
    is_upper :: (byte: u8) -> bool {
        if byte >= #char "A" && byte <= #char "Z" {
            return true;
        }

        return false;
    }

    buffer: [..]u8;
    array_reserve(*buffer, str.count);

    first_letter := true;
    for i: 0..str.count - 1 {
        c := str[i];
        if is_alpha(c) {
            if first_letter {
                c = to_upper(c);
                first_letter = false;
            } else if is_upper(c) && !is_upper(str[i - 1]) {
                array_add(*buffer, #char " ");
            }
        }

        if c == #char "_" {
            c = #char " ";
            first_letter = true;
        }

        array_add(*buffer, c);
    }

    return xx buffer;
}
