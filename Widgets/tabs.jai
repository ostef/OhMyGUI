TabBarData :: struct {
    flags: TabBarFlags;
    active_tab: ID;
    next_active_tab: ID;
    tab_order: [..]ID;

    Destroy :: (node: *Node, data: *void) {
        using _ := cast(*TabBarData, data);
        array_reset(*tab_order);
    }

    Serialize :: (serializer: *Serializer, node: *Node, data: *void) {
        using _ := cast(*TabBarData, data);

        WriteInt(serializer, "active_tab", active_tab);

        BeginArray(serializer, "tab_order");
        defer EndArray(serializer);

        for tab_order {
            WriteInt(serializer, it);
        }
    }

    Deserialize :: (deserializer: *Deserializer, node: *Node, data: *void) -> bool {
        using _ := cast(*TabBarData, data);

        array_reset_keeping_memory(*tab_order);

        if !ReadInt(deserializer, "active_tab", *next_active_tab) {
            return false;
        }

        if !BeginArray(deserializer, "tab_order") {
            return false;
        }

        defer EndArray(deserializer);

        while !IsAtEndOfArray(deserializer) {
            id: ID;
            if !ReadInt(deserializer, *id) {
                return false;
            }

            array_add(*tab_order, id);
        }

        return true;
    }
}

TabStyle :: struct {
    button: ButtonStyle;
    close_button: ButtonStyle;
    close_button_size: float;
    min_width := 75.0;
    move_when: enum {
        Down;     ///> Move the tab continuously while the mouse button is down.
        Released; ///> Move the tab upon mouse release, show a hint with the disabled style while it's down.
    } = .Down;
    animate: enum_flags {
        X;
        Width;
    } = .X | .Width;
}

TabBarFlags :: enum_flags {
    NoReorder;
}

/**
 * @brief Tab bar widget
 *
 * @see Tab
 */
TabBar :: inline (parent: *Node, str_id: string, size := 0.0, flags: TabBarFlags = 0, style: *BoxStyle = null) -> *Node {
    return TabBar(parent, GetID(str_id), size, flags, style);
}

/**
 * @brief Tab bar widget
 *
 * @see Tab
 */
TabBar :: inline (parent: *Node, size := 0.0, flags: TabBarFlags = 0, style: *BoxStyle = null, location := #caller_location) -> *Node {
    return TabBar(parent, GetID(location), size, flats, style);
}

/**
 * @brief Tab bar widget
 *
 * @see Tab
 */
TabBar :: (parent: *Node, local_id: ID, size := 0.0, flags: TabBarFlags = 0, style: *BoxStyle = null) -> *Node {
    EnsureStyle(*style, "tab_bar");

    if size <= 0 {
        text := GetStyle("text", TextStyle);
        size = text.text_size / 14.0 * 40.0;
    }

    node := GetNode(parent, local_id);
    {
        SetSize(node, SizeFill(), SizePx(size));
        node.flags |= .SortChildren;

        data, is_new := AddUserData(node, TabBarData, recycle=true);
        data.flags = flags;
        data.active_tab = data.next_active_tab;
        data.next_active_tab = 0;

        if !is_new {
            array_reset_keeping_memory(*data.tab_order);

            for :PrevFrameChildren node {
                array_add(*data.tab_order, it.id);
            }
        }

        Apply(node, style);
    }

    return node;
}

/**
 * @brief Tab widget
 *
 * @see TabBar
 */
Tab :: (parent: *Node, label: string, str_id: string, opened: *bool = null, style: *TabStyle = null) -> bool, *Node {
    EnsureStyle(*style, "tab");

    if opened && !opened.* {
        return false, null;
    }

    data := GetUserData(parent, TabBarData);
    assert(data != null);

    node, is_new := GetNode(parent, str_id);
    {
        SetSize(node, SizeFit(), SizeFill());
        SetMinWidth(node, style.min_width);
        SetChildAlign(node, 0.5, 0.5);

        if style.animate & .X {
            node.layout_anim_flags |= .AnimateRelativeX;
        }
        if style.animate & .Width {
            node.layout_anim_flags |= .AnimateWidth;
        }

        if is_new {
            node.z_index = parent.num_children;

            for data.tab_order {
                if it == node.id {
                    node.z_index = xx it_index;
                    break;
                }
            }
        }

        // z_index must be even to leave room when we move tabs
        node.z_index *= 2;

        if data && data.active_tab == 0 {
            data.active_tab = node.id;
            data.next_active_tab = node.id;
        }

        using _ := ButtonBehavior(node);

        // Activate tab
        if pressed && data {
            // Set the active tab next frame and not the current frame, otherwise
            // we can get two active tabs at the same time
            data.next_active_tab = node.id;
        }

        // Move tab
        if down && !(data.flags & .NoReorder) {
            if style.move_when == {
            case .Down;
                delta := GetMousePosition().x - context.omg.mouse_captured_at.x;
                if abs(delta) > 6 {
                    mouse := GetMousePosition(node.window);

                    prev: *Node;
                    for :PrevFrameChildren node.parent {
                        if it.tree_last_frame.next_sibling == node {
                            prev = it;
                            break;
                        }
                    }

                    // Move the tab left only if the mouse enters where the rect would be, otherwise
                    // it can cause the tab to move left then right then left... each frame
                    if prev {
                        prev_limit := prev.rect.x + node.size.x;
                        if mouse.x < prev_limit {
                            node.z_index -= 3; // Decrease by 3 so our index is one below the tab on the left
                        }
                    }

                    if mouse.x > node.rect.z {
                        node.z_index += 3; // Increase by 3 so our index is one above the tab on the right
                    }
                }

            case .Released;
                mouse := GetMousePosition(node.window);

                hint_z_index := -1;
                for :PrevFrameChildren node.parent {
                    if mouse.x > it.rect.x + it.size.x * 0.5 {
                        hint_z_index = it_index * 2 + 1;
                    }
                }

                if hint_z_index != node.z_index - 1 && hint_z_index != node.z_index + 1 {
                    if IsMouseButtonReleased(.Left) {
                        node.z_index = xx hint_z_index;
                    } else {
                        hint := GetNode(parent, "tab_hint");
                        SetSize(hint, SizePx(style.min_width), SizeFill());
                        Apply(hint, style.button.disabled.background);

                        hint.z_index = xx hint_z_index;
                    }
                }
            }
        }

        active := data && data.active_tab == node.id;
        if active {
            node.state_flags |= .Active;

            // Keep the tab active for the next frame unless another tab wants to be active
            if data.next_active_tab == 0 {
                data.next_active_tab = node.id;
            }
        }

        state := GetState(node);

        Apply(node, style.button.states[state].background);

        text := Text(node, "%", label, style=*style.button.states[state].text);
        SetWidth(text, SizeFill());
        SetMinWidthFit(text);

        if opened && CloseButton(node, style.close_button_size, style=*style.close_button) {
            opened.* = false;

            if data.next_active_tab == node.id {
                data.next_active_tab = 0;
            }
        }

        return active, node;
    }
}

SetActiveTab :: (tab_bar: *Node, str_id: string) {
    SetActiveTab(tab_bar, GetID(str_id));
}

SetActiveTab :: (tab_bar: *Node, id: ID) {
    data := GetUserData(tab_bar, TabBarData);
    assert(data != null);

    data.next_active_tab = id;
}
