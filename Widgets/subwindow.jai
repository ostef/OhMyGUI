SubwindowData :: struct {
    id: ID;
    position: Vec2f;
    size: Vec2f;
    z_index: s32;
    wants_close: bool;
    wants_collapse: bool;
    wants_expand: bool;
    wants_focus: bool;
    collapsed: bool;
    was_docked: bool;
    was_undocked_using_mouse: bool;
}

GlobalSubwindowsData :: struct {
    entries: [..]SubwindowData;
    subwindow_spawn_position_cursors: HashMap(*Window, Vec2f);

    Destroy :: (data: *void) {
        using _ := cast(*GlobalSubwindowsData, data);
        array_reset(*entries);
        HashMapFree(*subwindow_spawn_position_cursors);
    }

    Serialize :: (serializer: *Serializer, data: *void) {
        using _ := cast(*GlobalSubwindowsData, data);

        BeginArray(serializer, "entries");
        {
            defer EndArray(serializer);

            for entries {
                BeginMap(serializer);
                defer EndMap(serializer);

                // @Todo: save whether the window is closed or not
                WriteInt(serializer, "id", it.id);
                WriteVector(serializer, "position", it.position);
                WriteVector(serializer, "size", it.size);
                WriteInt(serializer, "z_index", it.z_index);
                WriteBool(serializer, "collapsed", it.collapsed);
            }
        }
    }

    Deserialize :: (deserializer: *Deserializer, data: *void) -> bool {
        using _ := cast(*GlobalSubwindowsData, data);

        if !BeginArray(deserializer, "entries") {
            return false;
        }

        defer EndArray(deserializer);

        while !IsAtEndOfArray(deserializer) {
            if !BeginMap(deserializer) {
                return false;
            }

            defer EndMap(deserializer);

            entry: SubwindowData;
            if !ReadInt(deserializer, "id", *entry.id) {
                return false;
            }
            if !ReadVector(deserializer, "position", *entry.position) {
                return false;
            }
            if !ReadVector(deserializer, "size", *entry.size) {
                return false;
            }
            if !ReadInt(deserializer, "z_index", *entry.z_index) {
                return false;
            }
            if !ReadBool(deserializer, "collapsed", *entry.collapsed) {
                return false;
            }

            // Only add the deserialized entry if it does not already exist
            exists := false;
            for entries {
                if it.id == entry.id {
                    exists = true;
                    break;
                }
            }

            if !exists {
                array_add(*entries, entry);
            }
        }

        return true;
    }
}

GetGlobalSubwindowsData :: () -> *GlobalSubwindowsData {
    return AddGlobalUserData(GlobalSubwindowsData);
}

GetSubwindowData :: (id: ID) -> *SubwindowData, is_new: bool {
    global := GetGlobalSubwindowsData();

    for * global.entries {
        if it.id == id {
            return it, false;
        }
    }

    result := array_add(*global.entries);
    result.id = id;

    return result, true;
}

SubwindowFlags :: enum_flags {
    NoTitleBar;
    NoClose;
    NoCollapse;
    NoResize;
    NoMove;
    NoMoveFromBackground;
    NoDocking;

    NoVerticalScrollbar;
    NoHorizontalScrollbar;

    NoVerticalScroll;
    NoHorizontalScroll;

    NoScrollbar :: NoVerticalScrollbar | NoHorizontalScrollbar;
    NoScroll :: NoVerticalScroll | NoHorizontalScroll;
}

SubwindowTitleBarStateStyle :: struct {
    background: BoxStyle;
    text: TextStyle;
    text_align := Vec2f.{0, 0.5};
    cursor: PlatformCursorHandle;
}

SubwindowTitleBarStyle :: struct {
    using _: StateStyle(SubwindowTitleBarStateStyle);

    button_size := 20.0;
    collapse_button: ButtonStyle;
    close_button: ButtonStyle;
}

