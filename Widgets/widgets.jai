#load "default_theme.jai";
#load "buttons.jai";
#load "text_input.jai";
#load "sliders.jai";
#load "menus.jai";
#load "subwindow.jai";
#load "color_picker.jai";
#load "combo.jai";
#load "tables.jai";
#load "tree.jai";
#load "dock_space.jai";
#load "tabs.jai";
#load "debug_view.jai";
#load "grid_view.jai";

LabelAndContentStyle :: struct {
    padding: Vec4b;
    child_gap: Vec2b;
    text: TextStyle;
    text_align := 0.0;
    content_align := 0.0;
}

/**
 * @brief Container widget for label followed by content.
 */
LabelAndContent :: (
    parent: *Node,
    label: string,
    width: Size1D = .{kind=.FillParent, value=1},
    label_width: Size1D = .{kind=.FillParent, value=0.5},
    style: *LabelAndContentStyle = null,
    location := #caller_location
) -> *Node, container: *Node {
    EnsureStyle(*style, "label_and_content");

    node := GetNode(parent, location);
    SetSize(node, width, SizeFit());
    SetChildGap(node, style.child_gap);
    SetChildAlign(node, 0, 0.5);
    SetLayout(node, .LeftToRight);
    SetPadding(node, style.padding);

    text_container := GetNode(node);
    SetSize(text_container, label_width, SizeFit());
    SetChildAlign(text_container, style.text_align, 0.5);

    Text(text_container, "%", label, style=*style.text);

    content := GetNode(node);
    SetSize(content, SizeFill(), SizeFit());
    SetLayout(content, .LeftToRight);
    SetChildGap(content, style.child_gap);
    SetChildAlign(content, style.content_align, 0.5);

    return content, node;
}

/**
 * @brief Image widget.
 */
Image :: (parent: *Node, image: TextureHandle, width: u32, height: u32, uv_bounds: Vec4f = .{0,0,1,1}, location := #caller_location) -> *Node {
    node := GetNode(parent, location);
    SetImage(node, image, uv_bounds);
    SetSize(node, SizePx(xx width), SizePx(xx height));
    SetFillColor(node, 0xffffffff);

    return node;
}

/**
 * @brief Flags for the text widgets
 */
TextFlags :: enum_flags u32 {
    Wrap;       ///> Wrap the text when it goes outside the node width.
    Justify;    ///> When wrapping text, stretch the spaces between words so that wrapped lines span the full node width.
}

/**
 * @brief Header text widget with string formatting.
 */
Header :: (parent: *Node, fmt_str: string, args: ..Any, flags: TextFlags = 0, style: *TextStyle = null, location := #caller_location) -> *Node {
    EnsureStyle(*style, "header");

    return Text(parent, fmt_str, ..args, flags=flags, style=style, location=location);
}

/**
 * @brief Text widget with string formatting.
 */
Text :: (parent: *Node, fmt_str: string, args: ..Any, flags: TextFlags = 0, style: *TextStyle = null, location := #caller_location) -> *Node {
    EnsureStyle(*style, "text");

    node := GetNode(parent, location);
    SetText(node, tprint(fmt_str, ..args));

    if flags & .Wrap {
        node.flags |= .WrapText;
    }
    if flags & .Justify {
        node.flags |= .JustifyText;
    }

    if flags & .Wrap {
        SetWidth(node, SizeFill());
    } else {
        SetWidth(node, SizeFit());
    }
    SetHeight(node, SizeFit());

    Apply(node, style);

    return node;
}

ClickableTextStateStyle :: struct {
    text: TextStyle;
    cursor: PlatformCursorHandle;
}

ClickableTextStyle :: StateStyle(ClickableTextStateStyle);

/**
 * @brief Clickable text widget with string formatting.
 */
ClickableText :: (parent: *Node, fmt_str: string, args: ..Any, flags: TextFlags = 0, style: *ClickableTextStyle = null, location := #caller_location) -> clicked: bool, double_clicked: bool, *Node {
    EnsureStyle(*style, "clickable_text");

    node := GetNode(parent, location);
    SetText(node, tprint(fmt_str, ..args));

    if flags & .Wrap {
        node.flags |= .WrapText;
    }
    if flags & .Justify {
        node.flags |= .JustifyText;
    }

    if flags & .Wrap {
        SetWidth(node, SizeFill());
    } else {
        SetWidth(node, SizeFit());
    }
    SetHeight(node, SizeFit());

    button := ButtonBehavior(node);

    state := GetState(node);
    Apply(node, style.states[state].text);

    if HasCursorControl(node) {
        SetCursor(style.states[state].cursor);
    }

    return button.released, button.double_clicked, node;
}

