#import "OhMyGUI";
#import "SDL";
#import "Basic";

#if OS == .WINDOWS {

#load "windows.jai";

}

WindowData :: struct {
    #if OS == .WINDOWS {
        #as using windows: WindowsWindowData;
    }
}

GetPlatformFuncs :: () -> PlatformFunctions {
    funcs: PlatformFunctions;

    funcs.InitWindow = (window: *Window) {
        window.platform_data = New(WindowData);
        #if OS == .WINDOWS {
            InitWindowsWindow(window);
        }
    }

    funcs.UninitWindow = (window: *Window) {
        #if OS == .WINDOWS {
            UninitWindowsWindow(window);
        }

        free(window.platform_data);
        window.platform_data = null;
    }

    #if OS == .WINDOWS {
        funcs.EnableCustomWindowDecorations = (window: *Window) -> bool {
            return EnableCustomWindowDecorations(window);
        }

        funcs.DisableCustomWindowDecorations = (window: *Window) {
            DisableCustomWindowDecorations(window);
        }
    }

    funcs.GetWindowTitle = (window: *Window) -> string {
        title := SDL_GetWindowTitle(window.platform_handle);
        return copy_string(to_string(title));
    }

    funcs.SetWindowTitle = (window: *Window, title: string) {
        ctitle := to_c_string(title ,, temp);
        SDL_SetWindowTitle(window.platform_handle, ctitle);
    }

    funcs.GetWindowPosition = (window: *Window) -> int, int {
        x, y: s32;
        SDL_GetWindowPosition(window.platform_handle, *x, *y);
        return x, y;
    }

    funcs.SetWindowPosition = (window: *Window, x: int, y: int) {
        SDL_SetWindowPosition(window.platform_handle, xx x, xx y);
    }

    funcs.GetWindowSize = (window: *Window) -> int, int {
        w, h: s32;
        SDL_GetWindowSize(window.platform_handle, *w, *h);
        return w, h;
    }

    funcs.SetWindowSize = (window: *Window, width: int, height: int) {
        #if OS == .WINDOWS {
            if window.has_custom_decorations {
                SetCustomWindowDecorationsSize(window, xx width, xx height);
                return;
            }
        }

        SDL_SetWindowSize(window.platform_handle, xx width, xx height);
    }

    funcs.GetWindowFlags = (window: *Window) -> PlatformWindowFlags {
        flags := SDL_GetWindowFlags(window.platform_handle);

        result: PlatformWindowFlags;
        #if SDL_MAJOR_VERSION == 3 {
            if flags & .MINIMIZED {
                result |= .Minimized;
            }
            if flags & .MAXIMIZED {
                result |= .Maximized;
            }
            if flags & .RESIZABLE {
                result |= .Resizable;
            }
            if flags & .MOUSE_FOCUS {
                result |= .HasMouseFocus;
            }
            if flags & .INPUT_FOCUS {
                result |= .HasInputFocus;
            }
        } else {
            if flags & SDL_WINDOW_MINIMIZED {
                result |= .Minimized;
            }
            if flags & SDL_WINDOW_MAXIMIZED {
                result |= .Maximized;
            }
            if flags & SDL_WINDOW_RESIZABLE {
                result |= .Resizable;
            }
            if flags & SDL_WINDOW_MOUSE_FOCUS {
                result |= .HasMouseFocus;
            }
            if flags & SDL_WINDOW_INPUT_FOCUS {
                result |= .HasInputFocus;
            }
        }

        return result;
    }

    funcs.GetMousePosition = () -> int, int {
        #if SDL_MAJOR_VERSION == 3 {
            mx, my: float;
            SDL_GetGlobalMouseState(*mx, *my);
        } else {
            mx, my: s32;
            SDL_GetGlobalMouseState(*mx, *my);
        }
        return xx mx, xx my;
    }

    funcs.CaptureMouse = (capture: bool) {
        SDL_CaptureMouse(xx capture);
    }

    funcs.SetCursor = (handle: PlatformCursorHandle) {
        SDL_SetCursor(handle);
    }

    funcs.CreateRGBA8Cursor = (pixels: *void, width: u32, height: u32, hot_x_01: float, hot_y_01: float) -> PlatformCursorHandle {
        #if SDL_MAJOR_VERSION == 3 {
            surface := SDL_CreateSurfaceFrom(xx width, xx height, .ABGR8888, pixels, xx (width * 4));
            defer SDL_DestroySurface(surface);
        } else {
            SDL_PIXELFORMAT_RGBA8888 :: 0x16462004;
            SDL_PIXELFORMAT_ABGR8888 :: 0x16762004;

            surface := SDL_CreateRGBSurfaceWithFormatFrom(pixels, width, height, 4, width * 4, SDL_PIXELFORMAT_ABGR8888);
            defer SDL_FreeSurface(surface);
        }

        if !surface {
            log_error("Could not create SDL surface for cursor image");
            return null;
        }

        hot_x := cast(s32, (cast(s32, width) - 1) * hot_x_01);
        hot_y := cast(s32, (cast(s32, height) - 1) * hot_y_01);

        result := SDL_CreateColorCursor(surface, hot_x, hot_y);
        if !result {
            log_error("Could not create SDL cursor: %", to_string(SDL_GetError()));
            return null;
        }

        return result;
    }

    funcs.CreateSystemCursor = (system_cursor: SystemCursor) -> PlatformCursorHandle {
        #if SDL_MAJOR_VERSION == 3 {
            SDL_Cursors :: SDL_SystemCursor.[
                .DEFAULT,
                .TEXT,
                .WAIT,
                .CROSSHAIR,
                .PROGRESS,
                .NWSE_RESIZE,
                .NESW_RESIZE,
                .EW_RESIZE,
                .NS_RESIZE,
                .MOVE,
                .NOT_ALLOWED,
                .POINTER,
            ];
        } else {
            SDL_Cursors :: SDL_SystemCursor.[
                ARROW,
                IBEAM,
                WAIT,
                CROSSHAIR,
                WAITARROW,
                SIZENWSE,
                SIZENESW,
                SIZEWE,
                SIZENS,
                SIZEALL,
                NO,
                HAND,
            ];
        }

        return xx SDL_CreateSystemCursor(SDL_Cursors[system_cursor]);
    }

    funcs.DestroyCursor = (cursor: PlatformCursorHandle) {
        #if SDL_MAJOR_VERSION == 3 {
            SDL_DestroyCursor(xx cursor);
        } else {
            SDL_FreeCursor(xx cursor);
        }
    }

    funcs.GetClipboardText = () -> string {
        #if SDL_MAJOR_VERSION == 3 {
            SDL_free :: (ptr: *void) #foreign SDL3;
        } else {
            SDL_free :: (ptr: *void) #foreign SDL2;
        }

        ctext := SDL_GetClipboardText();
        defer SDL_free(ctext);

        return copy_string(to_string(ctext));
    }

    funcs.SetClipboardText = (text: string) {
        ctext := to_c_string(text ,, temp);
        SDL_SetClipboardText(ctext);
    }

    funcs.HasClipboardText = () -> bool {
        return xx SDL_HasClipboardText();
    }

    return funcs;
}

