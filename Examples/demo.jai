g_layout_demo: struct {
    layout_mode := OMG.LayoutMode.LeftToRight;
    padding := OMG.Vec2b.{20,20};
    child_gap: s8 = 10;
    child_align := OMG.Vec2f.{0.5,0.5};
    child_padding := OMG.Vec2b.{20,20};
    size: OMG.Size2D = .{
        .{kind=.FillParent, value=1},
        .{kind=.FitChildren},
    };
    min_size := OMG.Vec2f.{-FLOAT32_INFINITY, -FLOAT32_INFINITY};
    max_size := OMG.Vec2f.{ FLOAT32_INFINITY,  FLOAT32_INFINITY};
    min_fit_width := false;
    min_fit_height := false;
    max_fit_width := false;
    max_fit_height := false;
}

g_widgets_demo: struct {
    text_input: struct {
        int_value: int;
        x: float;
        y: float;
        z: float;
    }

    sliders: struct {
        data_type: enum {
            Float32;
            Float64;
            Int8;
            Int16;
            Int32;
            Int64;
            UInt8;
            UInt16;
            UInt32;
            UInt64;
        } = .Int8;
        axis := OMG.Axis.X;

        float32_value: SliderValues(float32);
        float64_value: SliderValues(float64);
        s8_value: SliderValues(s8);
        s16_value: SliderValues(s16);
        s32_value: SliderValues(s32);
        s64_value: SliderValues(s64);
        u8_value: SliderValues(u8);
        u16_value: SliderValues(u16);
        u32_value: SliderValues(u32);
        u64_value: SliderValues(u64);
    }

    text_inputs: struct {
        show_password := false;
        color: OMG.Vec4f = .{1,1,1,1};
        color_input_flags: OMG.ColorInputFlags;
    }
}

g_drawing_demo: struct {
    box: struct {
        corner_radiuses := OMG.Vec4f.{10,10,10,10};
        fill_color: OMG.RGBA8 = 0xa100ddff;
        border_color: OMG.RGBA8 = 0xdf61a4ff;
        border_size := 6.0;
        border_inset: float;
        outer_shadow_offset := OMG.Vec2f.{0,0};
        outer_shadow_size := 30.0;
        outer_shadow_color: OMG.RGBA8 = #run OMG.MakeRGBA8(0, 0, 0, 0.5);
        inner_shadow_size := 30.0;
        inner_shadow_color: OMG.RGBA8 = #run OMG.MakeRGBA8(0, 0, 0, 0.25);
    }
}

