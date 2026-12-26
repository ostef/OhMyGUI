Serializer :: struct {
    #as builder: String_Builder;
    indentation: int;
}

#scope_file

AppendIndentation :: (using serializer: *Serializer) {
    for i: 0..indentation - 1 {
        append(serializer, "  ");
    }
}

AppendStringLiteral :: inline (builder: *String_Builder, str: string, quote: u8 = #char "\"") {
    append(builder, quote);

    for i: 0..str.count - 1 #no_abc {
        if str[i] == quote {
            append(builder, #char "\\");
            append(builder, quote);
        } else  if str[i] == {
        case #char "\\"; append(builder, "\\\\");
        case #char "\t"; append(builder, "\\t");
        case #char "\r"; append(builder, "\\r");
        case #char "\n"; append(builder, "\\n");
        case;            append(builder, str[i]);
        }
    }

    append(builder, quote);
}

#scope_export

BeginMap :: (using serializer: *Serializer, name := "") {
    AppendIndentation(serializer);
    if name {
        print_to_builder(serializer, "%=", name);
    }
    append(serializer, "{\n");
    indentation += 1;
}

EndMap :: (using serializer: *Serializer) {
    indentation -= 1;
    AppendIndentation(serializer);
    append(serializer, "},\n");
}

BeginArray :: (using serializer: *Serializer, name := "") {
    AppendIndentation(serializer);
    if name {
        print_to_builder(serializer, "%=", name);
    }
    append(serializer, "[\n");
    indentation += 1;
}

EndArray :: (using serializer: *Serializer) {
    indentation -= 1;
    AppendIndentation(serializer);
    append(serializer, "],\n");
}

WriteInt :: (serializer: *Serializer, value: $T/.[s8,s16,s32,s64,u8,u16,u32,u64]) {
    WriteInt(serializer, "", value);
}

WriteInt :: (serializer: *Serializer, name: string, value: $T/.[s8,s16,s32,s64,u8,u16,u32,u64]) {
    AppendIndentation(serializer);
    if name {
        print_to_builder(serializer, "%=", name);
    }
    print_to_builder(serializer, "%,\n", value);
}

WriteFloat :: (serializer: *Serializer, value: $T/.[float32,float64]) {
    WriteFloat(serializer, "", value);
}

WriteFloat :: (serializer: *Serializer, name: string, value: $T/.[float32,float64]) {
    AppendIndentation(serializer);
    if name {
        print_to_builder(serializer, "%=", name);
    }
    print_to_builder(serializer, "%,\n", value);
}

WriteBool :: (serializer: *Serializer, value: bool) {
    WriteBool(serializer, "", value);
}

WriteBool :: (serializer: *Serializer, name: string, value: bool) {
    AppendIndentation(serializer);
    if name {
        print_to_builder(serializer, "%=", name);
    }
    print_to_builder(serializer, "%,\n", value);
}

WriteString :: (serializer: *Serializer, value: string) {
    WriteString(serializer, "", value);
}

WriteString :: (serializer: *Serializer, name: string, value: string) {
    AppendIndentation(serializer);
    if name {
        print_to_builder(serializer, "%=", name);
    }
    AppendStringLiteral(serializer, value);
    append(serializer, ",\n");
}

WriteEnum :: (serializer: *Serializer, value: $T) #modify { return cast(*Type_Info, T).type == .ENUM; } {
    WriteEnum(serializer, "", value);
}

WriteEnum :: (serializer: *Serializer, name: string, value: $T) #modify { return cast(*Type_Info, T).type == .ENUM; } {
    AppendIndentation(serializer);
    if name {
        print_to_builder(serializer, "%=", name);
    }

    if type_info(T).enum_type_flags & .FLAGS != 0 {
        print_to_builder(serializer, "0x%,\n", FormatInt.{value=Any.{type=type_info(T).internal_type, value_pointer=*value}, base=16});
    } else {
        index := -1;
        for type_info(T).values {
            if value == xx,no_check it {
                index = it_index;
                break;
            }
        }

        if index < 0 {
            append(serializer, "0,\n");
        } else {
            print_to_builder(serializer, "\"%\",\n", type_info(T).names[index]);
        }
    }
}

