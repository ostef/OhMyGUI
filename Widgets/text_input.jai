TextInputEdit :: struct {
    Kind :: enum u8 {
        Insert;
        Delete;
        BatchBegin;
        BatchEnd;
    }

    cursor: s32;
    edit_buffer_offset: s32;
    length: s32;
    kind: Kind;
}

TextInputData :: struct {
    buffer: [..]u32;
    selection: s32;
    cursor: s32;
    cursor_blink_time: float;

    edit_history: [..]TextInputEdit;
    edit_buffer: [..]u32;
    edit_history_cursor := -1;

    Destroy :: (node: *Node, data: *void) {
        using _ := cast(*TextInputData, data);
        array_reset(*buffer);
        array_reset(*edit_buffer);
        array_reset(*edit_history);
    }

    Serialize :: (serializer: *Serializer, node: *Node, data: *void) {
        using _ := cast(*TextInputData, data);

        WriteString(serializer, "buffer", EncodeStringAsUtf8(buffer ,, temp));
        WriteInt(serializer, "selection", selection);
        WriteInt(serializer, "cursor", cursor);

        BeginArray(serializer, "edit_history");
        {
            for edit_history {
                BeginMap(serializer);
                defer EndMap(serializer);

                WriteInt(serializer, "cursor", it.cursor);
                WriteInt(serializer, "edit_buffer_offset", it.edit_buffer_offset);
                WriteInt(serializer, "length", it.length);
                WriteEnum(serializer, "kind", it.kind);
            }

            EndArray(serializer);
        }

        WriteString(serializer, "edit_buffer", EncodeStringAsUtf8(edit_buffer ,, temp));
        WriteInt(serializer, "edit_history_cursor", edit_history_cursor);
    }

    Deserialize :: (deserializer: *Deserializer, node: *Node, data: *void) -> bool {
        using input := cast(*TextInputData, data);

        ClearTextInputData(input);

        if !ReadString(deserializer, "buffer", *buffer) {
            return false;
        }
        if !ReadInt(deserializer, "selection", *selection) {
            return false;
        }
        if !ReadInt(deserializer, "cursor", *cursor) {
            return false;
        }

        if BeginArray(deserializer, "edit_history") {
            defer EndArray(deserializer);

            while !IsAtEndOfArray(deserializer) {
                if !BeginMap(deserializer) {
                    break;
                }

                defer EndMap(deserializer);

                edit: TextInputEdit;
                if !ReadInt(deserializer, "cursor", *edit.cursor) {
                    return false;
                }
                if !ReadInt(deserializer, "edit_buffer_offset", *edit.edit_buffer_offset) {
                    return false;
                }
                if !ReadInt(deserializer, "length", *edit.length) {
                    return false;
                }
                if !ReadEnum(deserializer, "kind", *edit.kind) {
                    return false;
                }

                array_add(*edit_history, edit);
            }
        }

        if !ReadString(deserializer, "edit_buffer", *edit_buffer) {
            return false;
        }
        if !ReadInt(deserializer, "edit_history_cursor", *edit_history_cursor) {
            return false;
        }

        return true;
    }
}

ClearTextInputData :: (data: *TextInputData) {
    data.selection = 0;
    data.cursor = 0;
    array_reset_keeping_memory(*data.edit_history);
    array_reset_keeping_memory(*data.edit_buffer);
    data.edit_history_cursor = -1;

    array_reset_keeping_memory(*data.buffer);
}

SetTextInputResult :: (node: *Node, str: string) {
    data := GetUserData(node, TextInputData);
    if !data {
        return;
    }

    ClearTextInputData(data);

    for MakeUtf8String(str) {
        array_add(*data.buffer, it);
    }
}

GetTextInputResultUtf32 :: (node: *Node) -> []u32 {
    data := GetUserData(node, TextInputData);
    if !data {
        return .[];
    }

    return array_copy(data.buffer);
}

GetTextInputResult :: (node: *Node) -> string {
    data := GetUserData(node, TextInputData);
    if !data {
        return "";
    }

    return EncodeStringAsUtf8(data.buffer);
}

PushEdit :: (input: *TextInputData, kind: TextInputEdit.Kind, cursor: s32, length: s32) -> *TextInputEdit {
    while input.edit_history.count > 0 && input.edit_history.count > input.edit_history_cursor {
        PopEdit(input);
    }

    edit := array_add(*input.edit_history);
    edit.kind = kind;
    edit.edit_buffer_offset = xx input.edit_buffer.count;
    edit.length = length;
    edit.cursor = cursor;

    input.edit_history_cursor = input.edit_history.count;

    return edit;
}