HandleEvent :: (event: SDL_Event) {
    omg := context.omg;

    KEY_DOWN          :: #ifx SDL_MAJOR_VERSION == 3 then cast(u32, SDL_EventType.KEY_DOWN) else SDL_KEYDOWN;
    KEY_UP            :: #ifx SDL_MAJOR_VERSION == 3 then cast(u32, SDL_EventType.KEY_UP) else SDL_KEYUP;
    MOUSE_BUTTON_DOWN :: #ifx SDL_MAJOR_VERSION == 3 then cast(u32, SDL_EventType.MOUSE_BUTTON_DOWN) else SDL_MOUSEBUTTONDOWN;
    MOUSE_BUTTON_UP   :: #ifx SDL_MAJOR_VERSION == 3 then cast(u32, SDL_EventType.MOUSE_BUTTON_UP) else SDL_MOUSEBUTTONUP;
    MOUSE_WHEEL       :: #ifx SDL_MAJOR_VERSION == 3 then cast(u32, SDL_EventType.MOUSE_WHEEL) else SDL_MOUSEWHEEL;
    TEXT_INPUT        :: #ifx SDL_MAJOR_VERSION == 3 then cast(u32, SDL_EventType.TEXT_INPUT) else SDL_TEXTINPUT;

    if event.type == {
    case KEY_DOWN;
        key_code := #ifx SDL_MAJOR_VERSION == 3 then SDLScancodeToKeyCode(event.key.scancode) else SDLScancodeToKeyCode(event.key.keysym.scancode);
        flag := ifx event.key.repeat then KeyState.Repeated | .Down else .Pressed | .Down;

        omg.input.key_states[key_code] |= flag;

        if key_code == .LeftShift || key_code == .RightShift {
            omg.input.key_states[KeyCode.Shift] |= flag;
        }
        if key_code == .LeftCtrl || key_code == .RightCtrl {
            omg.input.key_states[KeyCode.Ctrl] |= flag;
        }
        if key_code == .LeftAlt || key_code == .RightAlt {
            omg.input.key_states[KeyCode.Alt] |= flag;
        }

    case KEY_UP;
        key_code := #ifx SDL_MAJOR_VERSION == 3 then SDLScancodeToKeyCode(event.key.scancode) else SDLScancodeToKeyCode(event.key.keysym.scancode);
        omg.input.key_states[key_code] &= ~.Down;
        omg.input.key_states[key_code] |= .Released;

        if key_code == .LeftShift || key_code == .RightShift {
            omg.input.key_states[KeyCode.Shift] &= ~.Down;
            omg.input.key_states[KeyCode.Shift] |= .Released;
        }
        if key_code == .LeftCtrl || key_code == .RightCtrl {
            omg.input.key_states[KeyCode.Ctrl] &= ~.Down;
            omg.input.key_states[KeyCode.Ctrl] |= .Released;
        }
        if key_code == .LeftAlt || key_code == .RightAlt {
            omg.input.key_states[KeyCode.Alt] &= ~.Down;
            omg.input.key_states[KeyCode.Alt] |= .Released;
        }

    case MOUSE_BUTTON_DOWN;
        mouse_button, ok := SDLMouseButtonToMouseButton(event.button.button);
        if ok {
            if (event.button.clicks % 2) == 0 {
                omg.input.mouse_button_states[mouse_button] |= .Repeated | .Down;
            } else {
                omg.input.mouse_button_states[mouse_button] |= .Pressed | .Down;
            }
        }

    case MOUSE_BUTTON_UP;
        mouse_button, ok := SDLMouseButtonToMouseButton(event.button.button);
        if ok {
            omg.input.mouse_button_states[mouse_button] &= ~.Down;
            omg.input.mouse_button_states[mouse_button] |= .Released;
        }

    case MOUSE_WHEEL;
        if event.wheel.direction == xx SDL_MouseWheelDirection.SDL_MOUSEWHEEL_FLIPPED {
            omg.input.mouse_wheel.x -= event.wheel.x * context.omg.mouse_wheel_multiplier;
            omg.input.mouse_wheel.y -= event.wheel.y * context.omg.mouse_wheel_multiplier;
        } else {
            omg.input.mouse_wheel.x += event.wheel.x * context.omg.mouse_wheel_multiplier;
            omg.input.mouse_wheel.y += event.wheel.y * context.omg.mouse_wheel_multiplier;
        }

    case TEXT_INPUT;
        text := to_string(cast(*u8, *event.text.text[0]));

        offset := 0;
        while offset < text.count {
            codepoint, size := DecodeUtf8Character(xx text, offset);
            array_add(*omg.input.text, codepoint);
            offset += size;
        }
    }
}