HorizontalContainer :: (parent: *OMG.Node, location := #caller_location) -> *OMG.Node {
    container := OMG.GetNode(parent, location);
    OMG.SetLayout(container, .LeftToRight);
    OMG.SetSize(container, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetChildGap(container, 10);

    return container;
}

SizeInput :: (parent: *OMG.Node, size: *OMG.Size1D, min: *float, max: *float, min_fit: *bool, max_fit: *bool, location := #caller_location) {
    OMG.PushID(OMG.GetID(location));
    defer OMG.PopID();

    if OMG.EnumCombo(parent, *size.kind) {
        if size.kind == {
        case .Pixels;
            size.value = 50;
        case .ParentPercent;
            size.value = 0.1;
        case .FillParent;
            size.value = 1;
        }
    }

    if size.kind == .Pixels {
        OMG.FloatInput(parent, *size.value, 0, 10000, 1, suffix="px");
    } else if size.kind == .ParentPercent {
        OMG.FloatInputPercent(parent, *size.value, suffix="%");
    }
}

LayoutDemo :: (window: *OMG.Window) {
    using g_layout_demo;

    w, h := OMG.GetWindowSize(window);

    subwindow := OMG.Subwindow(window, "Layout", "layout", initial_size=.{w * 0.9, h * 0.9});
    if !subwindow {
        return;
    }

    container := HorizontalContainer(subwindow);
    prev_layout_mode := layout_mode;
    if OMG.EnumCombo(OMG.LabelAndContent(container, "Layout Mode", label_width=OMG.SizeFit()), *layout_mode) {
        if layout_mode != .None && OMG.GetLayoutAxis(prev_layout_mode) != OMG.GetLayoutAxis(layout_mode) {
            swap(*child_align.x, *child_align.y);
            swap(*child_padding.x, *child_padding.y);
            swap(*size.x, *size.y);
        }
    }

    if subwindow.size.x < 400 {
        container = HorizontalContainer(subwindow);
    }

    align_container := OMG.LabelAndContent(container, "Align", label_width=OMG.SizeFit());
    OMG.FloatInputPercent(align_container, *child_align.x, prefix="X", suffix="%");
    OMG.FloatInputPercent(align_container, *child_align.y, prefix="Y", suffix="%");

    if subwindow.size.x < 600 {
        container = HorizontalContainer(subwindow);
    }

    padding_container := OMG.LabelAndContent(container, "Padding", label_width=OMG.SizeFit());
    OMG.IntInput(padding_container, *padding.x, OMG.MinValue(s8), OMG.MaxValue(s8), prefix="X", suffix="px");
    OMG.IntInput(padding_container, *padding.y, OMG.MinValue(s8), OMG.MaxValue(s8), prefix="Y", suffix="px");

    if subwindow.size.x < 800 {
        container = HorizontalContainer(subwindow);
    }

    OMG.IntInput(OMG.LabelAndContent(container, "Gap", label_width=OMG.SizeFit()), *child_gap, OMG.MinValue(s8), OMG.MaxValue(s8), suffix="px");

    OMG.Spacing(subwindow, 15);

    container = HorizontalContainer(subwindow);

    child_padding_container := OMG.LabelAndContent(container, "Child Padding", label_width=OMG.SizeFit());
    OMG.IntInput(child_padding_container, *child_padding.x, OMG.MinValue(s8), OMG.MaxValue(s8), prefix="X", suffix="px");
    OMG.IntInput(child_padding_container, *child_padding.y, OMG.MinValue(s8), OMG.MaxValue(s8), prefix="Y", suffix="px");

    if subwindow.size.x < 600 {
        container = HorizontalContainer(subwindow);
    }

    SizeInput(OMG.LabelAndContent(container, "Width", label_width=OMG.SizeFit()), *size.x, *min_size.x, *max_size.x, *min_fit_width, *max_fit_width);
    SizeInput(OMG.LabelAndContent(container, "Height", label_width=OMG.SizeFit()), *size.y, *min_size.y, *max_size.y, *min_fit_height, *max_fit_height);

    OMG.Spacing(subwindow, 15);

    content := OMG.Container(subwindow, OMG.SizeFill(), OMG.SizeFill());
    OMG.SetLayout(content, layout_mode);
    OMG.SetPadding(content, padding.x, padding.y);
    OMG.SetChildAlign(content, child_align);
    OMG.SetChildGap(content, child_gap);

    for i: 0..4 {
        OMG.PushID(OMG.GetID(i));
        defer OMG.PopID();

        node := OMG.GetNode(content);
        OMG.SetSize(node, size);
        OMG.SetFillColors(node, OMG.GetStyle("accent", OMG.BoxStyle).fill_colors);
        OMG.SetCornerRadius(node, 5);
        OMG.SetOuterShadowSize(node, 10);
        OMG.SetOuterShadowOpacity(node, 0.3);
        OMG.SetChildAlign(node, 0.5, 0.5);
        OMG.SetPadding(node, child_padding.x, child_padding.y);
        OMG.SetLayout(node, .TopToBottom);

        OMG.Text(node, "Node %", i);
    }
}

WidgetsDemo :: (window: *OMG.Window) {
    using g_widgets_demo;

    w, h := OMG.GetWindowSize(window);

    subwindow := OMG.Subwindow(window, "Widgets", "widgets", initial_size=.{w * 0.9, h * 0.9});
    if !subwindow {
        return;
    }

    left, right: *OMG.Node;
    if subwindow.size.x > 1000 {
        OMG.SetLayout(subwindow, .LeftToRight);

        left = OMG.GetNode(subwindow);
        OMG.SetSize(left, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildGap(left, subwindow.child_gap);
        OMG.SetLayout(left, .TopToBottom);

        right = OMG.GetNode(subwindow);
        OMG.SetSize(right, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildGap(right, subwindow.child_gap);
        OMG.SetLayout(right, .TopToBottom);
    } else {
        left = subwindow;
        right = subwindow;
    }

    buttons := OMG.Container(left, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(buttons, .TopToBottom);
    {
        container := HorizontalContainer(OMG.LabelAndContent(buttons, "Default buttons", OMG.SizeFill(0.1)));
        OMG.Button(container, "Normal");
        OMG.Button(container, "Accent", style=OMG.GetStyle("button_accent", OMG.ButtonStyle));
        OMG.Button(container, "Accept", style=OMG.GetStyle("button_positive", OMG.ButtonStyle));
        OMG.Button(container, "Cancel", style=OMG.GetStyle("button_negative", OMG.ButtonStyle));

        container = HorizontalContainer(OMG.LabelAndContent(buttons, "Built-in icon buttons", OMG.SizeFill(0.1)));

        btn: *OMG.Node;
        _, btn = OMG.CollapseButton(container, 25);
        OMG.FocusTooltip(btn, "Collapse");
        _, btn = OMG.MaximizeButton(container, 25);
        OMG.FocusTooltip(btn, "Maximize");
        _, btn = OMG.UnmaximizeButton(container, 25);
        OMG.FocusTooltip(btn, "Unmaximize");
        _, btn = OMG.CloseButton(container, 25);
        OMG.FocusTooltip(btn, "Close");

        OMG.Spacing(container, 20);

        _, btn = OMG.ChevronButton(container, 25, .Up);
        OMG.FocusTooltip(btn, "Chevron Up");
        _, btn = OMG.ChevronButton(container, 25, .Down);
        OMG.FocusTooltip(btn, "Chevron Down");
        _, btn = OMG.ChevronButton(container, 25, .Left);
        OMG.FocusTooltip(btn, "Chevron Left");
        _, btn = OMG.ChevronButton(container, 25, .Right);
        OMG.FocusTooltip(btn, "Chevron Right");
    }

    sliders_container := OMG.Container(right, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(sliders_container, .TopToBottom);

    OMG.EnumCombo(OMG.LabelAndContent(sliders_container, "Type"), *sliders.data_type);
    OMG.EnumCombo(OMG.LabelAndContent(sliders_container, "Axis"), *sliders.axis);

    Sliders :: (parent: *OMG.Node, using values: *SliderValues) {
        min_max_step_container := OMG.LabelAndContent(parent, "Min, Max, Step");
        OMG.NumberInput(min_max_step_container, *min, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));
        OMG.NumberInput(min_max_step_container, *max, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));
        OMG.NumberInput(min_max_step_container, *step, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));

        sliders_container := OMG.GetNode(parent);
        OMG.SetChildGap(sliders_container, parent.child_gap);
        OMG.SetChildAlign(sliders_container, 0.5, 0.5);
        OMG.SetSize(sliders_container, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetMinHeight(sliders_container, 250);
        OMG.SetLayout(sliders_container, .LeftToRight);

        sliders_x := OMG.GetNode(sliders_container);
        OMG.SetChildGap(sliders_x, parent.child_gap);
        OMG.SetSize(sliders_x, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetLayout(sliders_x, .TopToBottom);

        OMG.Slider(OMG.LabelAndContent(sliders_x, "Normal", label_width=OMG.SizeFill(0.2)), *value, min, max, step, axis=.X);
        OMG.KnobSlider(OMG.LabelAndContent(sliders_x, "Knob style", label_width=OMG.SizeFill(0.2)), *value, min, max, step, axis=.X);
        OMG.FillSlider(OMG.LabelAndContent(sliders_x, "Fill style", label_width=OMG.SizeFill(0.2)), *value, min, max, step, axis=.X);

        sliders_y := OMG.GetNode(sliders_container);
        OMG.SetChildGap(sliders_y, parent.child_gap);
        OMG.SetSize(sliders_y, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetLayout(sliders_y, .LeftToRight);

        normal := OMG.GetNode(sliders_y);
        OMG.SetLayout(normal, .TopToBottom);
        OMG.SetSize(normal, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(normal, 0.5, 0);
        OMG.SetChildGap(normal, parent.child_gap);

        OMG.Text(normal, "Normal");
        OMG.Slider(normal, *value, min, max, step, axis=.Y);

        knob := OMG.GetNode(sliders_y);
        OMG.SetLayout(knob, .TopToBottom);
        OMG.SetSize(knob, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(knob, 0.5, 0);
        OMG.SetChildGap(knob, parent.child_gap);

        OMG.Text(knob, "Knob style");
        OMG.KnobSlider(knob, *value, min, max, step, axis=.Y);

        fill := OMG.GetNode(sliders_y);
        OMG.SetLayout(fill, .TopToBottom);
        OMG.SetSize(fill, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(fill, 0.5, 0);
        OMG.SetChildGap(fill, parent.child_gap);

        OMG.Text(fill, "Fill style");
        OMG.FillSlider(fill, *value, min, max, step, axis=.Y);
    }

    if #complete sliders.data_type == {
    case .Float32;
        Sliders(sliders_container, *sliders.float32_value);
    case .Float64;
        Sliders(sliders_container, *sliders.float64_value);
    case .Int8;
        Sliders(sliders_container, *sliders.s8_value);
    case .Int16;
        Sliders(sliders_container, *sliders.s16_value);
    case .Int32;
        Sliders(sliders_container, *sliders.s32_value);
    case .Int64;
        Sliders(sliders_container, *sliders.s64_value);
    case .UInt8;
        Sliders(sliders_container, *sliders.u8_value);
    case .UInt16;
        Sliders(sliders_container, *sliders.u16_value);
    case .UInt32;
        Sliders(sliders_container, *sliders.u32_value);
    case .UInt64;
        Sliders(sliders_container, *sliders.u64_value);
    }

    inputs := OMG.Container(left, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(inputs, .TopToBottom);

    OMG.TextInput(OMG.LabelAndContent(inputs, "Name"));
    password_field := OMG.LabelAndContent(inputs, "Password");
    OMG.TextInput(password_field, flags=ifx !text_inputs.show_password then .Password);
    OMG.Toggle(password_field, "Show", *text_inputs.show_password);

    OMG.EnumCombo(OMG.LabelAndContent(inputs, "ColorInput Flags"), *text_inputs.color_input_flags);
    OMG.ColorInput(inputs, *text_inputs.color, flags=text_inputs.color_input_flags);
}

DrawingDemo :: (window: *OMG.Window) {
    using g_drawing_demo;

    w, h := OMG.GetWindowSize(window);

    subwindow := OMG.Subwindow(window, "Drawing", "drawing", initial_size=.{w * 0.9, h * 0.9});
    if !subwindow {
        return;
    }

    base_color := OMG.GetStyle("base", OMG.BoxStyle).fill_colors.top_left;

    box_drawing := OMG.Container(subwindow, OMG.SizeFill(), OMG.SizeFill());
    OMG.SetLayout(box_drawing, .LeftToRight);
    OMG.SetChildGap(box_drawing, 20);

    params := OMG.GetNode(box_drawing);
    OMG.SetLayout(params, .TopToBottom);
    OMG.SetChildGap(params, subwindow.child_gap);
    OMG.SetSize(params, OMG.SizeFill(), OMG.SizeFit());

    preview_container_style := OMG.GetStyle("container", OMG.ContainerStyle).*;
    for * preview_container_style.background.fill_colors.corners {
        it.* = OMG.MakeTone(base_color, 0.3);
    }

    preview_container := OMG.Container(box_drawing, OMG.SizeFill(), OMG.SizeFill(), style=*preview_container_style);
    OMG.SetLayout(preview_container, .TopToBottom);
    OMG.SetChildGap(preview_container, subwindow.child_gap);
    OMG.SetChildAlign(preview_container, 0.5, 0.5);
    OMG.SetSize(preview_container, OMG.SizeFill(), OMG.SizeFill());

    preview := OMG.GetNode(preview_container);
    OMG.SetSize(preview, OMG.SizePercent(0.5), OMG.SizePercent(0.5));

    half_size := ceil(min(preview.size.x, preview.size.y) * 0.5);

    radiuses := OMG.LabelAndContent(params, "Radiuses");
    OMG.FloatInput(radiuses, *box.corner_radiuses.x, 0, half_size, 1, prefix="TL", suffix="px");
    OMG.FloatInput(radiuses, *box.corner_radiuses.y, 0, half_size, 1, prefix="TR", suffix="px");
    OMG.FloatInput(radiuses, *box.corner_radiuses.z, 0, half_size, 1, prefix="BL", suffix="px");
    OMG.FloatInput(radiuses, *box.corner_radiuses.w, 0, half_size, 1, prefix="BR", suffix="px");
    OMG.SetCornerRadiuses(preview, box.corner_radiuses);

    OMG.ColorInput(OMG.LabelAndContent(params, "Fill Color"), *box.fill_color);
    OMG.SetFillColor(preview, box.fill_color);

    OMG.ColorInput(OMG.LabelAndContent(params, "Border Color"), *box.border_color);
    OMG.SetBorderColor(preview, box.border_color);

    OMG.FloatInput(OMG.LabelAndContent(params, "Border Size"), *box.border_size, 0, half_size, 1, suffix="px");
    OMG.SetBorderSize(preview, box.border_size);

    OMG.FloatInput(OMG.LabelAndContent(params, "Border Inset"), *box.border_inset, -half_size, half_size, 1, suffix="px");
    OMG.SetBorderInset(preview, box.border_inset);

    OMG.FloatInput(OMG.LabelAndContent(params, "Outer Shadow Size"), *box.outer_shadow_size, 0, 1000, 1, suffix="px");
    OMG.SetOuterShadowSize(preview, box.outer_shadow_size);

    OMG.ColorInput(OMG.LabelAndContent(params, "Outer Shadow Color"), *box.outer_shadow_color);
    OMG.SetOuterShadowColor(preview, box.outer_shadow_color);

    offset := OMG.LabelAndContent(params, "Outer Shadow Offset");
    OMG.FloatInput(offset, *box.outer_shadow_offset.x, 0, half_size, 1, prefix="X", suffix="px");
    OMG.FloatInput(offset, *box.outer_shadow_offset.y, 0, half_size, 1, prefix="Y", suffix="px");
    OMG.SetOuterShadowOffset(preview, box.outer_shadow_offset);

    OMG.FloatInput(OMG.LabelAndContent(params, "Inner Shadow Size"), *box.inner_shadow_size, 0, half_size, 1, suffix="px");
    OMG.SetInnerShadowSize(preview, box.inner_shadow_size);

    OMG.ColorInput(OMG.LabelAndContent(params, "Inner Shadow Color"), *box.inner_shadow_color);
    OMG.SetInnerShadowColor(preview, box.inner_shadow_color);
}