SeparatorStyle :: struct {
    color_start: RGBA8;
    color_end: RGBA8;
    thickness := 1.0;
    padding: Vec4b;
    text_gap: s8 = 8;
    text_padding := 12.0;
    text_offset := 10.0;
    text_align := 0.0;
    text: TextStyle;
}

/**
 * @brief Invisible spacing node.
 *
 * Invisible spacing node that takes into account the parent's child gap.
 *
 * @param amount Size of the spacing, must be greater than 2 * parent.child_gap on the layout axis, otherwise this function has no effect.
 */
Spacing :: (parent: *Node, amount: float) {
    if parent.child_layout_mode == .TopToBottom || parent.child_layout_mode == .BottomToTop {
        if 2.0 * parent.child_gap.y > amount {
            return;
        }

        node := GetNode(parent);
        SetSize(node, SizeFill(), SizePx(amount - 2.0 * parent.child_gap.y));
    } else {
        if 2.0 * parent.child_gap.x > amount {
            return;
        }

        node := GetNode(parent);
        SetSize(node, SizePx(amount - 2.0 * parent.child_gap.x), SizeFill());
    }
}

/**
 * @brief Separator line. Horizontal or vertical depending on the parent layout.
 */
Separator :: (parent: *Node, spacing := 20.0, style: *SeparatorStyle = null, location := #caller_location) -> *Node {
    if parent.child_layout_mode == .TopToBottom || parent.child_layout_mode == .BottomToTop {
        return HorizontalSeparator(parent, spacing, style, location);
    } else {
        return VerticalSeparator(parent, spacing, style, location);
    }
}

/**
 * @brief Horizontal separator line.
 */
HorizontalSeparator :: (parent: *Node, spacing := 20.0, style: *SeparatorStyle = null, location := #caller_location) -> *Node {
    EnsureStyle(*style, "separator");

    node := GetNode(parent, location);
    SetSize(node, SizeFill(), SizePx(spacing - 2.0 * parent.child_gap.y));
    SetChildAlign(node, 0.5, 0.5);
    SetPadding(node, style.padding);

    separator := GetNode(node);
    SetSize(separator, SizeFill(), SizePx(style.thickness));
    SetFillColors(separator, style.color_start, style.color_end, style.color_start, style.color_end);

    return node;
}

/**
 * @brief Horizontal separator line with formatted text.
 */
HorizontalSeparatorText :: (parent: *Node, fmt_str: string, args: ..Any, spacing := 20.0, style: *SeparatorStyle = null, location := #caller_location) -> *Node {
    EnsureStyle(*style, "separator");

    node := GetNode(parent, location);
    SetSize(node, SizeFill(), SizePx(spacing - 2.0 * parent.child_gap.y));
    SetChildAlign(node, 0.5, 0.5);
    SetChildGap(node, style.text_gap);
    SetPadding(node, style.padding);
    SetLayout(node, .LeftToRight);

    if style.text_align > 0 || style.text_offset > 0 {
        separator := GetNode(node);
        SetSize(separator, SizeFill(clamp(style.text_align, 0, 1)), SizePx(style.thickness));
        SetMinWidth(separator, style.text_offset);
        SetFillColors(separator, style.color_start, style.color_end, style.color_start, style.color_end);
    }

    Text(node, fmt_str, ..args, style=*style.text);

    if style.text_align < 1 {
        separator := GetNode(node);
        SetSize(separator, SizeFill(max(1 - style.text_align, 0)), SizePx(style.thickness));
        SetFillColors(separator, style.color_start, style.color_end, style.color_start, style.color_end);
    }

    return node;
}

/**
 * @brief Vertical separator line.
 */
VerticalSeparator :: (parent: *Node, spacing := 20.0, style: *SeparatorStyle = null, location := #caller_location) -> *Node {
    EnsureStyle(*style, "separator");

    node := GetNode(parent, location);
    SetSize(node, SizePx(spacing - 2.0 * parent.child_gap.x), SizeFill());
    SetChildAlign(node, 0.5, 0.5);
    SetPadding(node, style.padding);

    separator := GetNode(node);
    SetSize(separator, SizePx(style.thickness), SizeFill());
    SetFillColors(separator, style.color_start, style.color_start, style.color_end, style.color_end);

    return node;
}