SubwindowStyle :: struct {
    title_bar: SubwindowTitleBarStyle;
    background: BoxStyle;
    docked_background: BoxStyle;
    vertical_scrollbar: ScrollbarStyle;
    horizontal_scrollbar: ScrollbarStyle;
    resize_handle_size := 8.0;
    resize_handle_inset := -6.0;
    corner_resize_handle_size := 20.0;
}

SubwindowTitleBar :: (
    data: *SubwindowData,
    subwindow: *Node,
    parent: *Node,
    title: string,
    flags: SubwindowFlags,
    style: *SubwindowTitleBarStyle
) -> *Node {
    node := GetNode(parent, "title_bar");
    {
        SetSize(node, SizeFill(), SizeFit());

        text_container := GetNode(node, "text_container");
        SetSize(text_container, SizeFill(), SizeFit());

        text := GetNode(text_container, "text");
        SetText(text, title);

        if !(flags & .NoCollapse) {
            if CollapseButton(node, style.button_size, style=*style.collapse_button) {
                if data.collapsed {
                    data.wants_expand = true;
                } else {
                    data.wants_collapse = true;
                }
            }
        }

        if !(flags & .NoClose) {
            if CloseButton(node, style.button_size, style=*style.collapse_button) {
                data.wants_close = true;
            }
        }

        state := GetState(node);
        Apply(node, style.states[state].background);
        Apply(text, style.states[state].text);
        SetChildAlign(text_container, style.states[state].text_align);

        if HasCursorControl(node) {
            SetCursor(style.states[state].cursor);
        }
    }

    return node;
}

ResizeHandle :: enum {
    Top;
    Bottom;
    Left;
    Right;
    TopLeft;
    TopRight;
    BottomLeft;
    BottomRight;
}

SubwindowResizeBehavior :: (subwindow: *Node, handle: *Node, min_size: Vec2f, avail_area: Vec4f, direction: ResizeHandle) {
    Cursors :: SystemCursor.[
        .ResizeVertical,
        .ResizeVertical,
        .ResizeHorizontal,
        .ResizeHorizontal,
        .ResizeNWSE,
        .ResizeNESW,
        .ResizeNESW,
        .ResizeNWSE,
    ];

    button := ButtonBehavior(handle);

    if button.pressed {
        context.omg.mouse_captured_node_value = WindowToScreen(subwindow.window, subwindow.rect);
    }

    if button.down {
        mouse_delta := GetMousePosition() - context.omg.mouse_captured_at;
        new_rect := ScreenToWindow(subwindow.window, context.omg.mouse_captured_node_value);
        to_modify: struct {x: bool; y: bool; z: bool; w: bool;}

        if #complete direction == {
        case .Top; to_modify.y = true;
        case .Bottom; to_modify.w = true;
        case .Left; to_modify.x = true;
        case .Right; to_modify.z = true;
        case .TopLeft; to_modify.x = true; to_modify.y = true;
        case .TopRight; to_modify.z = true; to_modify.y = true;
        case .BottomLeft; to_modify.x = true; to_modify.w = true;
        case .BottomRight; to_modify.z = true; to_modify.w = true;
        }

        if to_modify.x {
            new_rect.x = clamp(new_rect.x + mouse_delta.x, avail_area.x, new_rect.z - min_size.x);
        }
        if to_modify.y {
            new_rect.y = clamp(new_rect.y + mouse_delta.y, avail_area.y, new_rect.w - min_size.y);
            new_rect.y = min(new_rect.y, avail_area.w - min_size.y); // Keep title bar visible
        }
        if to_modify.z {
            new_rect.z = clamp(new_rect.z + mouse_delta.x, new_rect.x + min_size.x, avail_area.z);
        }
        if to_modify.w {
            new_rect.w = clamp(new_rect.w + mouse_delta.y, new_rect.y + min_size.y, avail_area.w);
        }

        new_offset := new_rect.xy - subwindow.parent.rect.xy;
        new_size := new_rect.zw - new_rect.xy;

        subwindow.offset = new_offset;
        SetSize(subwindow, SizePx(new_size.x), SizePx(new_size.y));
    }

    if HasCursorControl(handle) {
        SetCursor(GetSystemCursor(Cursors[direction]));
    }
}