SDLMouseButtonToMouseButton :: (button: u8) -> MouseButton, bool {
    if button == {
    case SDL_BUTTON_LEFT; return .Left, true;
    case SDL_BUTTON_MIDDLE; return .Middle, true;
    case SDL_BUTTON_RIGHT; return .Right, true;
    case SDL_BUTTON_X1; return .Extra1, true;
    case SDL_BUTTON_X2; return .Extra2, true;
    }

    return .Left, false;
}

SDLScancodeToKeyCode :: (scancode: SDL_Scancode) -> KeyCode {
    if scancode == {
    case .SDL_SCANCODE_UNKNOWN; return .Invalid;
    case .SDL_SCANCODE_A; return .A;
    case .SDL_SCANCODE_B; return .B;
    case .SDL_SCANCODE_C; return .C;
    case .SDL_SCANCODE_D; return .D;
    case .SDL_SCANCODE_E; return .E;
    case .SDL_SCANCODE_F; return .F;
    case .SDL_SCANCODE_G; return .G;
    case .SDL_SCANCODE_H; return .H;
    case .SDL_SCANCODE_I; return .I;
    case .SDL_SCANCODE_J; return .J;
    case .SDL_SCANCODE_K; return .K;
    case .SDL_SCANCODE_L; return .L;
    case .SDL_SCANCODE_M; return .M;
    case .SDL_SCANCODE_N; return .N;
    case .SDL_SCANCODE_O; return .O;
    case .SDL_SCANCODE_P; return .P;
    case .SDL_SCANCODE_Q; return .Q;
    case .SDL_SCANCODE_R; return .R;
    case .SDL_SCANCODE_S; return .S;
    case .SDL_SCANCODE_T; return .T;
    case .SDL_SCANCODE_U; return .U;
    case .SDL_SCANCODE_V; return .V;
    case .SDL_SCANCODE_W; return .W;
    case .SDL_SCANCODE_X; return .X;
    case .SDL_SCANCODE_Y; return .Y;
    case .SDL_SCANCODE_Z; return .Z;
    case .SDL_SCANCODE_1; return .Number1;
    case .SDL_SCANCODE_2; return .Number2;
    case .SDL_SCANCODE_3; return .Number3;
    case .SDL_SCANCODE_4; return .Number4;
    case .SDL_SCANCODE_5; return .Number5;
    case .SDL_SCANCODE_6; return .Number6;
    case .SDL_SCANCODE_7; return .Number7;
    case .SDL_SCANCODE_8; return .Number8;
    case .SDL_SCANCODE_9; return .Number9;
    case .SDL_SCANCODE_0; return .Number0;
    case .SDL_SCANCODE_RETURN; return .Return;
    case .SDL_SCANCODE_ESCAPE; return .Escape;
    case .SDL_SCANCODE_BACKSPACE; return .Backspace;
    case .SDL_SCANCODE_TAB; return .Tab;
    case .SDL_SCANCODE_SPACE; return .Space;
    case .SDL_SCANCODE_MINUS; return .Minus;
    case .SDL_SCANCODE_EQUALS; return .Equals;
    case .SDL_SCANCODE_LEFTBRACKET; return .OpenBracket;
    case .SDL_SCANCODE_RIGHTBRACKET; return .CloseBracket;
    case .SDL_SCANCODE_BACKSLASH; return .Backslash;
    case .SDL_SCANCODE_SEMICOLON; return .Semicolon;
    case .SDL_SCANCODE_APOSTROPHE; return .Quote;
    case .SDL_SCANCODE_GRAVE; return .Backtick;
    case .SDL_SCANCODE_COMMA; return .Comma;
    case .SDL_SCANCODE_PERIOD; return .Period;
    case .SDL_SCANCODE_SLASH; return .Slash;
    case .SDL_SCANCODE_CAPSLOCK; return .CapsLock;
    case .SDL_SCANCODE_F1; return .F1;
    case .SDL_SCANCODE_F2; return .F2;
    case .SDL_SCANCODE_F3; return .F3;
    case .SDL_SCANCODE_F4; return .F4;
    case .SDL_SCANCODE_F5; return .F5;
    case .SDL_SCANCODE_F6; return .F6;
    case .SDL_SCANCODE_F7; return .F7;
    case .SDL_SCANCODE_F8; return .F8;
    case .SDL_SCANCODE_F9; return .F9;
    case .SDL_SCANCODE_F10; return .F10;
    case .SDL_SCANCODE_F11; return .F11;
    case .SDL_SCANCODE_F12; return .F12;
    case .SDL_SCANCODE_PRINTSCREEN; return .PrintScreen;
    case .SDL_SCANCODE_SCROLLLOCK; return .ScrollLock;
    case .SDL_SCANCODE_PAUSE; return .Pause;
    case .SDL_SCANCODE_INSERT; return .Insert;
    case .SDL_SCANCODE_HOME; return .Home;
    case .SDL_SCANCODE_PAGEUP; return .PageUp;
    case .SDL_SCANCODE_DELETE; return .Delete;
    case .SDL_SCANCODE_END; return .End;
    case .SDL_SCANCODE_PAGEDOWN; return .PageDown;
    case .SDL_SCANCODE_RIGHT; return .Right;
    case .SDL_SCANCODE_LEFT; return .Left;
    case .SDL_SCANCODE_DOWN; return .Down;
    case .SDL_SCANCODE_UP; return .Up;
    case .SDL_SCANCODE_LCTRL; return .LeftCtrl;
    case .SDL_SCANCODE_LSHIFT; return .LeftShift;
    case .SDL_SCANCODE_LALT; return .LeftAlt;
    case .SDL_SCANCODE_LGUI; return .LeftSuper;
    case .SDL_SCANCODE_RCTRL; return .RightCtrl;
    case .SDL_SCANCODE_RSHIFT; return .RightShift;
    case .SDL_SCANCODE_RALT; return .RightAlt;
    case .SDL_SCANCODE_RGUI; return .RightSuper;
    case .SDL_SCANCODE_HELP; return .Help;
    }

    return .Invalid;
}
