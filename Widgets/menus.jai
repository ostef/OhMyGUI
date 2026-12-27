MenuItemStyle :: struct {
    button: ButtonStyle;
    checkmark: CheckmarkStyle;
    checkmark_size := 0.9;
}

/**
 * @brief Horizontal menu bar widget.
 */
MenuBar :: (parent: *Node, str_id: string, act_as_title_bar: bool = false, style: *BoxStyle = null) -> *Node {
    EnsureStyle(*style, "menu_bar");

    node := GetNode(parent, str_id);
    {
        SetLayout(node, .LeftToRight);
        SetSize(node, SizeFill(), SizeFit());
        SetChildAlign(node, 0, 0.5);

        if act_as_title_bar {
            node.flags |= .Focusable;

            if HasMouseFocus(node) {
                parent.window.hovered_area = .Draggable;
            }
        }

        Apply(node, style);
    }

    return node;
}

/**
 * @brief Button widget used inside menus and menu bars.
 */
MenuItem :: (parent: *Node, icon: TextureHandle, icon_size: float, text: string, selected := false, style: *MenuItemStyle = null, location := #caller_location) -> clicked: bool, *Node {
    EnsureStyle(*style, "menu_item");

    node := GetNode(parent, location);
    {
        SetLayout(node, .LeftToRight);
        SetChildAlign(node, 0, 0.5);

        if parent.child_layout_mode == .TopToBottom || parent.child_layout_mode == .BottomToTop {
            SetSize(node, SizeFill(), SizeFit());
            SetMinWidthFit(node, parent.desired_size.x.kind == .FitChildren);
        } else {
            SetSize(node, SizeFit(), SizeFit());
        }

        button := ButtonBehavior(node);
        if button.released {
            CloseAllMenus(parent);
        }

        state := GetState(node);

        if icon_size > 0 {
            icon_node := GetNode(node, "icon");
            SetSize(icon_node, SizePx(icon_size), SizePx(icon_size));

            if icon {
                SetImage(icon_node, icon);
                SetFillColor(icon_node, style.button.states[state].icon_color);
            }
        }

        text_node := GetNode(node, "text");
        SetText(text_node, text);

        if selected {
            node.state_flags |= .Active;

            fill := GetNode(node);
            SetSize(fill, SizeFill(), SizeFill());

            size := GetLineHeight(style.button.states[state].text.font, xx style.button.states[state].text.text_size) * style.checkmark_size;

            checkmark := GetNode(node);
            SetSize(checkmark, SizePx(size), SizePx(size));
            SetDraw(checkmark, DrawCheckmark);
            SetUserData(checkmark, style.checkmark);

            checkmark.state_flags |= node.state_flags;
            Apply(checkmark, style.checkmark);
        }

        Apply(node, style.button.states[state].background);
        Apply(text_node, style.button.states[state].text);

        return button.released, node;
    }
}

/**
 * @brief Button widget used inside menus and menu bars.
 */
MenuItem :: (parent: *Node, text: string, selected := false, style: *MenuItemStyle = null, location := #caller_location) -> clicked: bool, *Node {
    clicked, node := MenuItem(parent, 0, 0, text, selected, style, location);
    return clicked, node;
}

MenuData :: struct {
    wants_close: bool;
    parent_menu: *Node;
    submenus: [..]*Node;

    Destroy :: (node: *Node, data: *void) {
        using _ := cast(*MenuData, data);
        array_reset(*submenus);
    }
}

/**
 * @brief Walk up the menu tree to find the root menu.
 */
FindRootMenu :: (menu: *MenuData) -> *Node, *MenuData {
    root_menu := menu.parent_menu;
    root_menu_data := ifx root_menu then GetUserData(root_menu, MenuData);
    while root_menu_data && root_menu_data.parent_menu {
        parent_data := GetUserData(root_menu_data.parent_menu, MenuData);
        if !parent_data {
            break;
        }

        root_menu = root_menu_data.parent_menu;
        root_menu_data = parent_data;
    }

    return root_menu, root_menu_data;
}

/**
 * @brief Request close of a menu. The menu is closed on the next frame.
 */
CloseMenu :: (node: *Node) {
    data := GetUserData(node, MenuData);
    if data {
        data.wants_close = true;
    }
}