SubwindowResizeHandles :: (data: *SubwindowData, subwindow: *Node, min_size: Vec2f, style: *SubwindowStyle) -> *Node {
    SetLayout(subwindow, .None);

    title_and_content := GetNode(subwindow, "title_and_content");
    SetLayout(title_and_content, .TopToBottom);

    resize_handles := GetNode(subwindow, "resize_handles");
    SetLayout(resize_handles, .TopToBottom);

    top := GetNode(resize_handles, "top");
    SetSize(top, SizeFill(), SizeFit());
    SetLayout(top, .LeftToRight);

    middle := GetNode(resize_handles, "middle");
    SetSize(middle, SizeFill(), SizeFill());
    SetLayout(middle, .LeftToRight);

    bottom := GetNode(resize_handles, "bottom");
    SetSize(bottom, SizeFill(), SizeFit());
    SetLayout(bottom, .LeftToRight);
    SetChildAlign(bottom, 0, 1);

    resize_tl := GetNode(top, "resize_tl");
    SetSize(resize_tl, SizePx(style.corner_resize_handle_size), SizePx(style.corner_resize_handle_size));
    resize_t  := GetNode(top, "resize_t");
    SetSize(resize_t, SizeFill(), SizePx(style.resize_handle_size));
    resize_tr := GetNode(top, "resize_tr");
    SetSize(resize_tr, SizePx(style.corner_resize_handle_size), SizePx(style.corner_resize_handle_size));

    resize_l := GetNode(middle, "resize_l");
    SetSize(resize_l, SizePx(style.resize_handle_size), SizeFill());
    center_fill := GetNode(middle, "center");
    SetSize(center_fill, SizeFill(), SizeFill());
    resize_r := GetNode(middle, "resize_r");
    SetSize(resize_r, SizePx(style.resize_handle_size), SizeFill());

    resize_bl := GetNode(bottom, "resize_bl");
    SetSize(resize_bl, SizePx(style.corner_resize_handle_size), SizePx(style.corner_resize_handle_size));
    resize_b  := GetNode(bottom, "resize_b");
    SetSize(resize_b, SizeFill(), SizePx(style.resize_handle_size));
    resize_br := GetNode(bottom, "resize_br");
    SetSize(resize_br, SizePx(style.corner_resize_handle_size), SizePx(style.corner_resize_handle_size));

    resize_handles_expand := Vec2f.{1,1} * max(-style.resize_handle_inset, 0);
    avail_area := subwindow.parent.rect;
    avail_area = InflateRect(avail_area, Vec4f.{xy=resize_handles_expand,zw=resize_handles_expand});

    if !data.collapsed {
        SubwindowResizeBehavior(subwindow, resize_t, min_size + resize_handles_expand * 2, avail_area, .Top);
        SubwindowResizeBehavior(subwindow, resize_b, min_size + resize_handles_expand * 2, avail_area, .Bottom);
    }

    SubwindowResizeBehavior(subwindow, resize_l, min_size + resize_handles_expand * 2, avail_area, .Left);
    SubwindowResizeBehavior(subwindow, resize_r, min_size + resize_handles_expand * 2, avail_area, .Right);

    if !data.collapsed {
        SubwindowResizeBehavior(subwindow, resize_tl, min_size + resize_handles_expand * 2, avail_area, .TopLeft);
        SubwindowResizeBehavior(subwindow, resize_tr, min_size + resize_handles_expand * 2, avail_area, .TopRight);
        SubwindowResizeBehavior(subwindow, resize_bl, min_size + resize_handles_expand * 2, avail_area, .BottomLeft);
        SubwindowResizeBehavior(subwindow, resize_br, min_size + resize_handles_expand * 2, avail_area, .BottomRight);
    }

    resize_handles.desired_size = subwindow.desired_size;

    title_and_content.desired_size = subwindow.desired_size;
    title_and_content.desired_size.x.value -= resize_handles_expand.x * 2;
    if data.collapsed {
        title_and_content.desired_size.y = SizeFit();
    } else {
        title_and_content.desired_size.y.value -= resize_handles_expand.y * 2;
    }
    title_and_content.offset = resize_handles_expand;

    return title_and_content;
}