PushEdit :: (input: *TextInputData, kind: TextInputEdit.Kind) -> *TextInputEdit {
    return PushEdit(input, kind, 0, 0);
}

PushEdit :: (input: *TextInputData, kind: TextInputEdit.Kind, cursor: s32, text: $T) -> *TextInputEdit {
    edit := PushEdit(input, kind, cursor, xx text.count);
    for text {
        array_add(*input.edit_buffer, it);
    }

    // #if T == Utf8String {
    //     print("Edit % at %: '%'\n", kind, cursor, text.as_string);
    // } else #if T == []u32 || T == [..]u32 {
    //     print("Edit % at %: '%'\n", kind, cursor, EncodeStringAsUtf8(text ,, temp));
    // }

    return edit;
}

PopEdit :: (input: *TextInputData) {
    edit := *input.edit_history[input.edit_history.count - 1];
    input.edit_buffer.count = max(edit.edit_buffer_offset, 0);

    pop(*input.edit_history);

    input.edit_history_cursor = min(input.edit_history_cursor, input.edit_history.count);
}

GetEditText :: (input: *TextInputData, edit: TextInputEdit) -> []u32 {
    text: []u32;
    text.data = input.edit_buffer.data + clamp(edit.edit_buffer_offset, 0, xx input.edit_buffer.count);
    text.count = min(input.edit_buffer.count - edit.edit_buffer_offset, xx edit.length);

    return text;
}

Undo :: (input: *TextInputData) -> bool {
    if input.edit_history_cursor <= 0 || input.edit_history_cursor > input.edit_history.count {
        return false;
    }

    input.edit_history_cursor -= 1;
    edit := input.edit_history[input.edit_history_cursor];

    if #complete edit.kind == {
    case .Insert;
        SetCursor(input, edit.cursor);

        for i: 0..edit.length - 1 {
            if !Delete(input, push_edit=false) {
                break;
            }
        }

    case .Delete;
        SetCursor(input, edit.cursor);
        Insert(input, GetEditText(input, edit), push_edit=false);

    case .BatchEnd;
        while input.edit_history_cursor > 0 {
            edit := input.edit_history[input.edit_history_cursor - 1];

            Undo(input);

            if edit.kind == .BatchBegin {
                break;
            }
        }

    case .BatchBegin;
    }

    return true;
}

Redo :: (input: *TextInputData) -> bool {
    if input.edit_history_cursor < 0 || input.edit_history_cursor >= input.edit_history.count {
        return false;
    }

    edit := input.edit_history[input.edit_history_cursor];
    input.edit_history_cursor += 1;

    if #complete edit.kind == {
    case .Insert;
        SetCursor(input, edit.cursor);
        Insert(input, GetEditText(input, edit), push_edit=false);

    case .Delete;
        SetCursor(input, edit.cursor);

        for i: 0..edit.length - 1 {
            if !Delete(input, push_edit=false) {
                break;
            }
        }

    case .BatchBegin;
        while input.edit_history_cursor < input.edit_history.count {
            edit := input.edit_history[input.edit_history_cursor];

            Redo(input);

            if edit.kind == .BatchEnd {
                break;
            }
        }

    case .BatchEnd;
    }

    return true;
}

Activate :: (input: *TextInputData) {
    input.cursor_blink_time = 0;
    input.cursor = xx input.buffer.count;
    input.selection = 0;
}

SelectAll :: (input: *TextInputData) {
    input.cursor_blink_time = 0;
    input.cursor = xx input.buffer.count;
    input.selection = -input.cursor;
}

Insert :: (input: *TextInputData, str: $T, push_edit := true) {
    input.cursor_blink_time = 0;

    pushed_batch := false;
    if input.selection != 0 {
        if push_edit {
            PushEdit(input, .BatchBegin);
            pushed_batch = true;
        }

        Delete(input, push_edit);
    }

    cursor := input.cursor;

    for str {
        if it == #char "\n" {
            array_insert_at(*input.buffer, #char " ", input.cursor);
        } else {
            array_insert_at(*input.buffer, it, input.cursor);
        }
        input.cursor += 1;
    }

    if push_edit {
        PushEdit(input, .Insert, cursor, str);

        if pushed_batch {
            PushEdit(input, .BatchEnd);
        }
    }
}

BackspaceWord :: (input: *TextInputData) -> bool {
    input.cursor_blink_time = 0;

    if input.selection != 0 {
        return Delete(input);
    }

    if !MoveCursorLeftByWord(input, true) {
        return false;
    }

    return Delete(input);
}

