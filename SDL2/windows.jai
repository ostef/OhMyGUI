#scope_module

Win32 :: #import "Windows";

WindowsWindowData :: struct {
    hwnd: Win32.HWND;
    window_proc_event_context: *#Context;
    initial_window_proc: *void;
}

WindowHitTestResult :: enum {
    Outside;
    Client;
    Caption;
    ResizeLeft;
    ResizeRight;
    ResizeTop;
    ResizeBottom;
    ResizeTopLeft;
    ResizeTopRight;
    ResizeBottomLeft;
    ResizeBottomRight;
}

g_windows: [..]*Window;

InitWindowsWindow :: (window: *Window) {
    using _ := cast(*WindowData, window.platform_data);

    info: SDL_SysWMinfo;
    SDL_VERSION(*info.version);
    if !SDL_GetWindowWMInfo(window.platform_handle, *info) {
        log_error("SDL_GetWindowWMInfo failed: %", to_string(SDL_GetError()));
        return;
    }

    hwnd = info.info.win.window;

    array_add(*g_windows, window);
}

UninitWindowsWindow :: (window: *Window) {
    if window.has_custom_decorations {
        DisableCustomWindowDecorations(window, reset_frame=false);
    }

    for g_windows {
        if it == windows {
            remove it;
        }
    }
}

EnableCustomWindowDecorations :: (window: *Window) -> bool {
    using _ := cast(*WindowData, window.platform_data);

    client_width, client_height: s32;
    SDL_GetWindowSize(window.platform_handle, *client_width, *client_height);

    window_proc_event_context = *context;
    initial_window_proc = xx Win32.SetWindowLongPtrW(hwnd, Win32.GWL_WNDPROC, xx cast(*void, CustomWindowDecorationsProc));
    array_add(*g_custom_window_decorations, decorations);

    Win32.SetWindowPos(hwnd, null, 0, 0, 0, 0, Win32.SWP_FRAMECHANGED | Win32.SWP_NOMOVE | Win32.SWP_NOSIZE | Win32.SWP_NOZORDER | Win32.SWP_NOACTIVATE);

    SetCustomWindowDecorationsSize(window, client_width, client_height);

    return true;
}

DisableCustomWindowDecorations :: (window: *Window, reset_frame := true) {
    using _ := cast(*WindowData, window.platform_data);

    Win32.SetWindowLongPtrW(hwnd, Win32.GWL_WNDPROC, xx initial_window_proc);

    if reset_frame {
        Win32.SetWindowPos(hwnd, null, 0, 0, 0, 0, Win32.SWP_FRAMECHANGED | Win32.SWP_NOMOVE | Win32.SWP_NOSIZE | Win32.SWP_NOZORDER | Win32.SWP_NOACTIVATE);
    }

    window_proc_event_context = null;
    initial_window_proc = null;
}

SetCustomWindowDecorationsSize :: (window: *Window, width: s32, height: s32) {
    using _ := cast(*WindowData, window.platform_data);

    window_rect, client_rect: Win32.RECT;
    Win32.GetWindowRect(hwnd, *window_rect);
    Win32.GetClientRect(hwnd, *client_rect);

    frame_width := (window_rect.right - window_rect.left) - client_rect.right;
    frame_height := (window_rect.bottom - window_rect.top) - client_rect.bottom;
    Win32.SetWindowPos(hwnd, null, 0, 0, width + frame_width, height + frame_height, Win32.SWP_NOMOVE | Win32.SWP_NOZORDER | Win32.SWP_NOACTIVATE);
}

CustomWindowDecorationsProc :: (hwnd: Win32.HWND, message: u32, wparam: Win32.WPARAM, lparam: Win32.LPARAM) -> Win32.LRESULT #c_call {
    window: *Window;
    for g_windows {
        data := cast(*WindowData, it.platform_data);
        if data.hwnd == hwnd {
            window = it;
            break;
        }
    }

    if !window {
        return Win32.DefWindowProcW(hwnd, message, wparam, lparam);
    }

    data := cast(*WindowData, it.platform_data);

    push_context,defer_pop data.window_proc_event_context.*;

    if message == {
    case Win32.WM_NCCALCSIZE;
        if wparam {
            params := cast(*NCCALCSIZE_PARAMS, lparam);
            original_top := params.rgrc[0].top;
            CallWindowProcW(xx data.initial_window_proc, hwnd, message, wparam, lparam);

            params.rgrc[0].top = original_top;

            // Maximized windows' top edge go outside the bounds of the screen for some reason
            // Replicate that behavior
            if IsZoomed(data.hwnd) {
                params.rgrc[0].top += GetMaximizedWindowTopInset(hwnd);
            }

            return 0;
        }

    case Win32.WM_NCHITTEST;
        result := CallWindowProcW(xx data.initial_window_proc, hwnd, message, wparam, lparam);
        if result != HTCLIENT {
            return result;
        }

        cursor := Win32.POINT.{xx cast,trunc(s16, lparam), xx cast,trunc(s16, lparam >> 16)};
        area := CustomWindowDecorationsHitTest(window, cursor);

        return WindowHitTestResultToWin32(area);
    }

    return CallWindowProcW(xx data.initial_window_proc, hwnd, message, wparam, lparam);
}

