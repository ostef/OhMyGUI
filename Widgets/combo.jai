ComboStyle :: struct {
    button: ButtonStyle;
    menu: MenuStyle;
    item: MenuItemStyle;
    arrow_size := Vec2f.{10, 6};
    arrow_style: enum {
        Arrow;
        Chevron;
    };
}

Capitalize :: (str: string) -> string {
    buffer: [..]u8;
    Capitalize(*buffer, str);

    return xx buffer;
}

Capitalize :: (buffer: *[..]u8, str: string) {
    is_upper :: (byte: u8) -> bool {
        if byte >= #char "A" && byte <= #char "Z" {
            return true;
        }

        return false;
    }

    first_letter := true;
    for i: 0..str.count - 1 {
        c := str[i];
        if is_alpha(c) {
            if first_letter {
                c = to_upper(c);
                first_letter = false;
            } else if is_upper(c) && !is_upper(str[i - 1]) {
                array_add(buffer, #char " ");
            }
        }

        if c == #char "_" {
            c = #char " ";
            first_letter = true;
        }

        array_add(buffer, c);
    }
}

EnumAsString :: (value: Any) -> string {
    if !value.type || value.type.type != .ENUM {
        return tprint("%", value);
    }

    type := cast(*Type_Info_Enum, value.type);

    int_value: s64;
    if type.runtime_size == {
    case 1; int_value = cast(*s8, value.value_pointer).*;
    case 2; int_value = cast(*s16, value.value_pointer).*;
    case 4; int_value = cast(*s32, value.value_pointer).*;
    case 8; int_value = cast(*s64, value.value_pointer).*;
    }

    if type.enum_type_flags & .FLAGS {
        if int_value == 0 {
            for type.values {
                if it == 0 {
                    return Capitalize(type.names[it_index] ,, temp);
                }
            }

            return "None";
        }

        buffer: [..]u8;
        buffer.allocator = temp;

        append :: (buffer: *[..]u8, str: string) {
            for str {
                array_add(buffer, it);
            }
        }

        printed_flags: s64 = 0;
        for type.values {
            matching := int_value & it;
            if matching != it {
                continue;
            }

            // Don't print the same flags twice (aliases...)
            if !(matching & ~printed_flags) {
                continue;
            }

            printed_flags |= matching;

            if buffer.count > 0 {
                append(*buffer, ", ");
            }
            Capitalize(*buffer, type.names[it_index]);
        }

        unmatched := int_value & ~printed_flags;
        if unmatched {
            if buffer.count > 0 {
                append(*buffer, ", ");
            }
            append(*buffer, "???");

            return xx buffer;
        }

        return xx buffer;
    } else {
        for type.values {
            if it == int_value {
                return Capitalize(type.names[it_index] ,, temp);
            }
        }

        return "???";
    }
}

/**
 * @brief Combo box widget for enum values.
 */
EnumCombo :: inline (
    parent: *Node,
    value: *$T,
    style: *ComboStyle = null,
    location := #caller_location
) -> modified: bool, button: *Node, menu: *Node
#modify { return cast(*Type_Info, T).type == .ENUM; } {
    modified, button, menu := EnumCombo(parent, type_info(T), value, style, location);
    return modified, button, menu;
}

/**
 * @brief Combo box widget for enum values.
 */
EnumCombo :: inline (
    parent: *Node,
    type: *Type_Info_Enum,
    ptr: *void,
    style: *ComboStyle = null,
    location := #caller_location
) -> modified: bool, button: *Node, menu: *Node {
    GetItem :: (index: int, user_data: *void) -> string, selected: bool {
        value := cast(*Any, user_data).*;
        info := cast(*Type_Info_Enum, value.type);
        ptr := value.value_pointer;

        value64: s64;
        if info.runtime_size == {
        case 1; value64 = cast(*s8, ptr).*;
        case 2; value64 = cast(*s16, ptr).*;
        case 4; value64 = cast(*s32, ptr).*;
        case 8; value64 = cast(*s64, ptr).*;
        }

        if info.enum_type_flags & .FLAGS {
            item := info.values[index];
            selected := (value64 & item) == item;

            return Capitalize(info.names[index] ,, temp), selected;
        } else {
            _, value_index := array_find(info.values, value64);
            return Capitalize(info.names[index] ,, temp), index == value_index;
        }
    }

    any: Any;
    any.value_pointer = ptr;
    any.type = type;

    clicked_item, button, menu := Combo(parent, EnumAsString(any), type.values.count, GetItem, *any, style, location);
    if clicked_item >= 0 {
        if type.enum_type_flags & .FLAGS {
            if type.runtime_size == {
            case 1;
                item := cast,no_check(s8, type.values[clicked_item]);
                if cast(*s8, ptr).* & item == item {
                    cast(*s8, ptr).* &= ~item;
                } else {
                    cast(*s8, ptr).* |= item;
                }

            case 2;
                item := cast,no_check(s16, type.values[clicked_item]);
                if cast(*s16, ptr).* & item == item {
                    cast(*s16, ptr).* &= ~item;
                } else {
                    cast(*s16, ptr).* |= item;
                }

            case 4;
                item := cast,no_check(s32, type.values[clicked_item]);
                if cast(*s32, ptr).* & item == item {
                    cast(*s32, ptr).* &= ~item;
                } else {
                    cast(*s32, ptr).* |= item;
                }

            case 8;
                item := cast,no_check(s64, type.values[clicked_item]);
                if cast(*s64, ptr).* & item == item {
                    cast(*s64, ptr).* &= ~item;
                } else {
                    cast(*s64, ptr).* |= item;
                }
            }
        } else {
            if type.runtime_size == {
            case 1; cast(*s8, ptr).*  = xx,no_check type.values[clicked_item];
            case 2; cast(*s16, ptr).* = xx,no_check type.values[clicked_item];
            case 4; cast(*s32, ptr).* = xx,no_check type.values[clicked_item];
            case 8; cast(*s64, ptr).* = xx,no_check type.values[clicked_item];
            }
        }
    }

    return clicked_item >= 0, button, menu;
}