Backspace :: (input: *TextInputData) -> bool {
    if input.selection != 0 {
        return Delete(input);
    }

    if !MoveCursorLeft(input) {
        return false;
    }

    return Delete(input);
}

Delete :: (input: *TextInputData, push_edit := true) -> bool {
    if input.selection != 0 {
        if push_edit {
            start := min(input.cursor, input.cursor + input.selection);
            end := max(input.cursor, input.cursor + input.selection);
            text: []u32 = .{data=input.buffer.data + start, count=end - start};
            PushEdit(input, .Delete, start, text);
        }

        while input.selection > 0 {
            input.selection -= 1;
            array_ordered_remove_by_index(*input.buffer, input.cursor);
        }
        while input.selection < 0 {
            input.selection += 1;
            input.cursor -= 1;
            array_ordered_remove_by_index(*input.buffer, input.cursor);
        }

        return true;
    }

    if input.cursor == input.buffer.count {
        return false;
    }

    if push_edit {
        PushEdit(input, .Delete, input.cursor, ([]u32).{count=1, data=input.buffer.data + input.cursor});
    }

    array_ordered_remove_by_index(*input.buffer, input.cursor);

    return true;
}

DeleteWord :: (input: *TextInputData) -> bool {
    input.cursor_blink_time = 0;

    if input.selection != 0 {
        return Delete(input);
    }

    if !MoveCursorRightByWord(input, true) {
        return false;
    }

    return Delete(input);
}

MoveCursorLeftByWord :: (input: *TextInputData, select := false) -> bool {
    input.cursor_blink_time = 0;

    if !MoveCursorLeft(input, select) {
        return false;
    }

    start_char := input.buffer[input.cursor];
    while input.cursor > 0 && IsAlpha(start_char) == IsAlpha(input.buffer[input.cursor - 1]) {
        MoveCursorLeft(input, select);
    }

    return true;
}

MoveCursorRightByWord :: (input: *TextInputData, select := false) -> bool {
    input.cursor_blink_time = 0;

    start_char := ifx input.cursor < input.buffer.count then input.buffer[input.cursor];
    if !MoveCursorRight(input, select) {
        return false;
    }

    while input.cursor < input.buffer.count && IsAlpha(start_char) == IsAlpha(input.buffer[input.cursor]) {
        MoveCursorRight(input, select);
    }

    return true;
}

MoveCursorLeft :: (input: *TextInputData, select := false) -> bool {
    input.cursor_blink_time = 0;

    if !select {
        defer input.selection = 0;

        if input.selection != 0 {
            return false;
        }
    }

    if input.cursor == 0 {
        return false;
    }

    if select {
        input.selection += 1;
    }

    input.cursor -= 1;
    return true;
}

MoveCursorRight :: (input: *TextInputData, select := false) -> bool {
    input.cursor_blink_time = 0;

    if !select {
        defer input.selection = 0;

        if input.selection != 0 {
            return false;
        }
    }

    if input.cursor == input.buffer.count {
        return false;
    }

    if select {
        input.selection -= 1;
    }

    input.cursor += 1;
    return true;
}

SetCursor :: (input: *TextInputData, cursor: s32, select := false) {
    input.cursor_blink_time = 0;

    selection_end := input.cursor + input.selection;

    input.cursor = clamp(cursor, 0, xx input.buffer.count);

    if select {
        input.selection = selection_end - input.cursor;
    } else {
        input.selection = 0;
    }
}

/**
 * @brief Perform text input interaction logic for a Node.
 *
 * Perform text input interaction logic for a Node. Mouse selection is not handled.
 *
 * @see TextInputMouseSelectionBehavior
 */