/**
 * @brief Tooltip widget over all the other elements.
 */
Tooltip :: (window: *Window = null) -> *Node {
    if !window {
        window = GetMouseFocusedWindow();
        if !window {
            return null;
        }
    }

    style := GetStyle("tooltip", TooltipStyle);
    mouse_pos := GetMousePosition(window);

    node := GetPopupNode(window, "tooltip");
    {
        BringForward(node);

        SetSize(node, SizeFit(), SizeFit());
        node.offset = mouse_pos + .{16, 16};

        Apply(node, style.background);
        if style.animate & .Width {
            node.layout_anim_flags |= .AnimateWidth;
        }
        if style.animate & .Height {
            node.layout_anim_flags |= .AnimateHeight;
        }
    }

    return node;
}

TooltipStyle :: struct {
    background: BoxStyle;
    animate: enum_flags {
        Width;
        Height;
    } = .Width | .Height;
    text: TextStyle;
}

/**
 * @brief Tooltip widget with text contents.
 */
Tooltip :: (fmt_str: string, args: ..Any, window: *Window = null) -> *Node {
    tooltip := Tooltip(window);
    if !tooltip {
        return null;
    }

    style := GetStyle("tooltip", TooltipStyle);
    Text(tooltip, fmt_str, ..args, style=*style.text);

    return tooltip;
}

/**
 * @brief Show a tooltip widget when the Node has been hovered for a certain amount of time.
 */
FocusTooltip :: (node: *Node, min_focus_time := 0.5) -> *Node {
    if IsAnyMouseButtonDown() {
        return null;
    }

    if context.omg.mouse_focused_node == node && context.omg.mouse_focus_time >= min_focus_time {
        return Tooltip(node.window);
    }

    return null;
}

/**
 * @brief Show a tooltip widget with text when the Node has been hovered for a certain amount of time.
 */
FocusTooltip :: (node: *Node, fmt_str: string, args: ..Any, min_focus_time := 0.5) -> *Node {
    tooltip := FocusTooltip(node, min_focus_time);
    if !tooltip {
        return null;
    }

    style := GetStyle("tooltip", TooltipStyle);
    Text(tooltip, fmt_str, ..args, style=*style.text);

    return tooltip;
}

/**
 * @brief Capture mouse wheel for a Node.
 */
ScrollBehavior :: (node: *Node) -> Vec2f {
    node.flags |= .Scrollable;

    if IsDisabled() {
        return .{};
    }

    if context.omg.scroll_focused_node == node {
        return GetMouseWheel();
    }

    return .{};
}

/**
 * @brief Perform mouse wheel scroll interaction logic for a Node.
 */
ScrollViewBehavior :: (node: *Node, axis: AxisFlags) {
    ScrollViewBehavior(node, node, axis);
}

/**
 * @brief Perform mouse wheel scroll interaction logic for a Node.
 */
ScrollViewBehavior :: (node: *Node, target: *Node, axis: AxisFlags) {
    scroll := ScrollBehavior(node);

    if axis & .X {
        SetContentScrollX(target, target.scroll.x + scroll.x);
    }

    if axis & .Y {
        SetContentScrollY(target, target.scroll.y + scroll.y);
    }
}

/**
 * @brief Set scroll value, clamped by the content size
 */
SetContentScroll :: inline (node: *Node, axis: Axis, value: float) {
    if axis == .X {
        SetContentScrollX(node, value);
    } else {
        SetContentScrollY(node, value);
    }
}

/**
 * @brief Set scroll value, clamped by the content size
 */
SetContentScrollX :: inline (node: *Node, value: float) {
    avail_scroll := node.size.x - node.padding.x - node.padding.z - node.children_size.x;
    node.scroll.x = clamp(value, avail_scroll, 0);
}

/**
 * @brief Set scroll value, clamped by the content size
 */
SetContentScrollY :: inline (node: *Node, value: float) {
    avail_scroll := node.size.y - node.padding.y - node.padding.w - node.children_size.y;
    node.scroll.y = clamp(value, avail_scroll, 0);
}