CustomWindowDecorationsHitTest :: (window: *Window, screen_point: Win32.POINT) -> WindowHitTestResult {
    using _ := cast(*WindowData, window.platform_data);

    point := screen_point;
    Win32.ScreenToClient(hwnd, *point);

    client: Win32.RECT;
    Win32.GetClientRect(hwnd, *client);
    if point.x < 0 || point.y < 0 || point.x >= client.right || point.y >= client.bottom {
        result := Win32.DefWindowProcW(hwnd, Win32.WM_NCHITTEST, 0, cast(s64, screen_point.y << 16) | (screen_point.x & 0xffff));
        return Win32ToWindowHitTestResult(result);
    }

    if !IsZoomed(hwnd) {
        dpi := GetDpiForWindow(hwnd);
        band := GetSystemMetricsForDpi(Win32.SM_CYFRAME, dpi);

        if point.y < band {
            corner := band + GetSystemMetricsForDpi(Win32.SM_CXPADDEDBORDER, dpi);

            if point.x < corner {
                return .ResizeTopLeft;
            }
            if point.x >= client.right - corner {
                return .ResizeTopRight;
            }

            return .ResizeTop;
        }
    }

    if #complete window.hovered_area == {
    case .None; return .Client;
    case .Draggable; return .Caption;
    }

    return .Client;
}

WindowHitTestResultToWin32 :: (area: WindowHitTestResult) -> Win32.LRESULT {
    if #complete area == {
    case .Outside;           return HTNOWHERE;
    case .Client;            return HTCLIENT;
    case .Caption;           return HTCAPTION;
    case .ResizeLeft;        return HTLEFT;
    case .ResizeRight;       return HTRIGHT;
    case .ResizeTop;         return HTTOP;
    case .ResizeBottom;      return HTBOTTOM;
    case .ResizeTopLeft;     return HTTOPLEFT;
    case .ResizeTopRight;    return HTTOPRIGHT;
    case .ResizeBottomLeft;  return HTBOTTOMLEFT;
    case .ResizeBottomRight; return HTBOTTOMRIGHT;
    }

    return HTNOWHERE;
}

Win32ToWindowHitTestResult :: (result: Win32.LRESULT) -> WindowHitTestResult {
    if result == {
    case HTCLIENT;      return .Client;
    case HTCAPTION;     return .Caption;
    case HTLEFT;        return .ResizeLeft;
    case HTRIGHT;       return .ResizeRight;
    case HTTOP;         return .ResizeTop;
    case HTBOTTOM;      return .ResizeBottom;
    case HTTOPLEFT;     return .ResizeTopLeft;
    case HTTOPRIGHT;    return .ResizeTopRight;
    case HTBOTTOMLEFT;  return .ResizeBottomLeft;
    case HTBOTTOMRIGHT; return .ResizeBottomRight;
    }

    return .Outside;
}

GetMaximizedWindowTopInset :: (hwnd: Win32.HWND) -> s32 {
    dpi := GetDpiForWindow(hwnd);
    return GetSystemMetricsForDpi(Win32.SM_CYFRAME, dpi) + GetSystemMetricsForDpi(Win32.SM_CXPADDEDBORDER, dpi);
}

user32_dll :: #library,system "user32";

CallWindowProcW        :: (previous: *void, hwnd: Win32.HWND, message: u32, wparam: Win32.WPARAM, lparam: Win32.LPARAM) -> Win32.LRESULT #foreign user32_dll;
IsZoomed               :: (hwnd: Win32.HWND) -> Win32.BOOL #foreign user32_dll;
GetDpiForWindow        :: (hwnd: Win32.HWND) -> u32 #foreign user32_dll;
GetSystemMetricsForDpi :: (index: s32, dpi: u32) -> s32 #foreign user32_dll;

NCCALCSIZE_PARAMS :: struct {
    rgrc:  [3]Win32.RECT;
    lppos: *WINDOWPOS;
}

WINDOWPOS :: struct {
    hwnd:            Win32.HWND;
    hwndInsertAfter: Win32.HWND;
    x, y:            s32;
    cx, cy:          s32;
    flags:           u32;
}

HTNOWHERE     :: 0;
HTCLIENT      :: 1;
HTCAPTION     :: 2;
HTLEFT        :: 10;
HTRIGHT       :: 11;
HTTOP         :: 12;
HTTOPLEFT     :: 13;
HTTOPRIGHT    :: 14;
HTBOTTOM      :: 15;
HTBOTTOMLEFT  :: 16;
HTBOTTOMRIGHT :: 17;