TextInputBehavior :: (node: *Node, activate_on: enum { Press; Release; } = .Press, no_submit_on_click_away := false) -> *TextInputData, submitted: bool, ButtonResult {
    input, is_new := AddUserData(node, TextInputData, recycle=true);
    if is_new {
        input.buffer.allocator = context.omg.general_purpose_allocator;
    }

    submitted := node.state_flags & .ActiveLastFrame && IsKeyPressed(.Return);
    should_deactivate := !(node.state_flags & .Focused) && IsMouseButtonPressed(.Left);
    if !no_submit_on_click_away {
        submitted |= should_deactivate;
    }
    should_deactivate |= IsKeyPressed(.Escape);
    should_deactivate |= submitted;

    button_result := ButtonBehavior(node);
    should_activate := ifx activate_on == .Press then button_result.pressed else button_result.released;
    if !should_deactivate && (should_activate || node.state_flags & .ActiveLastFrame) {
        node.state_flags |= .Active;
    }

    if node.state_flags & .Active {
        if node.state_flags & .ActiveLastFrame {
            input.cursor_blink_time += context.omg.delta_time;
        } else {
            Activate(input);
        }

        if context.omg.input.text.count > 0 {
            Insert(input, context.omg.input.text);
        }

        if IsKeyPressed(.Backspace) {
            if GetModState() & .Ctrl {
                BackspaceWord(input);
            } else {
                Backspace(input);
            }
        }

        if IsKeyPressed(.Delete) {
            if GetModState() & .Ctrl {
                DeleteWord(input);
            } else {
                Delete(input);
            }
        }

        if IsKeyPressed(.Left) && !(GetModState() & .Alt) {
            select := GetModState() & .Shift != 0;
            if GetModState() & .Ctrl {
                MoveCursorLeftByWord(input, select);
            } else {
                MoveCursorLeft(input, select);
            }
        }

        if IsKeyPressed(.Right) && !(GetModState() & .Alt) {
            select := GetModState() & .Shift != 0;
            if GetModState() & .Ctrl {
                MoveCursorRightByWord(input, select);
            } else {
                MoveCursorRight(input, select);
            }
        }

        if IsKeyPressed(.Z) && GetModState() == .Ctrl {
            Undo(input);
        }
        if IsKeyPressed(.Z) && GetModState() == (.Shift | .Ctrl) {
            Redo(input);
        }

        if IsKeyPressed(.A) && GetModState() == .Ctrl {
            SelectAll(input);
        }

        if IsKeyPressed(.Home) && !(GetModState() & (.Ctrl | .Alt)) {
            SetCursor(input, 0, GetModState() & .Shift != 0);
        }

        if IsKeyPressed(.End) && !(GetModState() & (.Ctrl | .Alt)) {
            SetCursor(input, xx input.buffer.count, GetModState() & .Shift != 0);
        }

        if input.selection != 0 && (IsKeyPressed(.C) || IsKeyPressed(.X)) && GetModState() == .Ctrl {
            cut := IsKeyPressed(.X);

            start := min(input.cursor, input.cursor + input.selection);
            end   := max(input.cursor, input.cursor + input.selection);

            utf32: []u32;
            utf32.data = input.buffer.data + start;
            utf32.count = end - start;

            text := EncodeStringAsUtf8(utf32 ,, temp);
            SetClipboardText(text);

            if cut {
                Delete(input);
            }
        }

        if IsKeyPressed(.V) && GetModState() == .Ctrl && HasClipboardText() {
            text := GetClipboardText(,, temp);

            Insert(input, MakeUtf8String(text));
        }
    }

    return input, submitted, button_result;
}

/**
 * @brief Perform text input mouse selection interaction logic for a Node.
 *
 * Perform text input mouse selection interaction logic for a Node and TextInputData.
 *
 * @see TextInputBehavior
 */
TextInputMouseSelectionBehavior :: (node: *Node, text_node: *Node, input: *TextInputData, allow_select: bool) {
    container := text_node.parent;
    if node.state_flags & .Active {
        cursor_position: Vec2f;

        is_selecting := IsCapturingMouse(node);
        mouse := GetMousePosition(node.window);

        if is_selecting && mouse.x < text_node.rect.x {
            SetCursor(input, 0, allow_select);
        }

        iter := IterText(text_node);
        for iter {
            glyph_rect: Vec4f;
            glyph_rect.xy = text_node.rect.xy + iter.pen - Vec2f.{0, iter.font.ascent * iter.font_size};
            glyph_rect.zw = glyph_rect.xy + Vec2f.{it.hori_advance, iter.font.ascent + iter.font.descent} * iter.font_size;

            if is_selecting {
                if mouse.x >= glyph_rect.x && mouse.x < (glyph_rect.x + glyph_rect.z) * 0.5 {
                    SetCursor(input, xx it_index, allow_select);
                } else if mouse.x >= (glyph_rect.x + glyph_rect.z) * 0.5 && mouse.x < glyph_rect.z {
                    SetCursor(input, xx (it_index + 1), allow_select);
                }
            }

            if it_index == input.cursor {
                cursor_position = .{iter.pen.x, iter.pen.y - iter.font.ascent * iter.font_size};
            }
        }

        if is_selecting && mouse.x >= text_node.rect.x + iter.pen.x {
            SetCursor(input, xx input.buffer.count, allow_select);
        }

        if input.cursor == input.buffer.count {
            cursor_position = .{iter.pen.x, iter.pen.y - iter.font.ascent * iter.font_size};
        }

        if text_node.rect.x + cursor_position.x < container.rect.x + container.padding.x {
            container.scroll.x = ceil(-cursor_position.x);
        }

        if text_node.rect.x + cursor_position.x >= container.rect.z - container.padding.z {
            container.scroll.x = floor(-cursor_position.x + container.size.x - container.padding.x - container.padding.z - 1);
        }

        container.scroll.x = clamp(container.scroll.x, -text_node.size.x, 0);
    } else if node.state_flags & .ActiveLastFrame {
        container.scroll.x = 0;
    }
}