ContainerStyle :: struct {
    background: BoxStyle;
    header: TextStyle;
    header_padding: Vec4b;
    horizontal_scrollbar: ScrollbarStyle;
    vertical_scrollbar: ScrollbarStyle;
}

ContainerFlags :: enum_flags {
    NoBackground;
    ScrollX;
    ScrollY;
    ScrollbarX;
    ScrollbarY;

    Scroll :: ScrollX | ScrollY;
    Scrollbar :: ScrollbarX | ScrollbarY;
}

/**
 * @brief Container widget that can be scrolled via the mouse wheel or scrollbars.
 */
Container :: (parent: *Node, width: Size1D, height: Size1D, flags: ContainerFlags = 0, style: *ContainerStyle = null, location := #caller_location) -> content: *Node, container: *Node {
    content, container := Container(parent, "", width, height, flags, style, location);
    return content, container;
}

/**
 * @brief Container widget that can be scrolled via the mouse wheel or scrollbars.
 */
Container :: (parent: *Node, header: string, width: Size1D, height: Size1D, flags: ContainerFlags = 0, style: *ContainerStyle = null, location := #caller_location) -> content: *Node, container: *Node {
    EnsureStyle(*style, "container");

    PushDisabled(false);
    defer PopDisabled();

    node := GetNode(parent, location);
    SetSize(node, width, height);
    SetLayout(node, .TopToBottom);

    if !(flags & .NoBackground) {
        Apply(node, style.background);
    }

    SetChildGap(node, 0);
    SetPadding(node, 0, 0);

    if header {
        header_container := GetNode(node);
        SetSize(header_container, SizeFit(), SizeFit());
        SetPadding(header_container, style.header_padding);

        Header(header_container, "%", header);
    }

    content_and_hscrollbar, content_and_vscrollbar: *Node;
    content_parent := node;

    if flags & .ScrollbarX {
        content_and_hscrollbar = GetNode(content_parent, "content_and_hscrollbar");
        SetLayout(content_and_hscrollbar, .TopToBottom);
        SetSize(content_and_hscrollbar, SizeFill(), SizeFill());
        content_parent = content_and_hscrollbar;
    }

    if flags & .ScrollbarY {
        content_and_vscrollbar = GetNode(content_parent, "content_and_vscrollbar");
        SetLayout(content_and_vscrollbar, .LeftToRight);
        SetSize(content_and_vscrollbar, SizeFill(), SizeFill());
        content_parent = content_and_vscrollbar;
    }

    content := GetNode(content_parent);
    SetSize(content, width, height);
    SetChildGap(content, style.background.child_gap);
    SetPadding(content, style.background.padding);
    SetLayout(content, parent.child_layout_mode);

    scroll_view_axes: AxisFlags;
    if flags & .ScrollX {
        scroll_view_axes |= .X;
    }
    if flags & .ScrollY {
        scroll_view_axes |= .Y;
    }

    if flags & .Scroll {
        ScrollViewBehavior(content, scroll_view_axes);
    }

    if (flags & .ScrollbarX) && content.children_size.x > 0 && content.children_size.x > content.size.x - content.padding.x - content.padding.z {
        Scrollbar(content_and_hscrollbar, content, .X, style=*style.horizontal_scrollbar);
    }
    if (flags & .ScrollbarY) && content.children_size.y > 0 && content.children_size.y > content.size.y - content.padding.y - content.padding.w {
        Scrollbar(content_and_vscrollbar, content, .Y, style=*style.vertical_scrollbar);
    }

    return content, node;
}

/**
 * @brief Perform mouse drag interaction logic for a Node.
 */
DragBehavior :: (target: *Node, node: *Node, avail_area := Vec4f.{-FLOAT32_INFINITY,-FLOAT32_INFINITY,FLOAT32_INFINITY,FLOAT32_INFINITY}) -> ButtonResult,  delta: Vec2f {
    interaction := ButtonBehavior(node);

    if interaction.pressed {
        context.omg.mouse_captured_node_value = .{xy=target.offset};
    }

    delta: Vec2f;
    if interaction.down {
        delta = GetMousePosition() - context.omg.mouse_captured_at;
        original_offset := context.omg.mouse_captured_node_value.xy;
        target.offset = original_offset + delta;

        target.offset = clamp(target.offset, avail_area.xy, avail_area.zw);
    }

    return interaction, delta;
}