/**
 * @brief Combo box widget with string values.
 */
Combo :: inline (
    parent: *Node,
    selected: *int,
    items: []string,
    style: *ComboStyle = null,
    location := #caller_location
) -> modified: bool, button: *Node, menu: *Node {
    data: struct {
        selected: *int;
        items: []string;
    } = .{selected, items};

    GetItem :: (index: int, user_data: *void) -> string, selected: bool {
        using _ := cast(*type_of(data), user_data);

        return items[index], selected.* == index;
    }

    clicked_item, button, menu := Combo(parent, items[selected.*], items.count, GetItem, *data, style, location);
    if clicked_item >= 0 {
        selected.* = clicked_item;
    }

    return clicked_item >= 0, button, menu;
}

/**
 * @brief Combo box widget with callback.
 */
Combo :: (
    parent: *Node,
    preview_text: string,
    num_items: int,
    get_item: (index: int, user_data: *void) -> (string, selected: bool),
    user_data: *void = null,
    style: *ComboStyle = null,
    location := #caller_location
) -> clicked_item: int, button: *Node, menu: *Node {
    EnsureStyle(*style, "combo");

    clicked_item := -1;
    combo_menu, combo := ComboMenu(parent, preview_text, style, location);
    if combo_menu {
        for i: 0..num_items - 1 {
            item, is_selected := get_item(i, user_data);
            PushID(GetID(i));
            defer PopID();

            if MenuItem(combo_menu, item, selected=is_selected, style=*style.item) {
                clicked_item = i;
            }
        }
    }

    return clicked_item, combo, combo_menu;
}

/**
 * @brief Combo box widget with empty menu.
 */
ComboMenu :: (
    parent: *Node,
    preview_text: string,
    style: *ComboStyle = null,
    location := #caller_location
) -> menu: *Node, button: *Node {
    EnsureStyle(*style, "combo");

    popup_root := GetPopupRoot(parent.window);
    prev_frame_menu := FindPrevFrameNode(popup_root, GetID(location));
    menu_data := ifx prev_frame_menu then GetUserData(prev_frame_menu, MenuData);
    combo_id := GetID(GetID(location), popup_root.id);

    combo := GetNode(parent, location);
    {
        SetSize(combo, SizeFill(), SizeFit());
        SetLayout(combo, .LeftToRight);
        SetChildAlign(combo, 0.5, 0.5);

        button := ButtonBehavior(combo);
        if button.released || (combo.state_flags & .ActiveLastFrame) {
            combo.state_flags |= .Active;
        }

        should_deactivate := IsKeyPressed(.Escape);
        should_deactivate |= menu_data != null && menu_data.wants_close;

        if prev_frame_menu && (combo.state_flags & .ActiveLastFrame) && !(combo.state_flags & .Focused) && IsAnyMouseButtonPressed() {
            is_in_menu := IsInTree(context.omg.mouse_hovered_node, prev_frame_menu);

            if menu_data && !is_in_menu {
                for menu_data.submenus {
                    if IsInTree(context.omg.mouse_hovered_node, it) {
                        is_in_menu = true;
                        break;
                    }
                }
            }

            should_deactivate = !is_in_menu;
        }

        if should_deactivate {
            combo.state_flags &= ~.Active;
        }

        state := GetState(combo);
        Apply(combo, style.button.states[state].background);
        if HasCursorControl(combo) {
            SetCursor(style.button.states[state].cursor);
        }

        text_node := GetNode(combo, "text");
        SetSize(text_node, SizeFill(), SizeFit());
        SetText(text_node, preview_text);

        Apply(text_node, style.button.states[state].text);

        if #complete style.arrow_style == {
        case .Arrow;
            Arrow(combo, SizePx(style.arrow_size.x), SizePx(style.arrow_size.y), .Down, style.button.states[state].text.text_color);
        case .Chevron;
            Chevron(combo, SizePx(style.arrow_size.x), SizePx(style.arrow_size.y), .Down, style.button.states[state].text.text_color);
        }
    }

    clicked_item := -1;

    menu: *Node;
    if combo.state_flags & .Active {
        menu = GetPopupNode(parent.window, location);
        assert(prev_frame_menu == null || menu == prev_frame_menu);
        {
            SetLayout(menu, .TopToBottom);
            SetSize(menu, SizePx(combo.size.x), SizeFit());

            BringForward(menu);

            menu_data = AddUserData(menu, MenuData);
            menu_data.parent_menu = null;
            menu.offset = .{combo.rect.x, combo.rect.w};
            array_reset_keeping_memory(*menu_data.submenus);

            Apply(menu, style.menu);

            ScrollViewBehavior(menu, .Y);
        }
    }

    return menu, combo;
}