TextInputStateStyle :: struct {
    background: BoxStyle;
    text: TextStyle;
    preview: TextStyle;
    prefix: TextStyle;
    suffix: TextStyle;
    cursor: PlatformCursorHandle;
}

TextInputStyle :: struct {
    using _: StateStyle(TextInputStateStyle);
    cursor: BoxStyle;
    selection: BoxStyle;
    password_codepoint: u32 = #char "*";
}

SetColors :: (using style: *TextInputStyle, base_background_color: RGBA8, accent_color: RGBA8) {
    SetColors(style, base_background_color, accent_color, ChooseTextColor(base_background_color));
}

SetColors :: (using style: *TextInputStyle, base_background_color: RGBA8, accent_color: RGBA8, text_color: RGBA8) {
    normal.text.text_color = text_color;
    focused.text.text_color = text_color;
    hot.text.text_color = text_color;
    active.text.text_color = text_color;
    disabled.text.text_color = SetAlpha(text_color, 0.5);

    normal.preview.text_color = SetAlpha(text_color, 0.5);
    focused.preview.text_color = SetAlpha(text_color, 0.5);
    hot.preview.text_color = SetAlpha(text_color, 0.5);
    active.preview.text_color = SetAlpha(text_color, 0.5);
    disabled.preview.text_color = SetAlpha(text_color, 0.5);

    normal.prefix.text_color = SetAlpha(text_color, 0.5);
    focused.prefix.text_color = SetAlpha(text_color, 0.5);
    hot.prefix.text_color = SetAlpha(text_color, 0.5);
    active.prefix.text_color = SetAlpha(text_color, 0.5);
    disabled.prefix.text_color = SetAlpha(text_color, 0.5);

    normal.suffix.text_color = SetAlpha(text_color, 0.5);
    focused.suffix.text_color = SetAlpha(text_color, 0.5);
    hot.suffix.text_color = SetAlpha(text_color, 0.5);
    active.suffix.text_color = SetAlpha(text_color, 0.5);
    disabled.suffix.text_color = SetAlpha(text_color, 0.5);

    SetColors(*cursor.fill_colors, text_color);
    SetColors(*selection.fill_colors, accent_color);

    SetColors(*normal.background.fill_colors, base_background_color);
    SetColors(*focused.background.fill_colors, Whiten(base_background_color, 0.05));
    SetColors(*hot.background.fill_colors, Darken(base_background_color, 0.05));
    SetColors(*active.background.fill_colors, Whiten(base_background_color, 0.1));
    SetColors(*disabled.background.fill_colors, Darken(base_background_color, 0.1));

    SetColors(*active.background.border_colors, accent_color);
}

/**
 * @brief Draw the text for a text input.
 *
 * Draw the text for a text input with selection and cursor.
 */
