ColorPickerFlags :: enum_flags {
    NoAlpha;
}

HSVTriangleWheelStyle :: struct {
    padding: Vec4b;

    wheel_thickness := 20.0;
    triangle_inset := 10.0;
    border_size := 2.0;
    border_color: RGBA8;
    outer_shadow_color: RGBA8;
    outer_shadow_size: float;
    outer_shadow_offset: Vec2f;

    CursorStateStyle :: struct {
        radius := 10.0;
        border_colors: BoxColors;
        border_size := 2.0;
        outer_shadow_color: RGBA8;
        outer_shadow_size: float;
        outer_shadow_offset: Vec2f;
    }

    wheel_cursor: StateStyle(CursorStateStyle);
    triangle_cursor: StateStyle(CursorStateStyle);
}

ColorPickerStyle :: struct {
    popup: BoxStyle;
    animate_popup: enum_flags {
        Width;
        Height;
    } = .Width | .Height;
    tab_bar: BoxStyle;
    tab: TabStyle;

    wheel: HSVTriangleWheelStyle;

    label_and_slider: LabelAndContentStyle;

    red_slider: SliderStyle;
    green_slider: SliderStyle;
    blue_slider: SliderStyle;
    dynamic_rgb_slider_color := true;

    hue_slider: SliderStyle;
    saturation_slider: SliderStyle;
    value_slider: SliderStyle;
    dynamic_hsv_slider_color := true;

    opacity_slider: SliderStyle;
    dynamic_opacity_slider_color := true;
    opacity_checkerboard_white: RGBA8;
    opacity_checkerboard_black: RGBA8;
}

ColorPickerData :: struct {
    hsv: HSV;
    modifying_hsv: bool;
    color_before_picking: Vec4f;
    picking_color: bool;
}

g_pick_icon_image: TextureHandle;

LoadPickIconImage :: () {
    g_pick_icon_image = LoadImageFromFileContents("eyedropper", Eyedropper_Contents);
    assert(g_pick_icon_image != 0, "Could not load pick icon");
}

GetHSVWheelGeometricData :: (style: *HSVTriangleWheelStyle, rect: Vec4f, hsv: HSV) -> struct {
    center: Vec2f;
    inner_radius: float;
    outer_radius: float;
    hue_point: Vec2f;
    white_point: Vec2f;
    black_point: Vec2f;
} {
    center := (rect.xy + rect.zw) * 0.5;
    outer_radius := min(rect.z - rect.x, rect.w - rect.y) * 0.5 - style.border_size;
    inner_radius := max(outer_radius - style.wheel_thickness, outer_radius * 0.5);

    theta := ToRads(hsv.hue);

    hue_point := Rotate(.{inner_radius - style.triangle_inset, 0}, theta);
    white_point := Rotate(hue_point, PI * 0.666667);
    black_point := Rotate(white_point, PI * 0.666667);

    return .{
        center,
        inner_radius,
        outer_radius,
        center + hue_point,
        center + white_point,
        center + black_point,
    };
}

HSVTriangleWheel :: (parent: *Node, using data: *ColorPickerData, style: *HSVTriangleWheelStyle, location := #caller_location) -> bool, *Node {
    Draw :: (draw_list: *DrawList, node: *Node) -> bool {
        if IsClipped(draw_list, node.rect) {
            return false;
        }

        data := GetUserData(node, *ColorPickerData);
        if !data {
            return true;
        }

        style := GetUserData(node, HSVTriangleWheelStyle);
        if !style {
            return true;
        }

        using _ := data.*;
        using _ := GetHSVWheelGeometricData(style, InflateRect(node.rect, ToVec4f(node.padding) * -1), hsv);

        p0 := hue_point - center;
        p0 += normalize(p0) * (style.border_size + 1);
        p0 += center;

        p1 := black_point - center;
        p1 += normalize(p1) * (style.border_size + 1);
        p1 += center;

        p2 := white_point - center;
        p2 += normalize(p2) * (style.border_size + 1);
        p2 += center;

        DrawTriangle(draw_list, p0 + style.outer_shadow_offset, p1 + style.outer_shadow_offset, p2 + style.outer_shadow_offset, style.outer_shadow_color, blur_size=1 + style.outer_shadow_size);
        DrawTriangle(draw_list, p0, p1, p2, style.border_color);

        circle_thickness := outer_radius - inner_radius + 2 * style.border_size;
        circle_radius := (outer_radius + inner_radius) * 0.5;

        DrawCircleOutline(draw_list, center + style.outer_shadow_offset, circle_radius, style.outer_shadow_color, circle_thickness, blur_size = 1 + style.outer_shadow_size);
        DrawCircleOutline(draw_list, center, circle_radius, style.border_color, circle_thickness);

        return true;
    }

    modified := false;

    node := GetNode(parent, location);
    {
        SetSize(node, SizeFill(), SizeFill());
        SetLayout(node, .None);
        SetDraw(node, Draw);
        SetUserData(node, data);
        SetUserData(node, style.*);
        SetPadding(node, style.padding);

        modified |= HueWheel(node, data, style);
        modified |= SaturationValueTriangle(node, data, style);
    }

    return modified, node;
}