ProgressBarStyle :: struct {
    height: float;
    background: BoxStyle;
    fill: BoxStyle;
}

/**
 * @brief Progress bar widget.
 */
ProgressBar :: (parent: *Node, value: float, style: *ProgressBarStyle = null, location := #caller_location) -> *Node {
    EnsureStyle(*style, "progress_bar");

    node := GetNode(parent, location);
    {
        SetLayout(node, .None);
        SetSize(node, SizeFill(), SizePx(style.height));

        Apply(node, style.background);

        fill := GetNode(node);
        SetSize(fill, SizePercent(value), SizeFill());

        Apply(fill, style.fill);
    }

    return node;
}

ArrowDirection :: enum {
    Up;
    Down;
    Left;
    Right;
}

/**
 * @brief Draw a rotated triangular arrow.
 *
 * Draw a rotated triangular arrow. Use #bake_arguments with a constant rotation to make this into a Node draw function.
 */
DrawArrow :: (draw_list: *DrawList, node: *Node, rotation: float) -> bool {
    if IsClipped(draw_list, node.rect) {
        return false;
    }

    if (node.text_color & 0xff) == 0 {
        return true;
    }

    center := (node.rect.xy + node.rect.zw) * 0.5;
    half_w := node.size.x * 0.5;
    half_h := node.size.y * 0.5;

    p0 := center + Rotate(Vec2f.{half_w, -half_h}, rotation);
    p1 := center + Rotate(Vec2f.{-half_w, -half_h}, rotation);
    p2 := center + Rotate(Vec2f.{0, half_h}, rotation);

    DrawTriangle(draw_list, p0, p1, p2, node.text_color);

    return true;
}

/**
 * @brief Triangular arrow widget.
 */
Arrow :: (parent: *Node, width: Size1D, height: Size1D, direction: ArrowDirection, color: RGBA8, location := #caller_location) -> *Node {
    node := GetNode(parent, location);
    SetSize(node, width, height);
    SetTextColor(node, color);

    if #complete direction == {
    case .Up;
        SetDraw(node, #bake_arguments DrawArrow(rotation=PI));
    case .Down;
        SetDraw(node, #bake_arguments DrawArrow(rotation=0));
    case .Left;
        SetDraw(node, #bake_arguments DrawArrow(rotation=PI * 0.5));
    case .Right;
        SetDraw(node, #bake_arguments DrawArrow(rotation=PI * 0.75));
    }

    return node;
}

/**
 * @brief Draw a rotated chevron.
 *
 * Draw a rotated chevron. Use #bake_arguments with a constant rotation to make this into a Node draw function.
 */
DrawChevron :: (draw_list: *DrawList, node: *Node, rotation: float) -> bool {
    if IsClipped(draw_list, node.rect) {
        return false;
    }

    if (node.text_color & 0xff) == 0 {
        return true;
    }

    center := (node.rect.xy + node.rect.zw) * 0.5;
    half_w := node.size.x * 0.5;
    half_h := node.size.y * 0.5;

    p0 := center + Rotate(Vec2f.{half_w, -half_h * 0.5}, rotation);
    p1 := center + Rotate(Vec2f.{-half_w, -half_h * 0.5}, rotation);
    p2 := center + Rotate(Vec2f.{0, half_h * 0.5}, rotation);

    array_add(*draw_list.path, .{position=p0});
    array_add(*draw_list.path, .{position=p2});
    array_add(*draw_list.path, .{position=p1});

    DrawPolygonLine(draw_list, draw_list.path, false, 1, node.text_color);

    array_reset_keeping_memory(*draw_list.path);

    return true;
}

/**
 * @brief Chevron widget.
 */
Chevron :: (parent: *Node, width: Size1D, height: Size1D, direction: ArrowDirection, color: RGBA8, location := #caller_location) -> *Node {
    node := GetNode(parent, location);
    SetSize(node, width, height);
    SetTextColor(node, color);

    if #complete direction == {
    case .Up;
        SetDraw(node, #bake_arguments DrawChevron(rotation=PI));
    case .Down;
        SetDraw(node, #bake_arguments DrawChevron(rotation=0));
    case .Left;
        SetDraw(node, #bake_arguments DrawChevron(rotation=PI * 0.5));
    case .Right;
        SetDraw(node, #bake_arguments DrawChevron(rotation=-PI * 0.5));
    }

    return node;
}