/**
 * @brief Close all of the menus in the hierarchy.
 */
CloseAllMenus :: (node: *Node) {
    data := GetUserData(node, MenuData);
    while data {
        data.wants_close = true;

        node = data.parent_menu;
        data = ifx node then GetUserData(node, MenuData);
    }
}

/**
 * @brief Check if a Node is in a menu or one of its submenus.
 */
IsInMenuOrSubmenus :: (node: *Node, of: *Node) -> bool {
    if IsInTree(node, of) {
        return true;
    }

    menu := GetUserData(of, MenuData);
    if !menu {
        return false;
    }

    for menu.submenus {
        if IsInMenuOrSubmenus(node, it) {
            return true;
        }
    }

    return false;
}

MenuStyle :: struct {
    using background: BoxStyle;
    min_width_px := 50.0;
    max_width_px := 300.0;
    max_height_px := FLOAT32_INFINITY;
    animate: enum_flags {
        Width;
        Height;
    } = .Height;
}

Apply :: inline (node: *Node, style: MenuStyle) {
    Apply(node, style.background);

    SetMinWidth(node, style.min_width_px);
    SetMaxWidth(node, style.max_width_px);
    SetMaxHeight(node, style.max_height_px);

    if style.animate & .Width {
        node.layout_anim_flags |= .AnimateWidth;
    }
    if style.animate & .Height {
        node.layout_anim_flags |= .AnimateHeight;
    }
}

/**
 * @brief Menu item widget that opens a menu.
 */
Menu :: (
    parent: *Node,
    icon: TextureHandle,
    icon_size: float,
    text: string,
    menu_item_style: *MenuItemStyle = null,
    menu_style: *MenuStyle = null,
    location := #caller_location
) -> menu: *Node, menu_item: *Node {
    EnsureStyle(*menu_item_style, "menu_item");
    EnsureStyle(*menu_style, "menu");

    parent_menu_data := GetUserData(parent, MenuData);

    menu_id := GetID(GetID("menu"), GetID(GetID(location), parent.id));
    popup_root := GetPopupRoot(parent.window);
    prev_frame_menu := FindPrevFrameNode(popup_root, menu_id);
    menu_data := ifx prev_frame_menu then GetUserData(prev_frame_menu, MenuData);

    menu_item := GetNode(parent, location);
    {
        SetChildAlign(menu_item, 0, 0.5);

        if parent_menu_data {
            SetSize(menu_item, SizeFill(), SizeFit());
            SetMinWidthFit(menu_item);
        } else {
            SetSize(menu_item, SizeFit(), SizeFit());
        }

        icon_node: *Node;
        if icon_size > 0 {
            icon_node = GetNode(menu_item, "icon");
            SetSize(icon_node, SizePx(icon_size), SizePx(icon_size));
        }

        text_node := GetNode(menu_item, "text");
        SetText(text_node, text);

        button := ButtonBehavior(menu_item);
        if button.released || menu_item.state_flags & .ActiveLastFrame {
            menu_item.state_flags |= .Active;
        }

        if parent_menu_data && HasMouseFocus(menu_item) && context.omg.mouse_focus_time > 0.5 {
            menu_item.state_flags |= .Active;
        } else if (menu_item.state_flags & .Active) && ShouldCloseMenu(prev_frame_menu) {
            menu_item.state_flags &= ~.Active;
        }

        state := GetState(menu_item);

        Apply(menu_item, menu_item_style.button.states[state].background);
        Apply(text_node, menu_item_style.button.states[state].text);

        if icon && icon_node {
            SetImage(icon_node, icon);
            SetFillColor(icon_node, menu_item_style.button.states[state].icon_color);
        }

        font := GetFont(text_node.font_id);
        if parent_menu_data && font {
            SetWidth(text_node, SizeFill());
            SetMinWidthFit(text_node);

            chevron_size := GetLineHeight(font, xx text_node.text_size);
            chevron_size = floor(chevron_size * 0.5);
            Chevron(menu_item, SizePx(chevron_size), SizePx(chevron_size), .Right, text_node.text_color);
        }
    }

    menu: *Node;
    if menu_item.state_flags & .Active {
        menu = GetNode(popup_root, menu_id);
        assert(prev_frame_menu == null || menu == prev_frame_menu);
        {
            SetLayout(menu, .TopToBottom);
            SetSize(menu, SizeFit(), SizeFit());

            BringForward(menu);

            menu_data = AddUserData(menu, MenuData);
            array_reset_keeping_memory(*menu_data.submenus);

            if parent_menu_data {
                menu_data.parent_menu = parent;
                array_add(*parent_menu_data.submenus, menu);
                menu.offset = .{menu_item.rect.z, menu_item.rect.y};
            } else {
                menu_data.parent_menu = null;
                menu.offset = .{menu_item.rect.x, menu_item.rect.w};
            }

            Apply(menu, menu_style);

            ScrollViewBehavior(menu, .Y);
        }
    }

    return menu, menu_item;
}