SaturationValueTriangle :: (parent: *Node, using data: *ColorPickerData, style: *HSVTriangleWheelStyle, location := #caller_location) -> bool {
    HitTest :: (node: *Node, point: Vec2f) -> bool {
        if !IsInsideRect(point, node.clipped_rect) {
            return false;
        }

        if !node.parent {
            return false;
        }

        data := GetUserData(node.parent, *ColorPickerData);
        if !data {
            return false;
        }

        style := GetUserData(node.parent, HSVTriangleWheelStyle);
        if !style {
            return false;
        }

        using _ := data.*;
        using _ := GetHSVWheelGeometricData(style, node.rect, hsv);

        cursor := lerp(hue_point, white_point, 1 - hsv.saturation);
        cursor = lerp(cursor, black_point, 1 - hsv.value);
        cursor_style := style.triangle_cursor.states[GetState(node)];

        return IsInsideTriangle(point, hue_point, white_point, black_point)
            || IsInsideCircle(point, cursor, cursor_style.radius);
    }

    Draw :: (draw_list: *DrawList, node: *Node) -> bool {
        if IsClipped(draw_list, node.rect) {
            return false;
        }

        if !node.parent {
            return true;
        }

        data := GetUserData(node.parent, *ColorPickerData);
        if !data {
            return true;
        }

        style := GetUserData(node.parent, HSVTriangleWheelStyle);
        if !style {
            return true;
        }

        using _ := data.*;
        using _ := GetHSVWheelGeometricData(style, node.rect, hsv);

        DrawTriangle(draw_list,
            p0=hue_point, p1=black_point, p2=white_point,
            c0=MakeRGBA8(HSVToRGB(.{hsv.hue, 1, 1}), 1), c1=0x000000ff, c2=0xffffffff,
        );

        cursor := lerp(hue_point, white_point, 1 - hsv.saturation);
        cursor = lerp(cursor, black_point, 1 - hsv.value);
        cursor_style := style.triangle_cursor.states[GetState(node)];

        DrawBox(draw_list, .{
            bounds=.{xy=cursor - Vec2f.{cursor_style.radius, cursor_style.radius}, zw=cursor + Vec2f.{cursor_style.radius, cursor_style.radius}},
            corner_radiuses=Vec4f.{1,1,1,1} * cursor_style.radius,
            fill_colors=MakeBoxColors(MakeRGBA8(HSVToRGB(hsv), 1)),
            border_colors=cursor_style.border_colors,
            border_size=cursor_style.border_size,
            outer_shadow_color=cursor_style.outer_shadow_color,
            outer_shadow_offset=cursor_style.outer_shadow_offset,
            outer_shadow_size=cursor_style.outer_shadow_size,
        });

        return true;
    }

    node := GetNode(parent, location);
    node.flags |= .NoClip;
    SetSize(node, SizeFill(), SizeFill());
    SetDraw(node, Draw);
    SetHitTest(node, HitTest);

    using _ := GetHSVWheelGeometricData(style, node.rect, hsv);

    button := ButtonBehavior(node);
    if button.down {
        mouse := GetMousePosition(node.window);
        mouse = ClampToTriangle(mouse, hue_point, white_point, black_point);

        w_hue, w_white, w_black := BarycentricCoords(mouse, hue_point, white_point, black_point);

        v := clamp(w_hue + w_white, 0, 1);
        s := ifx v > 0 then clamp(w_hue / v, 0, 1) else 0;

        hsv.saturation = s;
        hsv.value = v;
    }

    return button.down;
}

HueWheel :: (parent: *Node, using data: *ColorPickerData, style: *HSVTriangleWheelStyle, location := #caller_location) -> bool {
    HitTest :: (node: *Node, point: Vec2f) -> bool {
        if !IsInsideRect(point, node.clipped_rect) {
            return false;
        }

        if !node.parent {
            return false;
        }

        data := GetUserData(node.parent, *ColorPickerData);
        if !data {
            return false;
        }

        style := GetUserData(node.parent, HSVTriangleWheelStyle);
        if !style {
            return false;
        }

        using _ := data.*;
        using _ := GetHSVWheelGeometricData(style, node.rect, hsv);

        angle := ToRads(hsv.hue);
        cursor := center + Rotate(.{outer_radius - style.wheel_thickness * 0.5, 0}, angle);
        cursor_style := style.wheel_cursor.states[GetState(node)];

        return IsInsideRing(point, center, inner_radius, outer_radius)
            || IsInsideCircle(point, cursor, cursor_style.radius);
    }

    Draw :: (draw_list: *DrawList, node: *Node) -> bool {
        if IsClipped(draw_list, node.rect) {
            return false;
        }

        if !node.parent {
            return true;
        }

        data := GetUserData(node.parent, *ColorPickerData);
        if !data {
            return true;
        }

        style := GetUserData(node.parent, HSVTriangleWheelStyle);
        if !style {
            return true;
        }

        using _ := data.*;
        using _ := GetHSVWheelGeometricData(style, node.rect, hsv);

        GetColor :: (index: int, data: *void) -> RGBA8 {
            points := cast(*[]PathPoint, data);
            hue := 360 - index / cast(float, points.count) * 360;
            return MakeRGBA8(HSVToRGB(.{hue, 1, 1}), 1);
        }

        PathPushArc(*draw_list.path, center, (inner_radius + outer_radius) * 0.5, 0, 2 * PI);
        DrawPolygonLine(draw_list, draw_list.path, true, outer_radius - inner_radius, GetColor, *draw_list.path);
        array_reset_keeping_memory(*draw_list.path);

        // Draw cursor ring
        angle := ToRads(hsv.hue);
        cursor := center + Rotate(.{outer_radius - style.wheel_thickness * 0.5, 0}, angle);
        cursor_style := style.wheel_cursor.states[GetState(node)];

        DrawBox(draw_list, .{
            bounds=.{xy=cursor - Vec2f.{cursor_style.radius, cursor_style.radius}, zw=cursor + Vec2f.{cursor_style.radius, cursor_style.radius}},
            corner_radiuses=Vec4f.{1,1,1,1} * cursor_style.radius,
            fill_colors=MakeBoxColors(MakeRGBA8(HSVToRGB(.{hsv.hue, 1, 1}), 1)),
            border_colors=cursor_style.border_colors,
            border_size=cursor_style.border_size,
            outer_shadow_color=cursor_style.outer_shadow_color,
            outer_shadow_offset=cursor_style.outer_shadow_offset,
            outer_shadow_size=cursor_style.outer_shadow_size,
        });

        return true;
    }

    node := GetNode(parent);
    node.flags |= .NoClip;
    SetSize(node, SizeFill(), SizeFill());
    SetDraw(node, Draw);
    SetHitTest(node, HitTest);

    using _ := GetHSVWheelGeometricData(style, node.rect, hsv);

    hue := hsv.hue;

    button := ButtonBehavior(node);
    if button.down {
        mouse := GetMousePosition(node.window);
        center_to_mouse := normalize(mouse - center);
        hue := ToDegs(SignedAngle(.{1,0}, center_to_mouse));
        hue = fmod_cycling(hue, 360);
        hsv.hue = hue;
    }

    return button.down;
}