GetSubwindowTitleBar :: (node: *Node) -> *Node {
    if !node {
        return null;
    }

    title_bar := FindNode(node, "title_bar");
    if title_bar {
        return title_bar;
    }

    title_and_content := FindNode(node, "title_and_content");
    if !title_and_content {
        return null;
    }

    return FindNode(title_and_content, "title_bar");
}

/**
 * @brief Dockable subwindow widget.
 *
 * Dockable subwindow widget. The subwindow can be moved, resized, collapsed or closed unless specified otherwise.
 * It creates a container for an optional menu area below the title bar as well as a content node that is scrollable using the mouse wheel and scrollbars.
 *
 * @returns The main content area of the subwindow.
 * @returns The menu container of the subwindow.
 * @returns The root node of the subwindow, where data is attached.
 */
Subwindow :: (
    window: *Window,
    title: string,
    str_id: string,
    opened: *bool = null,
    initial_size: Vec2f = .{300,300},
    min_size: Vec2f = .{32,32},
    flags: SubwindowFlags = 0,
    style: *SubwindowStyle = null
) -> content: *Node, menu_container: *Node, subwindow: *Node {
    EnsureStyle(*style, "subwindow");

    if opened && !opened.* {
        return null, null, null;
    }

    if !opened {
        flags |= .NoClose;
    }

    resize_handles_expand := ifx !(flags & .NoResize) then Vec2f.{1,1} * max(-style.resize_handle_inset, 0);
    avail_area: Vec4f;
    title_bar_size: Vec2f;

    subwindow_id := GetID(str_id);

    data, is_new_data := GetSubwindowData(subwindow_id);

    if data.wants_collapse {
        data.collapsed = true;
        data.wants_collapse = false;
    }
    expanded_this_frame: bool;
    if data.wants_expand {
        data.collapsed = false;
        data.wants_expand = false;
        expanded_this_frame = true;
    }

    should_close := data.wants_close;
    data.wants_close = false;

    if should_close && opened {
        opened.* = false;
        return null, null, null;
    }

    content, menu_container, subwindow: *Node;
    dock_node, dock_node_data := GetSubwindowDockNode(subwindow_id);
    defer data.was_docked = dock_node != null;

    if dock_node && (flags & .NoDocking) {
        UndockSubwindow(dock_node_data, subwindow_id);
        dock_node = null;
        dock_node_data = null;
    }

    hscroll := (flags & .NoHorizontalScroll) == 0;
    vscroll := (flags & .NoVerticalScroll) == 0;
    hscrollbar := (flags & .NoHorizontalScrollbar) == 0 && (flags & .NoHorizontalScroll) == 0;
    vscrollbar := (flags & .NoVerticalScrollbar) == 0 && (flags & .NoVerticalScroll) == 0;
    content_parent: *Node;

    if !dock_node {
        defer if data {
            data.position = subwindow.offset + resize_handles_expand;

            data.size.x = subwindow.desired_size.x.value - resize_handles_expand.x * 2;
            if !data.collapsed {
                data.size.y = subwindow.desired_size.y.value - resize_handles_expand.y* 2;
            }

            data.z_index = subwindow.z_index;
        }

        subwindow=, is_new := GetPopupNode(window, subwindow_id, is_global_id=true);
        defer data.was_undocked_using_mouse = false;

        if is_new {
            if !data || is_new_data || data.was_docked {
                SetSize(subwindow, SizePx(initial_size.x), SizePx(initial_size.y));

                subwindow.z_index = subwindow.parent.num_children;

                global := GetGlobalSubwindowsData();
                cursor := HashMapInsert(*global.subwindow_spawn_position_cursors, window);
                cursor.* += .{50, 50};

                window_w, window_h := GetWindowSize(window);
                if cursor.x + initial_size.x > xx window_w {
                    cursor.x = 50;
                    cursor.y = 50;
                } else if cursor.y + initial_size.y > xx window_h {
                    cursor.y = 50;
                }

                subwindow.offset = cursor;
            } else {
                SetSize(subwindow, SizePx(data.size.x), SizePx(data.size.y));
                subwindow.offset = data.position;
                subwindow.z_index = data.z_index;
            }

            subwindow.desired_size.x.value += resize_handles_expand.x * 2;
            subwindow.desired_size.y.value += resize_handles_expand.y * 2;

            subwindow.offset -= resize_handles_expand;
        } else if data.collapsed {
            SetSize(subwindow, SizePx(subwindow.size.x), SizeFit());
        } else if expanded_this_frame {
            SetSize(subwindow, SizePx(subwindow.size.x), SizePx(data.size.y));
        } else {
            SetSize(subwindow, SizePx(subwindow.size.x), SizePx(subwindow.size.y));
        }

        SetLayout(subwindow, .TopToBottom);

        subwindow.flags |= .Focusable | .Scrollable; // Prevent the mouse from getting used through the window

        if data.wants_focus {
            BringForward(subwindow);
            data.wants_focus = false;
        }

        // Bring forward on mouse press of any element inside the window
        if IsAnyMouseButtonPressed() && IsInTree(context.omg.mouse_hovered_node, subwindow) {
            BringForward(subwindow);
        }

        title_and_content := ifx flags & .NoResize
            then subwindow
            else SubwindowResizeHandles(data, subwindow, min_size, style);

        avail_area = subwindow.parent.rect;
        if !(flags & .NoResize) {
            avail_area = InflateRect(avail_area, Vec4f.{xy=resize_handles_expand,zw=resize_handles_expand});
        }

        title_bar := ifx !(flags & .NoTitleBar)
            then SubwindowTitleBar(data, subwindow, title_and_content, title, flags, *style.title_bar);

        if data.collapsed {
            SetHeight(subwindow, SizeFit());
        }

        title_bar_size = ifx title_bar then title_bar.size;
        if title_bar && !(flags & .NoResize) {
            title_bar_size += resize_handles_expand * 2;
        }

        if title_bar && !(flags & .NoMove) {
            if data.was_undocked_using_mouse {
                offset := context.omg.mouse_captured_node_value.xy;

                SetMouseCapture(title_bar);
                SetMouseFocus(title_bar);

                subwindow.offset = GetMousePosition(window) + offset;
                subwindow.offset -= resize_handles_expand;
                context.omg.mouse_captured_node_value = .{xy=subwindow.offset};
            }

            interaction, drag_delta := DragBehavior(subwindow, title_bar, .{xy=avail_area.xy, zw=avail_area.zw - title_bar_size});
            if drag_delta != .{} {
                BringForward(subwindow);
            }

            if !(flags & .NoDocking) && !IsKeyDown(.Shift) && (interaction.down || interaction.released) {
                hovered_dock_node, is_hovering_split, hovered_split := GetHoveredDockSpaceAndSplit();
                if hovered_dock_node {
                    hovered_dock_node.show_split_hints = true;
                    hovered_dock_node.show_target_split = is_hovering_split;
                    hovered_dock_node.target_split = hovered_split;

                    if interaction.released && is_hovering_split {
                        DockSubwindow(hovered_dock_node, subwindow_id, hovered_split);
                    }
                }
            }
        }

        content_parent = title_and_content;

        Apply(title_and_content, style.background);

        subwindow.flags |= .NoClip;
        title_and_content.padding = .{};
        title_and_content.child_gap = .{};

        if data.collapsed {
            return null, null, subwindow;
        }
    } else {
        tab_bar := FindNode(dock_node, "docked_subwindows_tab_bar");
        if !tab_bar {
            return null, null, null;
        }

        tab_opened := true;
        tab_active, tab := Tab(tab_bar, title, tprint("tab.%", str_id), ifx opened then *tab_opened);

        if data.wants_focus {
            SetActiveTab(tab_bar, tab.id);
            data.wants_focus = false;
        }

        if opened && !tab_opened {
            data.wants_close = true;
        }

        if tab && IsCapturingMouse(tab) {
            start := context.omg.mouse_captured_at;
            current := GetMousePosition();

            if abs(current.y - start.y) > tab.size.y {
                data.was_undocked_using_mouse = UndockSubwindow(dock_node_data, subwindow_id);
                context.omg.mouse_captured_node_value = .{xy=WindowToScreen(window, tab.rect.xy) - context.omg.mouse_captured_at};
            }
        }

        if !tab_active {
            return null, null, null;
        }

        content_parent = GetNode(dock_node, GetID(GetID("subwindow_content"), subwindow_id));
        SetSize(content_parent, SizeFill(), SizeFill());

        Apply(content_parent, style.docked_background);

        content_parent.padding = .{};
        content_parent.child_gap = .{};
    }

    content_and_hscrollbar, content_and_vscrollbar: *Node;
    if hscrollbar {
        content_and_hscrollbar = GetNode(content_parent, "content_and_hscrollbar");
        SetLayout(content_and_hscrollbar, .TopToBottom);
        SetSize(content_and_hscrollbar, SizeFill(), SizeFill());
        content_parent = content_and_hscrollbar;
    }

    if vscrollbar {
        content_and_vscrollbar = GetNode(content_parent, "content_and_vscrollbar");
        SetLayout(content_and_vscrollbar, .LeftToRight);
        SetSize(content_and_vscrollbar, SizeFill(), SizeFill());
        content_parent = content_and_vscrollbar;
    }

    content_parent = GetNode(content_parent);
    SetLayout(content_parent, .TopToBottom);
    SetSize(content_parent, SizeFill(), SizeFill());

    // Base the ID off of the subwindow ID, regardless of what is the parent
    // This keeps the descendants' IDs stable when docked/undocked
    menu_container_id := GetID(GetID("menu_container"), subwindow_id);
    menu_container = GetNode(content_parent, menu_container_id, is_global_id=true);
    {
        SetSize(menu_container, SizeFill(), SizeFit());
        SetLayout(menu_container, .TopToBottom);
    }

    content_id := GetID(GetID("content"), subwindow_id);
    content = GetNode(content_parent, content_id, is_global_id=true);
    {
        SetSize(content, SizeFill(), SizeFill());
        SetLayout(content, .TopToBottom);
        content.flags |= .PadClipBox;

        if dock_node {
            content.padding = style.docked_background.padding;
            content.child_gap = style.docked_background.child_gap;
        } else {
            content.padding = style.background.padding;
            content.child_gap = style.background.child_gap;
        }

        if subwindow && !(flags & .NoMove) && !(flags & .NoMoveFromBackground) {
            _, drag_delta := DragBehavior(subwindow, content, .{xy=avail_area.xy, zw=avail_area.zw - title_bar_size});
            if drag_delta != .{} {
                BringForward(subwindow);
            }
        }

        axes: AxisFlags;
        if hscroll {
            axes |= .X;
        }
        if vscroll {
            axes |= .Y;
        }

        ScrollViewBehavior(content, axes);

        if hscrollbar && content.children_size.x > 0 && content.children_size.x > content.size.x - content.padding.x - content.padding.z {
            Scrollbar(content_and_hscrollbar, content, .X, style=*style.horizontal_scrollbar);
        }
        if vscrollbar && content.children_size.y > 0 && content.children_size.y > content.size.y - content.padding.y - content.padding.w {
            Scrollbar(content_and_vscrollbar, content, .Y, style=*style.vertical_scrollbar);
        }
    }

    return content, menu_container, subwindow;
}

FocusSubwindow :: (str_id: string) {
    FocusSubwindow(GetID(str_id));
}

FocusSubwindow :: (id: ID) {
    subwindow_data := GetSubwindowData(id);
    if subwindow_data {
        subwindow_data.wants_focus = true;
    }
}