DrawTextInputText :: (draw_list: *DrawList, node: *Node) -> bool {
    if IsClipped(draw_list, node.rect) {
        return false;
    }

    font := GetFont(node.font_id);
    if !font || (node.text_color & 0xff) == 0 {
        return true;
    }

    input_node := node.parent;
    input := GetUserData(input_node, TextInputData);
    if !input && node.parent.parent {
        input_node = node.parent.parent;
        input = GetUserData(input_node, TextInputData);
    }

    if !input {
        DrawText(
            draw_list,
            font,
            node.rect.xy,
            xx node.text_size,
            node.text,
            node.text_color
        );

        return true;
    }

    style := GetUserData(input_node, TextInputStyle);

    cursor_position := node.rect.xy;
    selection_position := node.rect.xy;
    iter := IterText(node);
    for iter {
        if it_index == input.cursor {
            cursor_position += Vec2f.{iter.pen.x, iter.pen.y - iter.font.ascent * iter.font_size};
        }
        if it_index == input.cursor + input.selection {
            selection_position += Vec2f.{iter.pen.x, iter.pen.y - iter.font.ascent * iter.font_size};
        }
    }
    if input.cursor == input.buffer.count {
        cursor_position += Vec2f.{iter.pen.x, iter.pen.y - iter.font.ascent * iter.font_size};
    }
    if input.cursor + input.selection == input.buffer.count {
        selection_position += Vec2f.{iter.pen.x, iter.pen.y - iter.font.ascent * iter.font_size};
    }

    cursor_position.x = ceil(cursor_position.x);
    cursor_position.y = ceil(cursor_position.y);

    // We used to push the box drawing before rendering the text so we don't
    // iterate twice, but with the new vertex renderer we can't do that :/
    if input_node.state_flags & .Active && input.selection != 0 {
        selection_size := Vec2f.{abs(cursor_position.x - selection_position.x), node.rect.w - node.rect.y};
        selection_size.x = ceil(selection_size.x);
        selection_size.y = ceil(selection_size.y);

        selection_position = min(cursor_position, selection_position);
        selection_position.x = floor(selection_position.x);
        selection_position.y = floor(selection_position.y);

        DrawBox(draw_list, .{
            bounds=.{xy=selection_position, zw=selection_position + selection_size},
            corner_radiuses=style.selection.corner_radiuses,
            fill_colors=style.selection.fill_colors,
            border_colors=style.selection.border_colors,
            border_size=style.selection.border_size,
            border_inset=style.selection.border_inset,
            outer_shadow_color=style.selection.outer_shadow_color,
            outer_shadow_offset=style.selection.outer_shadow_offset,
            outer_shadow_size=style.selection.outer_shadow_size,
            inner_shadow_color=style.selection.inner_shadow_color,
            inner_shadow_size=style.selection.inner_shadow_size,
        });
    }

    prev_texture := SetTexture(draw_list, font.texture, has_white_px=true);

    sdf_range := font.sdf_range * node.text_size;

    iter = IterText(node);
    for iter {
        glyph_position := node.rect.xy + iter.pen + it.hori_bearing * iter.font_size;
        glyph_position += it.size * iter.font_size * 0.5;

        bounds := Vec4f.{
            xy=glyph_position - it.texture_size * iter.font_size * 0.5,
            zw=glyph_position + it.texture_size * iter.font_size * 0.5,
        };

        DrawSDFGlyph(draw_list, bounds, node.text_color, it.uv_rect, sdf_range);
    }

    SetTexture(draw_list, prev_texture);

    // Draw cursor
    if input_node.state_flags & .Active && (fmod_cycling(input.cursor_blink_time, 1) < 0.5 || input.cursor_blink_time > 5) {
        start := cursor_position;
        start.x += 0.5;

        end := cursor_position + Vec2f.{0, node.size.y};
        end.x += 0.5;

        DrawLine(draw_list, start, end, 1, node.text_color);
    }

    return true;
}

TextInputFlags :: enum_flags {
    Password;
    NoSubmitOnClickAway;
}

ParseIntInput :: (str: string, $T: Type) -> bool, T {
    _s := str;
    base := 10;
    if begins_with(_s, "0x") {
        advance(*_s, 2);
        base = 16;
    }

    value, ok, remainder := string_to_int(_s, base, T);

    return ok && remainder.count == 0, value;
}

NumberInputFlags :: enum_flags {
    NoDragging;
    NoSubmitOnClickAway;
}

/**
 * @brief Float text input widget.
 */
FloatInputPercent :: (
    parent: *Node,
    value: *$T/.[float32, float64],
    min: T = 0, max: T = 1, step: T = 0.01,
    trailing_digits := 1,
    prefix := "", suffix := "",
    flags: NumberInputFlags = 0,
    style: *TextInputStyle = null,
    location := #caller_location
) -> submitted: bool, *Node {
    user: struct {
        trailing_digits: int;
    } = .{trailing_digits};

    FromString :: (str: string, node: *Node, user_data: *void) -> bool, T {
        using _ := cast(*type_of(user), user_data);

        v, ok, remainder := string_to_float64(str);
        return ok && remainder.count == 0, cast(T, v) / 100;
    }

    ToString :: (value: T, node: *Node, user_data: *void) -> string {
        using _ := cast(*type_of(user), user_data);
        return trim(tprint("%", FormatFloat.{value=value * 100, trailing_width=trailing_digits}));
    }

    submitted, node := NumberInput(parent, value, min, max, step, prefix, suffix, flags, *user, FromString, ToString, style=style, location=location);

    return submitted, node;
}

/**
 * @brief Float text input widget.
 */