ColoredSliderData :: struct {
    hue: bool;
    hsv: HSV;
    checkerboard_white: RGBA8;
    checkerboard_black: RGBA8;
    start_color: RGBA8;
    end_color: RGBA8;
}

ColoredSlider :: (parent: *Node, value: *float, min: float, max: float, step: float, style: *SliderStyle, dynamic_color: bool, location := #caller_location) -> bool, slider: *Node, background: *Node, handle: *Node {
    DrawTriangularCursor :: (draw_list: *DrawList, node: *Node) -> bool {
        if IsClipped(draw_list, node.rect) {
            return false;
        }

        if !node.parent {
            return true;
        }

        axis := ifx node.parent.desired_size.x.kind == .FitChildren
            then Axis.Y else Axis.X;
        cross := GetCrossAxis(axis);

        a := ifx axis == .X then Vec2f.{node.rect.z, node.rect.y} else node.rect.xy;
        b := ifx axis == .X then node.rect.xy else Vec2f.{node.rect.x, node.rect.w};

        c := ifx axis == .X then Vec2f.{node.size.x,0} else Vec2f.{0,-node.size.y};
        c = b + Rotate(c, PI / 3);

        // @Todo: triangle border
        DrawTriangle(draw_list, a + node.outer_shadow_offset, b + node.outer_shadow_offset, c + node.outer_shadow_offset, node.outer_shadow_color, blur_size=node.outer_shadow_size + 1);
        DrawTriangle(draw_list, a, b, c, node.fill_colors.top_left);

        a = ifx axis == .X then Vec2f.{node.rect.x, node.rect.w} else node.rect.zw;
        b = ifx axis == .X then node.rect.zw else Vec2f.{node.rect.z, node.rect.y};

        c = ifx axis == .X then Vec2f.{node.size.x,0} else Vec2f.{0,-node.size.y};
        c = a + Rotate(c, -PI / 3);

        DrawTriangle(draw_list, a + node.outer_shadow_offset, b + node.outer_shadow_offset, c + node.outer_shadow_offset, node.outer_shadow_color, blur_size=node.outer_shadow_size + 1);
        DrawTriangle(draw_list, a, b, c, node.fill_colors.top_left);

        return true;
    }

    DrawBackground :: (draw_list: *DrawList, node: *Node) -> bool {
        if IsClipped(draw_list, node.rect) {
            return false;
        }

        if !node.parent {
            return true;
        }

        using data := GetUserData(node.parent, ColoredSliderData);
        if !data {
            return true;
        }

        axis := ifx node.parent.desired_size.x.kind == .FitChildren
            then Axis.Y else Axis.X;
        cross := GetCrossAxis(axis);

        PushClipBox(draw_list, node.rect, node.corner_radiuses);

        DrawCheckerboard(draw_list, node.rect, node.size[cross] * 0.5, checkerboard_white, checkerboard_black);

        if hue {
            resolution := cast(int, Max(node.size.x / 5.0, 30));

            t := 0.0;
            for i: 0..resolution - 1 {
                t0 := node.rect.xy[axis] + t * node.size[axis];
                h0 := ifx axis == .X then t * 360 else 360 - t * 360;
                c0 := MakeRGBA8(HSVToRGB(.{h0, hsv.saturation, hsv.value}), 1);

                t += 1.0 / resolution;

                t1 := node.rect.xy[axis] + t * node.size[axis];
                h1 := ifx axis == .X then t * 360 else 360 - t * 360;
                c1 := MakeRGBA8(HSVToRGB(.{h1, hsv.saturation, hsv.value}), 1);

                p0: Vec2f;
                p0[axis] = t0;
                p0[cross] = node.rect.zw[cross];

                p1: Vec2f;
                p1[axis] = t0;
                p1[cross] = node.rect.xy[cross];

                p2: Vec2f;
                p2[axis] = t1;
                p2[cross] = node.rect.xy[cross];

                DrawTriangle(draw_list, p0=p0, p1=p1, p2=p2, c0=c0, c1=c0, c2=c1, blur_sides=0);

                p1 = p2;

                p2[axis] = t1;
                p2[cross] = node.rect.zw[cross];

                DrawTriangle(draw_list, p0=p0, p1=p1, p2=p2, c0=c0, c1=c1, c2=c1, blur_sides=0);
            }
        } else {
            c1 := ifx axis == .X then start_color else end_color;
            c2 := ifx axis == .X then end_color else start_color;

            DrawRect(draw_list, node.rect, color_top_left=c1, color_top_right=c2, color_bottom_left=c1, color_bottom_right=c2);
        }

        PopClipBox(draw_list);

        DrawNodeDefault(draw_list, node);

        return true;
    }

    modified, slider, background, handle := Slider(parent, value, min, max, step, style=style, location=location);
    if dynamic_color {
        SetDraw(background, DrawBackground);
    }

    SetDraw(handle, DrawTriangularCursor);

    return modified, slider, background, handle;
}