/**
 * @brief Menu item widget that opens a menu.
 */
Menu :: (
    parent: *Node,
    text: string,
    menu_item_style: *MenuItemStyle = null,
    menu_style: *MenuStyle = null,
    location := #caller_location
) -> menu: *Node, menu_item: *Node {
    menu, menu_item := Menu(parent, 0, 0, text, menu_item_style, menu_style, location);
    return menu, menu_item;
}

ContextMenuData :: struct {
    opened: bool;
}

/**
 * @brief Open a menu when right clicking on the Node.
 */
ContextMenu :: (parent: *Node, style: *MenuStyle = null, location := #caller_location) -> *Node {
    EnsureStyle(*style, "menu");

    using _ := AddUserData(parent, ContextMenuData);

    button := ButtonBehavior(parent, .Right);

    menu_id := GetID(GetID("menu"), GetID(GetID(location), parent.id));
    popup_root := GetPopupRoot(parent.window);
    prev_frame_menu := FindPrevFrameNode(popup_root, menu_id);
    menu_data := ifx prev_frame_menu then GetUserData(prev_frame_menu, MenuData);

    if button.released {
        opened = true;
    }

    if opened && ShouldCloseMenu(prev_frame_menu) {
        opened = false;
    }

    menu: *Node;
    if opened {
        menu = GetNode(popup_root, menu_id);
        assert(prev_frame_menu == null || menu == prev_frame_menu);
        {
            SetLayout(menu, .TopToBottom);
            SetSize(menu, SizeFit(), SizeFit());

            BringForward(menu);

            menu_data = AddUserData(menu, MenuData);
            array_reset_keeping_memory(*menu_data.submenus);

            if button.released {
                menu.offset = GetMousePosition(menu.window) - menu.parent.rect.xy;
            }

            Apply(menu, style);

            ScrollViewBehavior(menu, .Y);
        }
    }

    return menu;
}

/**
 * @brief Should a menu be closed?
 *
 * Check if a menu should be closed. A menu is closed when clicking outside of it, pressing escape,
 * or when a menu higher up in the menu tree is opened by hovering.
 */
ShouldCloseMenu :: (window: *Window, id: ID) -> bool {
    popup_root := GetPopupRoot(window);
    menu := FindPrevFrameNode(popup_root, id);
    if !menu {
        return false;
    }

    return ShouldCloseMenu(menu);
}

/**
 * @brief Should a menu be closed?
 *
 * Check if a menu should be closed. A menu is closed when clicking outside of it, pressing escape,
 * or when a menu higher up in the menu tree is opened by hovering.
 */
ShouldCloseMenu :: (menu: *Node) -> bool {
    if !menu {
        return false;
    }

    menu_data := GetUserData(menu, MenuData);
    if !menu_data {
        return false;
    }

    if IsKeyPressed(.Escape) || menu_data.wants_close {
        return true;
    }

    if IsAnyMouseButtonPressed() {
        return !IsInMenuOrSubmenus(context.omg.mouse_hovered_node, menu);
    }

    if context.omg.mouse_hover_time > 0.5 {
        if IsInMenuOrSubmenus(context.omg.mouse_hovered_node, menu) {
            return false;
        }

        root_menu, root_menu_data := FindRootMenu(menu_data);
        if root_menu_data && IsInMenuOrSubmenus(context.omg.mouse_hovered_node, root_menu) {
            return true;
        }
    }

    return false;
}