FloatInput :: (
    parent: *Node,
    value: *$T/.[float32, float64],
    min: T, max: T, step: T,
    trailing_digits := 3,
    prefix := "", suffix := "",
    flags: NumberInputFlags = 0,
    style: *TextInputStyle = null,
    location := #caller_location
) -> submitted: bool, *Node {
    user: struct {
        trailing_digits: int;
    } = .{trailing_digits};

    FromString :: (str: string, node: *Node, user_data: *void) -> bool, T {
        using _ := cast(*type_of(user), user_data);

        v, ok, remainder := string_to_float64(str);
        return ok && remainder.count == 0, xx v;
    }

    ToString :: (value: T, node: *Node, user_data: *void) -> string {
        using _ := cast(*type_of(user), user_data);
        return trim(tprint("%", FormatFloat.{value=value, trailing_width=trailing_digits}));
    }

    submitted, node := NumberInput(parent, value, min, max, step, prefix, suffix, flags, *user, FromString, ToString, style=style, location=location);

    return submitted, node;
}

/**
 * @brief Integer text input widget.
 */
IntInput :: (
    parent: *Node,
    value: *$T/.[u8,s8,u16,s16,u32,s32,u64,s64],
    min: T, max: T, step: T = 1,
    base := 10,
    min_digits := 1,
    prefix := "", suffix := "",
    flags: NumberInputFlags = 0,
    style: *TextInputStyle = null,
    location := #caller_location
) -> submitted: bool, *Node {
    user: struct {
        base: int;
        min_digits: int;
    } = .{base, min_digits};

    FromString :: (str: string, node: *Node, user_data: *void) -> bool, T {
        using _ := cast(*type_of(user), user_data);
        v, ok, remainder := string_to_int(str, base=base, T=T);
        return ok && remainder.count == 0, v;
    }

    ToString :: (value: T, node: *Node, user_data: *void) -> string {
        using _ := cast(*type_of(user), user_data);
        return tprint("%", FormatInt.{value=value, base=base, minimum_digits=min_digits});
    }

    submitted, node := NumberInput(parent, value, min, max, step, prefix, suffix, flags, *user, FromString, ToString, style=style, location=location);

    return submitted, node;
}

/**
 * @brief Number text input widget.
 */
NumberInput :: (
    parent: *Node,
    value: *$T/.[u8,s8,u16,s16,u32,s32,u64,s64,float32,float64],
    min: T, max: T, step: T,
    prefix := "", suffix := "",
    flags: NumberInputFlags = 0,
    user_data := null,
    from_string: (str: string, node: *Node, user_data: *void) -> (bool, T) = null,
    to_string: (value: T, node: *Node, user_data: *void) -> string = null,
    style: *TextInputStyle = null,
    location := #caller_location
) -> modified: bool, *Node {
    EnsureStyle(*style, "text_input");

    modified: bool;
    submitted: bool;

    real_min := Min(min, max);
    real_max := Max(min, max);

    allow_dragging := (flags & .NoDragging) == 0;

    text_node: *Node;
    node := GetNode(parent, location=location);
    {
        SetSize(node, SizeFill(), SizeFit());
        SetChildAlign(node, 0, 0.5);

        SetUserData(node, style.*);

        drag_button := ifx allow_dragging && !(node.state_flags & .ActiveLastFrame) then ButtonBehavior(node);
        if drag_button.pressed {
            context.omg.mouse_captured_node_value = .{x=cast(float, value.*)}; // @Todo: loss of precision
        }

        disable_text_input: bool;
        if drag_button.down {
            mouse := GetMousePosition().x;
            delta := mouse - context.omg.mouse_captured_at.x;
            delta = ifx delta < 0 then Min(delta + 4, 0) else Max(delta - 4, 0); // Apply a threshold of 4 pixels
            disable_text_input = abs(delta) >= 1;

            prev_value := value.*;

            value.* = xx clamp(context.omg.mouse_captured_node_value.x + delta * step * 0.1, xx real_min, xx real_max);
            if GetModState() != .Shift {
                value.* = xx clamp(Snap(cast(float, value.*), xx step), xx real_min, xx real_max);
            }

            modified |= value.* != prev_value;
        }

        input, is_new := AddUserData(node, TextInputData, recycle=true);
        if is_new {
            input.buffer.allocator = context.omg.general_purpose_allocator;
        }

        input_button: ButtonResult;
        if !disable_text_input {
            input, submitted, input_button = TextInputBehavior(node, ifx allow_dragging then .Release else .Press, no_submit_on_click_away=(flags & .NoSubmitOnClickAway) != 0);
        }

        is_dragging := (node.state_flags & .Hot) != 0 && (node.state_flags & .Active) == 0;

        state := GetState(node);

        if prefix {
            Text(node, "%", prefix, style=*style.states[state].prefix);
        }

        text_container := GetNode(node);
        SetSize(text_container, SizeFill(), SizeFit());

        if suffix {
            Text(node, "%", suffix, style=*style.states[state].suffix);
        }

        text_node = GetNode(text_container);

        {
            SetDraw(text_node, DrawTextInputText);

            Apply(node, style.states[state].background);
            Apply(text_node, style.states[state].text);

            if HasCursorControl(node) {
                if allow_dragging && (is_dragging || GetState(node) == .Focused) {
                    SetCursor(GetSystemCursor(.ResizeHorizontal));
                } else {
                    SetCursor(style.states[state].cursor);
                }
            }

            text := EncodeStringAsUtf8(input.buffer ,, temp);
            SetText(text_node, text);

            if !disable_text_input {
                activated_this_frame := (node.state_flags & .Active) != 0 && (node.state_flags & .ActiveLastFrame) == 0;
                TextInputMouseSelectionBehavior(node, text_node, input, !input_button.pressed && !activated_this_frame);
            }
        }
    }

    if submitted {
        str := GetTextInputResult(node);

        #if T == float32 {
            f := ifx from_string then from_string
                else (str: string, node: *Node, user_data: *void) -> (bool, T) {
                    v, ok, remainder := string_to_float(str);
                    return ok && remainder.count == 0, v;
                };

            ok, result := f(str, node, user_data);
            if ok {
                value.* = result;
            }
        } else #if T == float64 {
            f := ifx from_string then from_string
                else (str: string, node: *Node, user_data: *void) -> (bool, T) {
                    v, ok, remainder := string_to_float64(str);
                    return ok && remainder.count == 0, v;
                };

            ok, result := f(str, node, user_data);
            if ok {
                value.* = result;
            }
        } else {
            f := ifx from_string then from_string
                else (str: string, node: *Node, user_data: *void) -> (bool, T) {
                    v, ok, remainder := string_to_int(str, T=T);
                    return ok && remainder.count == 0, v;
                };

            ok, result := f(str, node, user_data);
            if ok {
                value.* = result;
            }
        }

        value.* = clamp(value.*, min, max);
    } else if !(node.state_flags & .Active) {
        str := ifx to_string then to_string(value.*, node, user_data) else trim(tprint("%", value.*));
        SetTextInputResult(node, str);
        SetText(text_node, str);
    }

    return modified | submitted, node;
}

