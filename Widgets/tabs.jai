// @Todo: reorder tabs
// @Todo: close tabs

GlobalTabBarData :: struct {
    tab_bars: HT.Table(ID, *TabBarData);

    Destroy :: (node: *Node, data: *void) {
        using _ := cast(*GlobalTabBarData, data);
        for tab_bars {
            free(it ,, context.omg.general_purpose_allocator);
        }

        HT.table_reset(*tab_bars);
    }
}

GetTabBarData :: (id: ID) -> *TabBarData {
    global := AddGlobalUserData(GlobalTabBarData);
    if !global.tab_bars.allocator.proc {
        global.tab_bars.allocator = context.omg.general_purpose_allocator;
    }

    ptr := HT.find_or_add(*global.tab_bars, id);
    if !ptr.* {
        ptr.* = New(TabBarData ,, context.omg.general_purpose_allocator);
    }

    return ptr.*;
}

TabBarData :: struct {
    active_tab: ID;
    next_active_tab: ID;
}

TabStyle :: struct {
    button: ButtonStyle;
    close_button: ButtonStyle;
    close_button_size: float;
}

/**
 * @brief Tab bar widget
 *
 * @see Tab
 */
TabBar :: inline (parent: *Node, str_id: string, size := 0.0, style: *BoxStyle = null) -> *Node {
    return TabBar(parent, GetID(str_id), size, style);
}

/**
 * @brief Tab bar widget
 *
 * @see Tab
 */
TabBar :: inline (parent: *Node, size := 0.0, style: *BoxStyle = null, location := #caller_location) -> *Node {
    return TabBar(parent, GetID(location), size, style);
}

/**
 * @brief Tab bar widget
 *
 * @see Tab
 */
TabBar :: (parent: *Node, local_id: ID, size := 0.0, style: *BoxStyle = null) -> *Node {
    EnsureStyle(*style, "tab_bar");

    if size <= 0 {
        text := GetStyle("text", TextStyle);
        size = text.text_size / 14.0 * 40.0;
    }

    node := GetNode(parent, local_id);
    {
        SetSize(node, SizeFill(), SizePx(size));
        node.flags |= .SortChildren;

        data := GetTabBarData(node.id);
        data.active_tab = data.next_active_tab;
        data.next_active_tab = 0;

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

    node, is_new := GetNode(parent, str_id);
    {
        SetSize(node, SizeFit(), SizeFill());
        SetChildAlign(node, 0.5, 0.5);

        if is_new {
            node.z_index = parent.num_children;
        }

        // z_index must be even to leave room when we move tabs
        node.z_index *= 2;

        data := GetTabBarData(parent.id);
        assert(data != null);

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
        if down {
            delta := GetMousePosition().x - context.omg.mouse_captured_at.x;
            if abs(delta) > 6 {
                mouse := GetMousePosition(node.window);
                prev := node.tree_last_frame.prev_sibling;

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
        Text(node, "%", label, style=*style.button.states[state].text);

        if opened && CloseButton(node, style.close_button_size, style=*style.close_button) {
            opened.* = false;

            if data.next_active_tab == node.id {
                data.next_active_tab = 0;
            }
        }

        return active, node;
    }
}