ColorPreviewStyle :: struct {
    using box: BoxStyle;
    opacity_checkerboard_white: RGBA8;
    opacity_checkerboard_black: RGBA8;
}

ColorPreviewFlags :: enum_flags {
    NoOpaquePreview;
}

ColorPreview :: (parent: *Node, color: RGBA8, flags: ColorPreviewFlags = 0, style: *ColorPreviewStyle = null, location := #caller_location) -> *Node {
    node := ColorPreview(parent, .{color,color,color,color}, flags, style, location);

    if node == context.omg.mouse_hovered_node {
        r, g, b, a := GetRGBAU8(color);
        rgba := ToVec4f(color);
        hsv := RGBToHSV(rgba.xyz);
        Tooltip(
            "R: %  G: %  B: %  A: %\n%, %, %, %\n\n#%",
            FormatInt.{value=r, minimum_digits=3, padding=" "},
            FormatInt.{value=g, minimum_digits=3, padding=" "},
            FormatInt.{value=b, minimum_digits=3, padding=" "},
            FormatInt.{value=a, minimum_digits=3, padding=" "},
            FormatFloat.{value=rgba.x, trailing_width=3, zero_removal=.NO},
            FormatFloat.{value=rgba.y, trailing_width=3, zero_removal=.NO},
            FormatFloat.{value=rgba.z, trailing_width=3, zero_removal=.NO},
            FormatFloat.{value=rgba.w, trailing_width=3, zero_removal=.NO},
            FormatInt.{value=cast(u32, color), base=16, minimum_digits=8},
        );
    }

    return node;
}