/**
 * @brief Single line text input widget.
 */
TextInput :: (parent: *Node, preview := "", prefix := "", suffix := "", flags: TextInputFlags = 0, style: *TextInputStyle = null, location := #caller_location) -> submitted: bool, *Node, input_button: ButtonResult {
    EnsureStyle(*style, "text_input");

    node := GetNode(parent, location=location);
    {
        SetSize(node, SizeFill(), SizeFit());
        SetChildAlign(node, 0, 0.5);

        SetUserData(node, style.*);

        input, submitted, input_button := TextInputBehavior(node, .Press, no_submit_on_click_away=(flags & .NoSubmitOnClickAway) != 0);

        state := GetState(node);

        if prefix {
            Text(node, "%", prefix, style=*style.states[state].prefix);
        }

        text_container := GetNode(node);
        SetSize(text_container, SizeFill(), SizeFit());

        if suffix {
            Text(node, "%", suffix, style=*style.states[state].suffix);
        }

        text_node := GetNode(text_container);

        {
            SetDraw(text_node, DrawTextInputText);

            Apply(node, style.states[state].background);
            Apply(text_node, style.states[state].text);

            if HasCursorControl(node) {
                SetCursor(style.states[state].cursor);
            }

            if input.buffer.count == 0 && !(node.state_flags & .Active) && preview {
                Apply(text_node, style.states[state].preview);
                SetText(text_node, preview);
            } else if flags & .Password {
                password_codepoint: u32 = style.password_codepoint;
                password_glyph := GetGlyph(GetFont(text_node.font_id), password_codepoint);
                if !password_glyph {
                    password_codepoint = #char "*";
                }

                encoding_size := GetUtf8EncodingSize(password_codepoint);
                text := alloc_string(input.buffer.count * encoding_size ,, temp);
                byte_offset := 0;
                for i: 0..input.buffer.count - 1 {
                    size := EncodeCharacterAsUtf8(password_codepoint, xx text, byte_offset);
                    byte_offset += size;
                }

                SetText(text_node, text);
            } else {
                text := EncodeStringAsUtf8(input.buffer ,, temp);
                SetText(text_node, text);
            }

            activated_this_frame := (node.state_flags & .Active) != 0 && (node.state_flags & .ActiveLastFrame) == 0;
            TextInputMouseSelectionBehavior(node, text_node, input, !input_button.pressed && !activated_this_frame);
        }

        return submitted, node, input_button;
    }
}