WriteVector :: (serializer: *Serializer, name: string, value: $T/.[Vec2f,Vec3f,Vec4f,Vec2b,Vec4b]) {
    AppendIndentation(serializer);
    if name {
        print_to_builder(serializer, "%=", name);
    }

    append(serializer, "[");
    for value.component {
        if it_index > 0 {
            print_to_builder(serializer, ", ");
        }

        print_to_builder(serializer, "%", it);
    }
    append(serializer, "],\n");
}

Deserializer :: struct {
    ValueKind :: enum u8 {
        Map;
        Array;
        Int;
        Float;
        Bool;
        String;
    }

    Value :: union kind: ValueKind {
        .Map ,, properties: [..]*Property; // @Todo: use a HashMap
        .Array ,, values: [..]Value;
        .Int ,, int_value: s64;
        .Float ,, float_value: float64;
        .Bool ,, bool_value: bool;
        .String ,, string_value: string;
    }

    Property :: struct {
        name: string;
        #as using value: Value;
    }

    pool: Pool;
    root_value: Value;
    value_stack: [..]struct { #as using value: *Value; cursor: int; };
}

InitDeserializer :: (using deserializer: *Deserializer) {
    set_allocators(*pool, context.allocator);
}

ResetDeserializer :: (using deserializer: *Deserializer) {
    array_reset(*value_stack);
    root_value = .{};

    release(*pool);
}

#scope_file

Token :: struct {
    kind: enum {
        Invalid;
        EOF;

        Equals;
        Comma;
        OpenCurly;
        CloseCurly;
        OpenSquare;
        CloseSquare;
        Identifier;
        StringLiteral;
        IntLiteral;
        FloatLiteral;
        True;
        False;
    };

    str: string;
}

Lexer :: struct {
    text: string;
    byte_offset: int;
    token: Token;
}

MatchAlphaNum :: (using lexer: *Lexer, str: string) -> bool {
    if byte_offset + str.count > text.count {
        return false;
    }

    for i: 0..str.count - 1 {
        if text[byte_offset + i] != str[i] {
            return false;
        }
    }

    if byte_offset + str.count == text.count || !is_alnum(text[byte_offset + str.count]) {
        byte_offset += str.count;
        return true;
    }

    return false;
}

IsHexDigit :: inline (c: u32) -> bool {
    return (c >= #char "a" && c <= #char "f") || (c >= #char "A" && c <= #char "F") || (c >= #char "0" && c <= #char "9");
}

NextToken :: (using lexer: *Lexer) -> Token {
    token = .{};

    while byte_offset < text.count && is_space(text[byte_offset]) {
        byte_offset += 1;
    }

    if byte_offset == text.count {
        token.kind = .EOF;
        return token;
    }

    start_offset := byte_offset;

    if MatchAlphaNum(lexer, "true") {
        token.kind = .True;
        token.str = .{data=text.data + start_offset, count=byte_offset - start_offset};
        return token;
    } else if MatchAlphaNum(lexer, "false") {
        token.kind = .False;
        token.str = .{data=text.data + start_offset, count=byte_offset - start_offset};
        return token;
    } else if is_alpha(text[byte_offset]) || text[byte_offset] == "_" {
        while byte_offset < text.count && is_alnum(text[byte_offset]) {
            byte_offset += 1;
        }

        token.kind = .Identifier;
        token.str = .{data=text.data + start_offset, count=byte_offset - start_offset};
        return token;
    } else if is_digit(text[byte_offset]) || text[byte_offset] == "-" {
        if text[byte_offset] == "-" {
            byte_offset += 1;

            if byte_offset == text.count || !is_digit(text[byte_offset]) {
                log_error("Expected a digit after '-'");
                return .{};
            }
        }

        if starts_with(advance(text, byte_offset), "0x") {
            // Hex integer
            byte_offset += 2;
            if byte_offset == text.count {
                log_error("Expected a digit after '0x'");
                return .{};
            }

            while byte_offset < text.count && IsHexDigit(text[byte_offset]) {
                byte_offset += 1;
            }

            token.kind = .IntLiteral;
            token.str = .{data=text.data + start_offset, count=byte_offset - start_offset};
            return token;
        } else {
            found_dot := false;
            found_e := false;

            while byte_offset < text.count {
                if !found_dot && !found_e && text[byte_offset] == "." {
                    found_dot = true;
                    byte_offset += 1;

                    if byte_offset == text.count || !is_digit(text[byte_offset]) {
                        log_error("Expected a digit after '.'");
                        return .{};
                    }
                } else if !found_e && text[byte_offset] == "e" {
                    found_e = true;
                    byte_offset += 1;

                    if byte_offset == text.count {
                        log_error("Expected a signed number for float literal exponent");
                        return .{};
                    }

                    if text[byte_offset] == "-" {
                        byte_offset += 1;
                    }

                    if byte_offset == text.count || !is_digit(text[byte_offset]) {
                        log_error("Expected a signed number for float literal exponent");
                        return .{};
                    }
                } else if is_digit(text[byte_offset]) {
                    byte_offset += 1;
                } else {
                    break;
                }
            }

            token.kind = ifx found_dot || found_e then .FloatLiteral else .IntLiteral;
            token.str = .{data=text.data + start_offset, count=byte_offset - start_offset};
            return token;
        }
    } else if text[byte_offset] == "\"" {
        byte_offset += 1;
        while byte_offset < text.count && text[byte_offset] != "\"" {
            // Escape sequence
            if text[byte_offset] == "\\" {
                byte_offset += 1;

                if byte_offset == text.count {
                    log_error("Unclosed string literal");
                    return .{};
                }
            }

            byte_offset += 1;
        }

        if byte_offset == text.count {
            log_error("Unclosed string literal");
            return .{};
        }

        byte_offset += 1;

        token.kind = .StringLiteral;
        token.str = .{data=text.data + start_offset, count=byte_offset - start_offset};
        return token;
    } else if text[byte_offset] == "=" {
        byte_offset += 1;
        token.kind = .Equals;
        token.str = .{data=text.data + start_offset, count=1};
        return token;
    } else if text[byte_offset] == "," {
        byte_offset += 1;
        token.kind = .Comma;
        token.str = .{data=text.data + start_offset, count=1};
        return token;
    } else if text[byte_offset] == "{" {
        byte_offset += 1;
        token.kind = .OpenCurly;
        token.str = .{data=text.data + start_offset, count=1};
        return token;
    } else if text[byte_offset] == "}" {
        byte_offset += 1;
        token.kind = .CloseCurly;
        token.str = .{data=text.data + start_offset, count=1};
        return token;
    } else if text[byte_offset] == "[" {
        byte_offset += 1;
        token.kind = .OpenSquare;
        token.str = .{data=text.data + start_offset, count=1};
        return token;
    } else if text[byte_offset] == "]" {
        byte_offset += 1;
        token.kind = .CloseSquare;
        token.str = .{data=text.data + start_offset, count=1};
        return token;
    }

    log_error("Unexpected symbol for token");

    return token;
}

ParseValue :: (lexer: *Lexer) -> bool, Deserializer.Value {
    tok := lexer.token;
    if tok.kind == {
    case .StringLiteral;
        buffer: [..]u8;
        array_reserve(*buffer, tok.str.count);

        next_is_escape: bool;
        for i: 1..tok.str.count - 2 {
            if next_is_escape {
                if tok.str[i] == {
                case "\\"; array_add(*buffer, #char "\\");
                case "'";  array_add(*buffer, #char "'");
                case "\""; array_add(*buffer, #char "\"");
                case "n";  array_add(*buffer, #char "\n");
                case "r";  array_add(*buffer, #char "\r");
                case "t";  array_add(*buffer, #char "\t");
                }

                next_is_escape = false;
            } else if tok.str[i] == "\\" {
                next_is_escape = true;
            } else {
                array_add(*buffer, tok.str[i]);
            }
        }

        return true, .{kind=.String, string_value=xx buffer};

    case .IntLiteral;
        base := ifx starts_with(tok.str, "0x") then 16 else 10;
        str := ifx starts_with(tok.str, "0x") then advance(tok.str, 2) else tok.str;

        value, ok, remainder := string_to_int(str, base);
        if !ok || remainder.count > 0 {
            return false, .{};
        }

        return true, .{kind=.Int, int_value=value};

    case .FloatLiteral;
        value, ok, remainder := string_to_float64(tok.str);
        if !ok || remainder.count > 0 {
            return false, .{};
        }

        return true, .{kind=.Float, float_value=value};

    case .True;
        return true, .{kind=.Bool, bool_value=true};

    case .False;
        return true, .{kind=.Bool, bool_value=false};

    case .OpenCurly;
        map: Deserializer.Value;
        map.kind = .Map;

        NextToken(lexer);
        while lexer.token.kind != .CloseCurly {
            prop := ParseProperty(lexer);
            if !prop {
                return false, .{};
            }

            array_add(*map.properties, prop);

            tok := NextToken(lexer);
            if tok.kind == .Comma {
                tok = NextToken(lexer);
            } else if tok.kind != .CloseCurly {
                return false, .{};
            }
        }

        return true, map;

    case .OpenSquare;
        array: Deserializer.Value;
        array.kind = .Array;

        NextToken(lexer);
        while lexer.token.kind != .CloseSquare {
            ok, value := ParseValue(lexer);
            if !ok {
                return false, .{};
            }

            array_add(*array.values, value);

            tok := NextToken(lexer);
            if tok.kind == .Comma {
                tok = NextToken(lexer);
            } else if tok.kind != .CloseSquare {
                return false, .{};
            }
        }

        return true, array;
    }

    log_error("Unexpected token % for value", tok.kind);

    return false, .{};
}

ParseProperty :: (lexer: *Lexer) -> *Deserializer.Property {
    tok := lexer.token;
    if tok.kind != .Identifier {
        log_error("Expected an identifier for property, got %", tok.kind);
        return null;
    }

    name := copy_string(tok.str);

    tok = NextToken(lexer);
    if tok.kind != .Equals {
        log_error("Expected '=' after identifier for property, got %", tok.kind);
        return null;
    }

    tok = NextToken(lexer);
    ok, value := ParseValue(lexer);
    if !ok {
        return null;
    }

    prop := New(Deserializer.Property);
    prop.name = name;
    prop.value = value;

    return prop;
}

#scope_export

ParseText :: (deserializer: *Deserializer, text: string) -> bool {
    push_allocator(Allocator.{pool_allocator_proc, *deserializer.pool});

    lexer := Lexer.{text=text};

    NextToken(*lexer);
    ok:, deserializer.root_value = ParseValue(*lexer);
    if !ok {
        return false;
    }

    array_add(*deserializer.value_stack, .{value=*deserializer.root_value});

    return true;
}

IsInMap :: inline (using deserializer: *Deserializer) -> bool {
    return value_stack.count > 0 && value_stack[value_stack.count - 1].kind == .Map;
}

IsInArray :: inline (using deserializer: *Deserializer) -> bool {
    return value_stack.count > 0 && value_stack[value_stack.count - 1].kind == .Array;
}

FindProperty :: (using deserializer: *Deserializer, name: string) -> *Deserializer.Property {
    if !IsInMap(deserializer) {
        return null;
    }

    map := value_stack[value_stack.count - 1];
    for map.properties {
        if it.name == name {
            return it;
        }
    }

    return null;
}

BeginMap :: (using deserializer: *Deserializer) -> bool {
    if !IsInArray(deserializer) {
        return false;
    }

    array := *value_stack[value_stack.count - 1];
    if array.cursor >= array.values.count {
        return false;
    }

    value := *array.values[array.cursor];
    if value.kind != .Map {
        return false;
    }

    array.cursor += 1;
    array_add(*value_stack, .{value=value});

    return true;
}

BeginMap :: (using deserializer: *Deserializer, name: string) -> bool {
    prop := FindProperty(deserializer, name);
    if !prop || prop.kind != .Map {
        return false;
    }

    array_add(*value_stack, .{value=prop});

    return true;
}

EndMap :: (using deserializer: *Deserializer) {
    pop(*value_stack);
}

BeginArray :: (using deserializer: *Deserializer) -> bool {
    if !IsInArray(deserializer) {
        return false;
    }

    array := *value_stack[value_stack.count - 1];
    if array.cursor >= array.values.count {
        return false;
    }

    value := *array.values[array.cursor];
    if value.kind != .Array {
        return false;
    }

    array.cursor += 1;
    array_add(*value_stack, .{value=value});

    return true;
}

BeginArray :: (using deserializer: *Deserializer, name: string) -> bool {
    prop := FindProperty(deserializer, name);
    if !prop || prop.kind != .Array {
        return false;
    }

    array_add(*value_stack, .{value=prop});

    return true;
}

EndArray :: (using deserializer: *Deserializer) {
    pop(*value_stack);
}

IsAtEndOfArray :: (using deserializer: *Deserializer) -> bool {
    if !IsInArray(deserializer) {
        return true;
    }

    array := value_stack[value_stack.count - 1];
    return array.cursor >= array.values.count;
}

#scope_file

ReadElementHelper :: (using deserializer: *Deserializer, result: *$T, $ReadFunc: (Deserializer.Value, *T) -> bool) -> bool {
    if !IsInArray(deserializer) {
        return false;
    }

    array := *value_stack[value_stack.count - 1];
    if array.cursor >= array.values.count {
        return false;
    }

    value := *array.values[array.cursor];
    if !ReadFunc(value, result) {
        return false;
    }

    array.cursor += 1;

    return true;
}

ReadPropertyHelper :: (using deserializer: *Deserializer, name: string, result: *$T, $ReadFunc: (Deserializer.Value, *T) -> bool) -> bool {
    prop := FindProperty(deserializer, name);
    if !prop {
        return false;
    }

    return ReadFunc(prop, result);
}

#scope_export

ReadIntValue :: (value: Deserializer.Value, result: *$T/.[s8,s16,s32,s64,u8,u16,u32,u64]) -> bool {
    if value.kind != .Int {
        return false;
    }

    result.* = xx,no_check value.int_value;
    return true;
}

ReadInt :: (using deserializer: *Deserializer, result: *$T/.[s8,s16,s32,s64,u8,u16,u32,u64]) -> bool {
    return ReadElementHelper(deserializer, result, ReadIntValue);
}

ReadInt :: (using deserializer: *Deserializer, name: string, result: *$T/.[s8,s16,s32,s64,u8,u16,u32,u64]) -> bool {
    return ReadPropertyHelper(deserializer, name, result, ReadIntValue);
}

ReadFloatValue :: (value: Deserializer.Value, result: *$T/.[float32,float64]) -> bool {
    if value.kind == {
    case .Int;
        result.* = xx,no_check value.int_value;
        return true;

    case .Float;
        result.* = xx,no_check value.float_value;
        return true;
    }

    return false;
}

ReadFloat :: (using deserializer: *Deserializer, result: *$T/.[float32,float64]) -> bool {
    return ReadElementHelper(deserializer, result, ReadFloatValue);
}

ReadFloat :: (using deserializer: *Deserializer, name: string, result: *$T/.[float32,float64]) -> bool {
    return ReadPropertyHelper(deserializer, name, result, ReadFloatValue);
}

ReadBoolValue :: (value: Deserializer.Value, result: *bool) -> bool {
    if value.kind != .Bool {
        return false;
    }

    result.* = value.bool_value;
    return true;
}

ReadBool :: (using deserializer: *Deserializer, result: *bool) -> bool {
    return ReadElementHelper(deserializer, result, ReadBoolValue);
}

ReadBool :: (using deserializer: *Deserializer, name: string, result: *bool) -> bool {
    return ReadPropertyHelper(deserializer, name, result, ReadBoolValue);
}

ReadStringValue :: (value: Deserializer.Value, result: *string) -> bool {
    if value.kind != .String {
        return false;
    }

    result.* = copy_string(value.string_value);
    return true;
}

ReadString :: (using deserializer: *Deserializer, result: *string) -> bool {
    return ReadElementHelper(deserializer, result, ReadStringValue);
}

ReadString :: (using deserializer: *Deserializer, name: string, result: *string) -> bool {
    return ReadPropertyHelper(deserializer, name, result, ReadStringValue);
}

ReadStringValueUnicode :: (value: Deserializer.Value, result: *[..]u32) -> bool {
    if value.kind != .String {
        return false;
    }

    array_reset_keeping_memory(result);
    DecodeUtf8String(value.string_value, result);
    return true;
}

ReadString :: (using deserializer: *Deserializer, result: *[..]u32) -> bool {
    return ReadElementHelper(deserializer, result, ReadStringValueUnicode);
}

ReadString :: (using deserializer: *Deserializer, name: string, result: *[..]u32) -> bool {
    return ReadPropertyHelper(deserializer, name, result, ReadStringValueUnicode);
}

ReadEnumValue :: (value: Deserializer.Value, result: *$T) -> bool #modify { return cast(*Type_Info, T).type == .ENUM; } {
    if value.kind == {
    case .Int;
        if array_find(type_info(T).values, value.int_value) {
            result.* = xx value.int_value;
        } else if type_info(T).values.count > 0 {
            result.* = xx type_info(T).values[0];
        } else {
            result.* = xx,no_check 0;
        }

        return true;

    case .String;
        found, index := array_find(type_info(T).names, value.string_value);
        if !found {
            return false;
        }

        result.* = xx type_info(T).values[index];
        return true;
    }

    return false;
}

ReadEnum :: (using deserializer: *Deserializer, result: *$T) -> bool #modify { return cast(*Type_Info, T).type == .ENUM; } {
    return ReadElementHelper(deserializer, result, #bake_constants ReadEnumValue(T=T));
}

ReadEnum :: (using deserializer: *Deserializer, name: string, result: *$T) -> bool #modify { return cast(*Type_Info, T).type == .ENUM; } {
    return ReadPropertyHelper(deserializer, name, result, #bake_constants ReadEnumValue(T=T));
}

#scope_file

ReadVectorComponents :: (using deserializer: *Deserializer, result: *$T/.[Vec2f,Vec3f,Vec4f,Vec2b,Vec4b]) -> bool {
    for i: 0..result.component.count - 1 {
        if IsAtEndOfArray(deserializer) {
            return false;
        }

        #if type_of(result.component[i]) == s8 {
            if !ReadInt(deserializer, *result.component[i]) {
                return false;
            }
        } else {
            if !ReadFloat(deserializer, *result.component[i]) {
                return false;
            }
        }
    }

    return true;
}

#scope_export

ReadVector :: (using deserializer: *Deserializer, result: *$T/.[Vec2f,Vec3f,Vec4f,Vec2b,Vec4b]) -> bool {
    if !BeginArray(deserializer) {
        return false;
    }

    defer EndArray(deserializer);

    if !ReadVectorComponents(deserializer, result) {
        return false;
    }

    return IsAtEndOfArray(deserializer);
}

ReadVector :: (using deserializer: *Deserializer, name: string, result: *$T/.[Vec2f,Vec3f,Vec4f,Vec2b,Vec4b]) -> bool {
    if !BeginArray(deserializer, name) {
        return false;
    }

    defer EndArray(deserializer);

    if !ReadVectorComponents(deserializer, result) {
        return false;
    }

    return IsAtEndOfArray(deserializer);
}

SerializeContext :: () -> string {
    serializer: Serializer;
    serializer.builder.allocator = temp;

    BeginMap(*serializer);

    for :AttachedUserData context.omg {
        SerializeUserData(*serializer, it);
    }

    for :Windows window: context.omg {
        if !window.user_data {
            continue;
        }

        first := true;
        for :AttachedUserData window {
            if !it.callbacks || !it.callbacks.serialize {
                continue;
            }

            if first {
                BeginMap(*serializer, tprint("Window_%", FormatInt.{value=window.id, base=16}));
                first = false;
            }

            SerializeUserData(*serializer, window, it);
        }

        if !first {
            EndMap(*serializer);
        }
    }

    for * node: context.omg.node_pool {
        if !node.user_data {
            continue;
        }

        first := true;
        for :AttachedUserData node {
            if !it.callbacks || !it.callbacks.serialize {
                continue;
            }

            if first {
                BeginMap(*serializer, tprint("Node_%", FormatInt.{value=node.id, base=16}));
                first = false;
            }

            SerializeUserData(*serializer, node, it);
        }

        if !first {
            EndMap(*serializer);
        }
    }

    for list, node_id: context.omg.node_user_data_recycle_bin {
        BeginMap(*serializer, tprint("Node_%", FormatInt.{value=node_id, base=16}));
        defer EndMap(*serializer);

        it := list;
        while it {
            defer it = it.next;

            SerializeUserData(*serializer, null, it);
        }
    }

    EndMap(*serializer);

    return builder_to_string(*serializer);
}

DeserializeContext :: (text: string) -> bool {
    ResetDeserializer(*context.omg.deserializer);

    if !ParseText(*context.omg.deserializer, text) {
        ResetDeserializer(*context.omg.deserializer);
        return false;
    }

    if !IsInMap(*context.omg.deserializer) {
        return false;
    }

    return true;
}

SerializeUserData :: (serializer: *Serializer, data: *GlobalUserData) {
    if !data.callbacks || !data.callbacks.serialize {
        return;
    }

    BeginMap(serializer, tprint("UserData_%", FormatInt.{value=data.id, base=16}));
    defer EndMap(serializer);

    data.callbacks.serialize(serializer, cast(*void, data + 1));
}

DeserializeUserData :: (data: *GlobalUserData) -> bool {
    if !data.callbacks || !data.callbacks.deserialize {
        return false;
    }

    if !BeginMap(*context.omg.deserializer, tprint("UserData_%", FormatInt.{value=data.id, base=16})) {
        return false;
    }

    defer EndMap(*context.omg.deserializer);

    return data.callbacks.deserialize(*context.omg.deserializer, cast(*void, data + 1));
}

SerializeUserData :: (serializer: *Serializer, window: *Window, data: *WindowUserData) {
    if !data.callbacks || !data.callbacks.serialize {
        return;
    }

    BeginMap(serializer, tprint("UserData_%", FormatInt.{value=data.id, base=16}));
    defer EndMap(serializer);

    data.callbacks.serialize(serializer, window, cast(*void, data + 1));
}

DeserializeUserData :: (window: *Window, data: *WindowUserData) -> bool {
    if !data.callbacks || !data.callbacks.deserialize {
        return false;
    }

    if !BeginMap(*context.omg.deserializer, tprint("Window_%", FormatInt.{value=window.id, base=16})) {
        return false;
    }

    defer EndMap(*context.omg.deserializer);

    if !BeginMap(*context.omg.deserializer, tprint("UserData_%", FormatInt.{value=data.id, base=16})) {
        return false;
    }

    defer EndMap(*context.omg.deserializer);

    return data.callbacks.deserialize(*context.omg.deserializer, window, cast(*void, data + 1));
}

SerializeUserData :: (serializer: *Serializer, node: *Node, data: *NodeUserData) {
    if !data.callbacks || !data.callbacks.serialize {
        return;
    }

    BeginMap(serializer, tprint("UserData_%", FormatInt.{value=data.id, base=16}));
    defer EndMap(serializer);

    data.callbacks.serialize(serializer, node, cast(*void, data + 1));
}

DeserializeUserData :: (node: *Node, data: *NodeUserData) -> bool {
    if !data.callbacks || !data.callbacks.deserialize {
        return false;
    }

    if !BeginMap(*context.omg.deserializer, tprint("Node_%", FormatInt.{value=node.id, base=16})) {
        return false;
    }

    defer EndMap(*context.omg.deserializer);

    if !BeginMap(*context.omg.deserializer, tprint("UserData_%", FormatInt.{value=data.id, base=16})) {
        return false;
    }

    defer EndMap(*context.omg.deserializer);

    return data.callbacks.deserialize(*context.omg.deserializer, node, cast(*void, data + 1));
}

SaveStateToFile :: (filename := "ohmygui.txt") -> bool {
    text := SerializeContext();
    defer free(text.data);

    return write_entire_file(filename, text);
}

LoadStateFromFile :: (filename := "ohmygui.txt") -> bool {
    text, ok := read_entire_file(filename, log_errors=false);
    if !ok {
        return false;
    }

    defer free(text.data);

    return DeserializeContext(text);
}