ColorPreview :: (parent: *Node, colors: BoxColors, flags: ColorPreviewFlags = .NoOpaquePreview, style: *ColorPreviewStyle = null, location := #caller_location) -> *Node {
    Draw :: (draw_list: *DrawList, node: *Node, opaque_preview: bool) -> bool {
        if IsClipped(draw_list, node.rect) {
            return false;
        }

        DrawBox(draw_list, .{
            bounds=node.rect,
            corner_radiuses=node.corner_radiuses,
            outer_shadow_color=node.outer_shadow_color,
            outer_shadow_offset=node.outer_shadow_offset,
            outer_shadow_size=node.outer_shadow_size,
        });

        style := GetUserData(node, ColorPreviewStyle);
        if style {
            PushClipBox(draw_list, node.rect, node.corner_radiuses);
            DrawCheckerboard(draw_list, node.rect, node.size.y / 3, style.opacity_checkerboard_white, style.opacity_checkerboard_black);
            PopClipBox(draw_list);
        }

        if opaque_preview {
            left := Vec4f.{xy=node.rect.xy, z=floor(node.rect.x + node.size.x * 0.5), w=node.rect.w};
            DrawBox(draw_list, .{
                bounds=left,
                corner_radiuses=.{node.corner_radiuses.x,0,node.corner_radiuses.z,0},
                fill_colors=SetAlpha(node.fill_colors, 1),
            });

            right := Vec4f.{x=left.z, y=left.y, zw=node.rect.zw};
            DrawBox(draw_list, .{
                bounds=right,
                corner_radiuses=.{0,node.corner_radiuses.y,0,node.corner_radiuses.w},
                fill_colors=node.fill_colors,
            });

            DrawBox(draw_list, .{
                bounds=node.rect,
                corner_radiuses=node.corner_radiuses,
                border_colors=node.border_colors,
                border_size=node.border_size,
                border_inset=node.border_inset,
            });
        } else {
            DrawBox(draw_list, .{
                bounds=node.rect,
                corner_radiuses=node.corner_radiuses,
                fill_colors=node.fill_colors,
                border_colors=node.border_colors,
                border_size=node.border_size,
                border_inset=node.border_inset,
            });
        }

        return true;
    }

    EnsureStyle(*style, "color_preview");

    node := GetNode(parent, location=location);
    node.flags |= .Focusable;

    SetSize(node, SizePx(50), SizePx(40));
    if flags & .NoOpaquePreview {
        SetDraw(node, #bake_arguments Draw(opaque_preview=false));
    } else {
        SetDraw(node, #bake_arguments Draw(opaque_preview=true));
    }
    SetUserData(node, style.*);
    Apply(node, style.box);
    SetFillColors(node, colors);

    return node;
}

ColorPreviewInput :: (
    parent: *Node,
    value: *RGBA8,
    flags: ColorPreviewFlags = 0,
    picker_flags: ColorPickerFlags = 0,
    style: *ColorPreviewStyle = null,
    location := #caller_location
) -> modified: bool, *Node {
    rgba := ToVec4f(value.*);

    modified, preview := ColorPreviewInput(parent, *rgba, flags, picker_flags, style, location);

    if modified {
        value.* = MakeRGBA8(rgba);
    }

    return modified, preview;
}

ColorPreviewInput :: (
    parent: *Node,
    value: *Vec3f,
    flags: ColorPreviewFlags = 0,
    picker_flags: ColorPickerFlags = 0,
    style: *ColorPreviewStyle = null,
    location := #caller_location
) -> modified: bool, *Node {
    rgba := Vec4f.{xyz=value.*, w=1};

    modified, preview := ColorPreviewInput(parent, *rgba, flags, picker_flags | .NoAlpha, style, location);

    if modified {
        value.* = rgba.xyz;
    }

    return modified, preview;
}

ColorPreviewInput :: (
    parent: *Node,
    value: *Vec4f,
    flags: ColorPreviewFlags = 0,
    picker_flags: ColorPickerFlags = 0,
    style: *ColorPreviewStyle = null,
    location := #caller_location
) -> bool, *Node {
    preview := ColorPreview(parent, MakeRGBA8(value.*), flags, style, location);

    modified: bool;

    preview_button := ButtonBehavior(preview);
    if preview_button.released || preview.state_flags & .ActiveLastFrame {
        preview.state_flags |= .Active;
    }

    popup_root := GetPopupRoot(preview.window);
    popup_id := GetID(GetID("color_picker"), preview.id);
    prev_popup := FindPrevFrameNode(popup_root, popup_id);

    should_deactivate := IsKeyPressed(.Escape);
    if prev_popup && preview.state_flags & .ActiveLastFrame && !(preview.state_flags & .Focused) && IsAnyMouseButtonPressed() {
        should_deactivate ||= !IsInTree(context.omg.mouse_hovered_node, prev_popup);
    }

    if preview.state_flags & .Active {
        if ColorPickerPopup(preview, value, picker_flags) {
            modified = true;
        }
    }

    // Deactivate on the next frame so active text input gets submitted
    if should_deactivate {
        preview.state_flags &= ~.Active;
    }

    return modified, preview;
}

PickColorButton :: (parent: *Node, color: *Vec4f, previous_color: Vec4f, data: *ColorPickerData, location := #caller_location) -> bool, *Node {
    modified := data.picking_color;

    clicked, pick_button := Toggle(parent, SizePx(32), SizePx(32), *data.picking_color, location=location);
    pick_button.padding = .{7,7,7,7};

    modified |= data.picking_color;

    if clicked {
        data.color_before_picking = color.*;
    }

    accept := IsMouseButtonPressed(.Left);
    cancel := IsMouseButtonPressed(.Right) || IsKeyPressed(.Escape);

    if data.picking_color && accept {
        color.* = ToVec4f(GetColorAtMousePosition());
        data.hsv = RGBToHSVPreserving(color.xyz, data.hsv);
        data.picking_color = false;
    }
    if data.picking_color && cancel {
        color.* = data.color_before_picking;
        data.hsv = RGBToHSVPreserving(color.xyz, data.hsv);
        data.picking_color = false;
    }

    if data.picking_color {
        SetMouseCapture(pick_button);
        SetCursor(GetSystemCursor(.EyeDropper));

        color.* = ToVec4f(GetColorAtMousePosition());
        data.hsv = RGBToHSVPreserving(color.xyz, data.hsv);
    }

    btn_style := GetStyle("button", ButtonStyle);

    if !g_pick_icon_image {
        LoadPickIconImage();
    }

    pick_icon := GetNode(pick_button);
    SetSize(pick_icon, SizePx(20), SizePx(20));
    SetImage(pick_icon, g_pick_icon_image);

    state := GetState(pick_button);
    SetFillColor(pick_icon, 0xffffffff);

    return modified, pick_button;
}

GetColorAtMousePosition :: inline () -> RGBA8 {
    mouse := GetMousePosition();
    return GetColorFromScreen(xx mouse.x, xx mouse.y);
}

#if OS == .WINDOWS {

GetColorFromScreen :: (x: int, y: int) -> RGBA8 {
    User32 :: #library,system "User32";
    Gdi32 :: #library,system "Gdi32";

    GetDC :: (hwnd: *void) -> *void #foreign User32;
    ReleaseDC :: (hwnd: *void, hdc: *void) -> s32 #foreign User32;
    GetPixel :: (hdc: *void, x: s32, y: s32) -> u32 #foreign Gdi32;

    monitor := GetDC(null);
    defer ReleaseDC(null, monitor);

    color := GetPixel(monitor, xx x, xx y);
    r := cast(u32, (color >>  0) & 0xff);
    g := cast(u32, (color >>  8) & 0xff);
    b := cast(u32, (color >> 16) & 0xff);
    a := cast(u32, 0xff);
    rgba := cast(RGBA8, (r << 24) | (g << 16) | (b << 8) | (a << 0));

    return rgba;
}

} else {

GetColorFromScreen :: (x: int, y: int) -> RGBA8 {
    return 0;
}

}

RGBToHSVPreserving :: (rgb: Vec3f, current: HSV) -> HSV {
    hsv := RGBToHSV(rgb);
    if hsv.saturation == 0 || hsv.value == 0 {
        hsv.hue = current.hue;
    }
    if hsv.value == 0 {
        hsv.saturation = current.saturation;
    }

    return hsv;
}

ColorPicker :: (
    parent: *Node,
    color: *Vec4f,
    previous_color := Vec4f.{0,0,0,0},
    flags: ColorPickerFlags = 0,
    style: *ColorPickerStyle = null,
    location := #caller_location
) -> modified: bool, *Node {
    LabelAndSlider :: (
        parent: *Node,
        label: string,
        value: *float, min: float, max: float, step: float,
        label_and_content_style: *LabelAndContentStyle, style: *SliderStyle, dynamic_color: bool,
        location := #caller_location
    ) -> bool, slider: *Node {
        label_width := CalculateTextSize(label_and_content_style.text.font, xx label_and_content_style.text.text_size, "AA");
        content := LabelAndContent(parent, label, label_width=SizePx(label_width.x), style=label_and_content_style, location=location);

        modified, slider := ColoredSlider(content, value, min, max, step, style, dynamic_color);

        value_text := Text(content, "%", FormatFloat.{value=value.*, trailing_width=2}, style=*label_and_content_style.text);
        approx_max_text_size := CalculateTextSize(GetFont(value_text.font_id), xx value_text.text_size, "00.00");
        SetWidth(value_text, SizePx(approx_max_text_size.x));

        return modified, slider;
    }

    EnsureStyle(*style, "color_picker");

    modified := false;

    picker := GetNode(parent);
    SetSize(picker, SizeFill(), SizeFill());
    SetLayout(picker, .LeftToRight);
    SetPadding(picker, 10, 10);
    SetChildGap(picker, 20);

    data := AddUserData(picker, ColorPickerData);
    if !data.modifying_hsv {
        data.hsv = RGBToHSVPreserving(color.xyz, data.hsv);
    }

    data.modifying_hsv = false;

    tab_content := GetNode(picker);
    SetSize(tab_content, SizeFill(), SizeFill());
    SetLayout(tab_content, .TopToBottom);

    tab_bar := TabBar(tab_content, "input_type", flags=.NoReorder, style=*style.tab_bar);
    SetChildAlign(tab_bar, 0.5, 0.5);

    if !(flags & .NoAlpha) {
        opacity_modified, opacity_slider := LabelAndSlider(tab_content, "A", *color.w, 0, 1, 0.01, *style.label_and_slider, *style.opacity_slider, style.dynamic_opacity_slider_color);
        modified |= opacity_modified;

        if style.dynamic_opacity_slider_color {
            SetUserData(opacity_slider, ColoredSliderData.{
                checkerboard_white=style.opacity_checkerboard_white,
                checkerboard_black=style.opacity_checkerboard_black,
                start_color=MakeRGBA8(color.xyz, 0),
                end_color  =MakeRGBA8(color.xyz, 1),
            });
        }

        Separator(tab_content);
    }

    if Tab(tab_bar, "HSV Wheel", "hsv_wheel", style=*style.tab) {
        hsv_wheel: *Node;
        data.modifying_hsv, hsv_wheel = HSVTriangleWheel(tab_content, data, *style.wheel);
        SetMinSize(hsv_wheel, 200, 200);
    }

    if Tab(tab_bar, "Sliders", "sliders", style=*style.tab) {
        h_modified, h_slider := LabelAndSlider(tab_content, "H", *data.hsv.hue, 0, 360, 1, *style.label_and_slider, *style.hue_slider, style.dynamic_hsv_slider_color);
        s_modified, s_slider := LabelAndSlider(tab_content, "S", *data.hsv.saturation, 0, 1, 0.01, *style.label_and_slider, *style.saturation_slider, style.dynamic_hsv_slider_color);
        v_modified, v_slider := LabelAndSlider(tab_content, "V", *data.hsv.value, 0, 1, 0.01, *style.label_and_slider, *style.value_slider, style.dynamic_hsv_slider_color);

        data.modifying_hsv |= h_modified | s_modified | v_modified;

        if style.dynamic_hsv_slider_color {
            SetUserData(h_slider, ColoredSliderData.{hue=true, hsv=data.hsv});
            SetUserData(s_slider, ColoredSliderData.{
                start_color=MakeRGBA8(HSVToRGB(.{data.hsv.hue, 0, data.hsv.value}), 1),
                end_color  =MakeRGBA8(HSVToRGB(.{data.hsv.hue, 1, data.hsv.value}), 1),
            });
            SetUserData(v_slider, ColoredSliderData.{
                start_color=MakeRGBA8(HSVToRGB(.{data.hsv.hue, data.hsv.saturation, 0}), 1),
                end_color  =MakeRGBA8(HSVToRGB(.{data.hsv.hue, data.hsv.saturation, 1}), 1),
            });
        }

        Separator(tab_content);

        r_modified, r_slider := LabelAndSlider(tab_content, "R", *color.x, 0, 1, 0.01, *style.label_and_slider, *style.red_slider, style.dynamic_rgb_slider_color);
        g_modified, g_slider := LabelAndSlider(tab_content, "G", *color.y, 0, 1, 0.01, *style.label_and_slider, *style.green_slider, style.dynamic_rgb_slider_color);
        b_modified, b_slider := LabelAndSlider(tab_content, "B", *color.z, 0, 1, 0.01, *style.label_and_slider, *style.blue_slider, style.dynamic_rgb_slider_color);

        if style.dynamic_rgb_slider_color {
            SetUserData(r_slider, ColoredSliderData.{
                start_color=MakeRGBA8(0, color.y, color.z, 1),
                end_color  =MakeRGBA8(1, color.y, color.z, 1),
            });
            SetUserData(g_slider, ColoredSliderData.{
                start_color=MakeRGBA8(color.x, 0, color.z, 1),
                end_color  =MakeRGBA8(color.x, 1, color.z, 1),
            });
            SetUserData(b_slider, ColoredSliderData.{
                start_color=MakeRGBA8(color.x, color.y, 0, 1),
                end_color  =MakeRGBA8(color.x, color.y, 1, 1),
            });
        }

        if r_modified || g_modified || b_modified {
            data.hsv = RGBToHSVPreserving(color.xyz, data.hsv);
            modified = true;
        }
    }

    if Tab(tab_bar, "Inputs", "inputs", style=*style.tab) {
        inputs := GetNode(tab_content);
        SetSize(inputs, SizeFill(), SizeFit());
        SetLayout(inputs, .TopToBottom);
        SetChildGap(inputs, 6);

        hsv_inputs := GetNode(inputs);
        SetSize(hsv_inputs, SizeFill(), SizeFit());
        SetLayout(hsv_inputs, .LeftToRight);
        SetChildGap(hsv_inputs, 4);

        data.modifying_hsv |= FloatInput(hsv_inputs, *data.hsv.hue, 0, 360, 1, prefix="H", suffix="°", trailing_digits=2);
        data.modifying_hsv |= FloatInputPercent(hsv_inputs, *data.hsv.saturation, prefix="S", suffix="%");
        data.modifying_hsv |= FloatInputPercent(hsv_inputs, *data.hsv.value, prefix="V", suffix="%");
        FloatInputPercent(hsv_inputs, *color.w, prefix="A", suffix="%");

        rgb_inputs := GetNode(inputs);
        SetSize(rgb_inputs, SizeFill(), SizeFit());
        SetLayout(rgb_inputs, .LeftToRight);
        SetChildGap(rgb_inputs, 4);

        rgb_modified: bool;

        color_input_style := GetStyle("color_input", ColorInputStyle);

        r255: u8 = xx clamp(color.x * 255, 0, 255);
        if IntInput(rgb_inputs, *r255, 0, 255, 10, prefix="R", style=*color_input_style.red_input) {
            rgb_modified = true;
            color.x = r255 / 255.0;
        }

        g255: u8 = xx clamp(color.y * 255, 0, 255);
        if IntInput(rgb_inputs, *g255, 0, 255, 10, prefix="G", style=*color_input_style.green_input) {
            rgb_modified = true;
            color.y = g255 / 255.0;
        }

        b255: u8 = xx clamp(color.z * 255, 0, 255);
        if IntInput(rgb_inputs, *b255, 0, 255, 10, prefix="B", style=*color_input_style.blue_input) {
            rgb_modified = true;
            color.z = b255 / 255.0;
        }

        a255: u8 = xx clamp(color.w * 255, 0, 255);
        if IntInput(rgb_inputs, *a255, 0, 255, 10, prefix="A", style=*color_input_style.alpha_input) {
            color.w = a255 / 255.0;
        }

        hex := cast(u32, MakeRGBA8(color));
        if IntInput(inputs, *hex, 0, 0xffffffff, prefix="#", flags=.NoDragging, base=16, min_digits=8) {
            color.* = ToVec4f(cast(RGBA8, hex));
            modified = true;
        }

        if rgb_modified {
            modified = true;
            data.hsv = RGBToHSVPreserving(color.xyz, data.hsv);
        }
    }

    if data.modifying_hsv {
        modified = true;
        color.xyz = HSVToRGB(data.hsv);
    }

    previews := GetNode(picker);
    SetLayout(previews, .TopToBottom);
    SetSize(previews, SizeFit(), SizeFill());
    SetChildGap(previews, 5);
    SetChildAlign(previews, 0.5, 0.5);

    current := GetNode(previews);
    SetLayout(current, .TopToBottom);
    SetSize(current, SizeFit(), SizeFit());

    Text(current, "New");
    ColorPreview(current, MakeRGBA8(color));

    previous := GetNode(previews);
    SetLayout(previous, .TopToBottom);
    SetSize(previous, SizeFit(), SizeFit());

    Text(previous, "Old");
    previous_preview := ColorPreview(previous, MakeRGBA8(previous_color));

    if ButtonBehavior(previous_preview).released {
        color.* = previous_color;
        modified = true;
        data.hsv = RGBToHSVPreserving(color.xyz, data.hsv);
    }

    if HasCursorControl(previous_preview) {
        SetCursor(GetSystemCursor(.Hand));
    }

    modified |= PickColorButton(previews, color, previous_color, data);

    return modified, picker;
}

ColorPickerPopup :: (parent: *Node, color: *Vec4f, flags: ColorPickerFlags = 0, style: *ColorPickerStyle = null) -> modified: bool {
    EnsureStyle(*style, "color_picker");

    window := parent.window;
    popup, is_new := GetPopupNode(window, GetID(GetID("color_picker"), parent.id));
    SetSize(popup, SizePx(450), SizePx(450));

    if is_new {
        BringForward(popup);

        popup.offset = .{parent.rect.z, parent.rect.y};
    }

    // Bring forward on mouse press of any element inside the window
    if IsAnyMouseButtonPressed() && IsInTree(context.omg.mouse_hovered_node, popup) {
        BringForward(popup);
    }

    Apply(popup, style.popup);
    if style.animate_popup & .Width {
        popup.layout_anim_flags |= .AnimateWidth;
    }
    if style.animate_popup & .Height {
        popup.layout_anim_flags |= .AnimateHeight;
    }

    DragBehavior(popup, popup);

    return ColorPicker(popup, color, .{}, flags, style);
}

ColorInputFlags :: enum_flags {
    IntegerMode;
    NoAlpha;
    NoPreview;
    NoColorPickerPopup;
}

ColorInputStyle :: struct {
    label_and_content: LabelAndContentStyle;
    red_input: TextInputStyle;
    green_input: TextInputStyle;
    blue_input: TextInputStyle;
    alpha_input: TextInputStyle;
    number_input_gap: s8;
    preview_gap: s8;
}

ColorInput :: (
    parent: *Node,
    value: *RGBA8,
    flags: ColorInputFlags = .IntegerMode,
    style: *ColorInputStyle = null,
    location := #caller_location
) -> modified: bool {
    rgba := ToVec4f(value.*);

    modified := ColorInput(parent, *rgba, flags, style, location);

    if modified {
        value.* = MakeRGBA8(rgba);
    }

    return modified;
}

ColorInput :: (
    parent: *Node,
    value: *Vec3f,
    flags: ColorInputFlags = 0,
    style: *ColorInputStyle = null,
    location := #caller_location
) -> modified: bool {
    rgba := Vec4f.{xyz=value.*, w=1};

    modified := ColorInput(parent, *rgba, flags | .NoAlpha, style, location);

    if modified {
        value.* = rgba.xyz;
    }

    return modified;
}

ColorInput :: (
    parent: *Node,
    value: *Vec4f,
    flags: ColorInputFlags = 0,
    style: *ColorInputStyle = null,
    location := #caller_location
) -> modified: bool {
    EnsureStyle(*style, "color_input");

    modified := false;

    parent = GetNode(parent, location);
    {
        SetSize(parent, SizeFill(), SizeFit());
        SetLayout(parent, .LeftToRight);
        SetChildGap(parent, style.preview_gap);
        SetChildAlign(parent, 0, 0.5);

        inputs := GetNode(parent);
        SetSize(inputs, SizeFill(), SizeFit());
        SetLayout(inputs, .LeftToRight);
        SetChildGap(inputs, style.number_input_gap);

        if flags & .IntegerMode {
            v := cast(u8, clamp(value.x * 255, 0, 255));

            modified |= IntInput(inputs, *v, 0, 255, 10, prefix="R", style=*style.red_input);
            if modified {
                value.x = v / 255.0;
            }
        } else {
            modified |= FloatInput(inputs, *value.x, 0, 1, 0.1, prefix="R", style=*style.red_input);
        }

        if flags & .IntegerMode {
            v := cast(u8, clamp(value.y * 255, 0, 255));

            modified |= IntInput(inputs, *v, 0, 255, 10, prefix="G", style=*style.green_input);
            if modified {
                value.y = v / 255.0;
            }
        } else {
            modified |= FloatInput(inputs, *value.y, 0, 1, 0.1, prefix="G", style=*style.green_input);
        }

        if flags & .IntegerMode {
            v := cast(u8, clamp(value.z * 255, 0, 255));

            modified |= IntInput(inputs, *v, 0, 255, 10, prefix="B", style=*style.blue_input);
            if modified {
                value.z = v / 255.0;
            }
        } else {
            modified |= FloatInput(inputs, *value.y, 0, 1, 0.1, prefix="B", style=*style.blue_input);
        }

        if !(flags & .NoAlpha) {
            if flags & .IntegerMode {
                v := cast(u8, clamp(value.w * 255, 0, 255));

                modified |= IntInput(inputs, *v, 0, 255, 10, prefix="A", style=*style.alpha_input);
                if modified {
                    value.w = v / 255.0;
                }
            } else {
                modified |= FloatInput(inputs, *value.w, 0, 1, 0.1, prefix="A", style=*style.alpha_input);
            }
        }

        if !(flags & .NoPreview) {
            if !(flags & .NoColorPickerPopup) {
                picker_flags: ColorPickerFlags;
                if flags & .NoAlpha {
                    picker_flags |= .NoAlpha;
                }

                modified |= ColorPreviewInput(parent, value, picker_flags=picker_flags);
            } else {
                ColorPreview(parent, MakeRGBA8(value.*));
            }
        }
    }

    return modified;
}
