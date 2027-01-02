#import "Basic";
#import "Math";
#import "Bucket_Array";
#import "Pool";
#import "String";
#import "File";

#load "math.jai";
#load "color.jai";
#load "unicode.jai";
#load "hash_map.jai";
#load "input.jai";
#load "draw.jai";
#load "text.jai";
#load "node.jai";
#load "style.jai";
#load "layout.jai";
#load "serialization.jai";

#load "Widgets/widgets.jai";

Reference_FPS :: 60;
Reference_Delta_Time :: 1 / cast(float, Reference_FPS);

/**
 * @brief Global OhMyGUI context.
 */
Context :: struct {
    frame_index: u32;
    delta_time: float;
    layout_time_last_frame: float; ///> Time taken in seconds for the layout last frame.
    draw_time_last_frame: float;   ///> Time taken in seconds for drawing on the CPU last frame.
    total_time_last_frame: float;  ///> Time taken in seconds to render (layout, drawing, bookkeeping) last frame.
    num_vertices_last_frame: int;  ///> Number of vertices drawn last frame.
    num_indices_last_frame: int;   ///> Number of indices drawn last frame.

    platform_data: *void;
    platform_funcs: PlatformFunctions;

    renderer_data: *void;
    renderer_funcs: RendererFunctions;

    default_draw_node: type_of(Node.draw) = DrawNodeDefault; ///> Global default Node draw function.

    general_purpose_allocator: Allocator; ///> Allocator used for non temporary things. Initialized to the context's allocator.
    node_text_pool: Pool;                 ///> Pool used to allocate text for Nodes. Reset in NewFrame after mouse hit tests has been performed.
    node_text_allocator: Allocator;       ///> Allocator used to allocate text for Nodes.

    mouse_wheel_multiplier := 10.0; ///> Multiplier value for the mouse wheel.

    input: InputContext;
    cursor_this_frame: PlatformCursorHandle;

    windows: *Window;        ///> Linked list of windows.
    hovered_window: *Window; ///> Window under the mouse in the current frame.

    fonts: *Font; ///> Linked list of loaded fonts.
    font_id_counter: FontID = 1;

    node_pool: Bucket_Array(Node, 300);
    nodes_by_id: HashMap(ID, *Node);

    user_data: *GlobalUserData; ///> Globally attached user data list.
    node_user_data_recycle_bin: HashMap(ID, *NodeUserData); ///> Node user data to be recycled.

    theme: *Theme; ///> Active theme.

    id_stack: [..]ID; ///> Stack of IDs. The top of the stack is used as a seed for `GetID`.
    disabled_stack: [..]bool;

    global_polygon_resolution := 1.0; ///> Global polygon resolution multiplier.
    anti_alias_margin := 1.0;         ///> Margin used for anti-aliasing. Drawings are anti-aliased with additional polygons at the edges of shapes.

    global_animation_speed := 1.0; ///> Global animation speed factor.

    mouse_hovered_nodes: [..]*Node; ///> All the nodes under the mouse in the current frame.
    mouse_hovered_node: *Node; ///> Node directly under the mouse in the current frame.
    mouse_hover_time: float;
    mouse_focused_node: *Node;
    mouse_focus_time: float;
    mouse_capturing_node: *Node;
    mouse_captured_this_frame: bool;
    mouse_captured_at: Vec2f = .{FLOAT32_NAN, FLOAT32_NAN};
    mouse_captured_node_value: Vec4f = .{FLOAT32_NAN, FLOAT32_NAN, FLOAT32_NAN, FLOAT32_NAN}; ///> Value that nodes can specify upon capturing the mouse.
    scroll_focused_node: *Node;

    deserializer: Deserializer;
}

#add_context omg: *Context;

PlatformWindowHandle :: *void;
PlatformCursorHandle :: *void;

PlatformWindowFlags :: enum_flags {
    HasInputFocus;
    HasMouseFocus;
    Minimized;
    Maximized;
    Resizable;
}

/**
 * @brief Hooks for platform layer implementation.
 */
PlatformFunctions :: struct {
    InitWindow: (window: *Window);
    UninitWindow: (window: *Window);
    EnableCustomWindowDecorations: (window: *Window) -> bool;
    DisableCustomWindowDecorations: (window: *Window);
    GetWindowTitle: (window: *Window) -> string;
    SetWindowTitle: (window: *Window, title: string);
    GetWindowPosition: (window: *Window) -> int, int;
    SetWindowPosition: (window: *Window, x: int, y: int);
    GetWindowSize: (window: *Window) -> int, int;
    SetWindowSize: (window: *Window, width: int, height: int);
    GetWindowFlags: (window: *Window) -> PlatformWindowFlags;
    GetMousePosition: () -> int, int;
    CaptureMouse: (capture: bool);
    SetCursor: (window: PlatformCursorHandle);
    CreateRGBA8Cursor: (pixels: *void, width: u32, height: u32, hot_x_01: float, hot_y_01: float) -> PlatformCursorHandle;
    CreateSystemCursor: (system_cursor: SystemCursor) -> PlatformCursorHandle;
    DestroyCursor: (cursor: PlatformCursorHandle);
    GetClipboardText: () -> string;
    SetClipboardText: (text: string);
    HasClipboardText: () -> bool;
}

/**
 * @brief Hooks for renderer layer implementation.
 */
RendererFunctions :: struct {
    InitWindow: (window: *Window);
    UninitWindow: (window: *Window);
    CreateR8Texture: (name: string, data: *void, width: u32, height: u32) -> TextureHandle;
    CreateRGBA8Texture: (name: string, data: *void, width: u32, height: u32) -> TextureHandle;
    DestroyTexture: (texture: TextureHandle);
}

EnableCustomWindowDecorations :: inline (window: *Window) -> bool {
    if window.has_custom_decorations {
        return true;
    }

    if context.omg.platform_funcs.EnableCustomWindowDecorations {
        window.has_custom_decorations = context.omg.platform_funcs.EnableCustomWindowDecorations(window);
        return window.has_custom_decorations;
    }
    return false;
}

DisableCustomWindowDecorations :: inline (window: *Window) {
    if !window.has_custom_decorations {
        return;
    }

    if context.omg.platform_funcs.DisableCustomWindowDecorations {
        context.omg.platform_funcs.DisableCustomWindowDecorations(window);
    }

    window.has_custom_decorations = false;
}

GetWindowTitle :: inline (window: *Window) -> string {
    if context.omg.platform_funcs.GetWindowTitle {
        return context.omg.platform_funcs.GetWindowTitle(window);
    }
    return "";
}

SetWindowTitle :: inline (window: *Window, title: string) {
    if context.omg.platform_funcs.SetWindowTitle {
        context.omg.platform_funcs.SetWindowTitle(window, title);
    }
}

GetWindowPosition :: inline (window: *Window) -> int, int {
    if context.omg.platform_funcs.GetWindowPosition {
        x, y := context.omg.platform_funcs.GetWindowPosition(window);
        return x, y;
    }

    return 0, 0;
}

SetWindowPosition :: inline (window: *Window, x: int, y: int) {
    if context.omg.platform_funcs.SetWindowPosition {
        context.omg.platform_funcs.SetWindowPosition(window, x, y);
    }
}

GetWindowSize :: inline (window: *Window) -> int, int {
    if context.omg.platform_funcs.GetWindowSize {
        w, h := context.omg.platform_funcs.GetWindowSize(window);
        return w, h;
    }

    return 0, 0;
}

SetWindowSize :: inline (window: *Window, width: int, height: int) {
    if context.omg.platform_funcs.SetWindowSize {
        context.omg.platform_funcs.SetWindowSize(window, width, height);
    }
}

GetWindowFlags :: inline (window: *Window) -> PlatformWindowFlags {
    if context.omg.platform_funcs.GetWindowFlags {
        return context.omg.platform_funcs.GetWindowFlags(window);
    }

    return 0;
}

GetClipboardText :: inline () -> string {
    if context.omg.platform_funcs.GetClipboardText {
        return context.omg.platform_funcs.GetClipboardText();
    }
    return "";
}

SetClipboardText :: inline (text: string) {
    if context.omg.platform_funcs.SetClipboardText {
        context.omg.platform_funcs.SetClipboardText(text);
    }
}

HasClipboardText :: inline () -> bool {
    if context.omg.platform_funcs.HasClipboardText {
        return context.omg.platform_funcs.HasClipboardText();
    }
    return false;
}

GetTheme :: inline () -> *Theme {
    return context.omg.theme;
}

SetTheme :: inline (theme: *Theme) {
    context.omg.theme = theme;
}

/**
 * @brief Iterate over the fonts.
 */
Fonts :: (ctx: *Context, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    it := ctx.fonts;
    it_index := 0;
    #scope_bind(iterators)(it, it_index);

    while it {
        next := it.next;
        defer {
            it = next;
            it_index += 1;
        }

        #insert,scope(body_scope) body;
    }
}

/**
 * @brief Base struct for user data attached globally, to a `Window` or to a `Node`
 *
 * Base struct for user data attached globally, to a `Window` or to a `Node`.
 * It is destroyed when the `Node`, `Window` or `Context` is freed.
 *
 * @see AddUserData
 * @see GetUserData
 * @see SetUserData
 * @see AddGlobalUserData
 * @see GetGlobalUserData
 * @see AddWindowUserData
 * @see GetWindowUserData
 */
UserData :: struct($T: Type) {
    next: *UserData(T);               ///> Linked list next element.
    callbacks: *UserDataCallbacks(T); ///> Callbacks for destruction and serialization.
    id: ID;                           ///> Unique id within the node, context or window.
    recycle: bool;                    ///> Keep this user data alive when the node is freed so it's reused next time.
}

GlobalUserData :: UserData(Context);
NodeUserData   :: UserData(Node);
WindowUserData :: UserData(Window);

/**
 * @brief Struct containing callbacks for attached user data.
 */
UserDataCallbacks :: struct($T: Type) {
    #if T == Context {
        destroy: (*void);
        serialize: (*Serializer, *void);
        deserialize: (*Deserializer, *void) -> bool;
    } else {
        destroy: (*T, *void);
        serialize: (*Serializer, *T, *void);
        deserialize: (*Deserializer, *T, *void) -> bool;
    }
}

GetUserDataCallbacks :: inline ($AttachedTo: Type, $T: Type) -> *UserDataCallbacks(AttachedTo) {
    #if type_info(T).type == .STRUCT {
        Callbacks :: #run UserDataCallbacks(AttachedTo).{
            destroy=#ifx #exists(T.Destroy) then T.Destroy else null,
            serialize=#ifx #exists(T.Serialize) then T.Serialize else null,
            deserialize=#ifx #exists(T.Deserialize) then T.Deserialize else null,
        };
        return *Callbacks;
    } else {
        return null;
    }
}

/**
 * @brief Iterate over the user data attached to the context.
 */
AttachedUserData :: (ctx: *Context, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    it := ctx.user_data;
    it_index := 0;
    #scope_bind(iterators)(it, it_index);

    while it {
        next := it.next;
        defer {
            it = next;
            it_index += 1;
        }

        #insert,scope(body_scope) body;
    }
}

AddGlobalUserData :: inline ($T: Type) -> *T, is_new: bool, *GlobalUserData {
    ptr, is_new, data := GetGlobalUserData(T, true);
    data.callbacks = GetUserDataCallbacks(Context, T);
    if is_new {
        DeserializeUserData(data);
    }

    return ptr, is_new, data;
}

AddGlobalUserData :: inline (str_id: string, $T: Type) -> *T, is_new: bool, *GlobalUserData {
    ptr, is_new, data := GetGlobalUserData(str_id, T, true);
    data.callbacks = GetUserDataCallbacks(Context, T);
    if is_new {
        DeserializeUserData(data);
    }

    return ptr, is_new, data;
}

AddGlobalUserData :: inline (id: ID, $T: Type) -> *T, is_new: bool, *GlobalUserData {
    ptr, is_new, data := GetGlobalUserData(id, T, true);
    data.callbacks = GetUserDataCallbacks(Context, T);
    if is_new {
        DeserializeUserData(data);
    }

    return ptr, is_new, data;
}

AddGlobalUserData :: (id: ID, size: int) -> *void, is_new: bool, *GlobalUserData {
    ptr, is_new, data := GetGlobalUserData(id, size, true);
    return ptr, is_new, data;
}

GetGlobalUserData :: inline ($T: Type, create := false) -> *T, is_new: bool, *GlobalUserData {
    ptr, is_new, data := GetGlobalUserData(GetTypeID(T), T, create);
    return ptr, is_new, data;
}

GetGlobalUserData :: inline (str_id: string, $T: Type, create := false) -> *T, is_new: bool, *GlobalUserData {
    ptr, is_new, data := GetGlobalUserData(GetID(str_id, false), T, create);
    return ptr, is_new, data;
}

GetGlobalUserData :: inline (id: ID, $T: Type, create := false) -> *T, is_new: bool, *GlobalUserData {
    ptr, is_new, data := GetGlobalUserData(id, size_of(T), create);
    if is_new {
        Initialize(cast(*T, ptr));
    }

    return xx ptr, is_new, data;
}

GetGlobalUserData :: (id: ID, size: int, create := false) -> *void, is_new: bool, *GlobalUserData {
    for :AttachedUserData context.omg {
        if it.id == id {
            return cast(*void, it + 1), false, it;
        }
    }

    if !create {
        return null, false, null;
    }

    ptr := alloc(size + size_of(GlobalUserData) ,, context.omg.general_purpose_allocator);

    list_node := cast(*GlobalUserData, ptr);
    list_node.* = .{};
    list_node.id = id;

    list_node.next = context.omg.user_data;
    context.omg.user_data = list_node;

    return cast(*void, list_node + 1), true, list_node;
}

WindowArea :: enum {
    None;
    Draggable;
}

/**
 * @brief OS window.
 *
 * Contains data for an OS window like the root Node, the popup root Node, the DrawList etc.
 * The application is responsible for creating and destroying the underlying OS window as well as
 * this OMG Window data, OhMyGUI does not manage the lifetime of windows.
 */
Window :: struct {
    id: ID;
    platform_handle: PlatformWindowHandle;
    prev: *Window;
    next: *Window;

    user_data: *WindowUserData; ///> Attached user data.

    has_custom_decorations: bool;
    hovered_area: WindowArea; ///> What part of the OS window is hovered. Only used when custom window decorations are enabled.

    root_node: *Node;
    popup_root_node: *Node;
    draw_list: DrawList;

    platform_data: *void; ///> Platform implementation specific data
    renderer_data: *void; ///> Renderer implementation specific data
}

/**
 * @brief Iterate over the Windows.
 */
Windows :: (ctx: *Context, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    it := ctx.windows;
    it_index := 0;
    #scope_bind(iterators)(it, it_index);

    while it {
        next := it.next;
        defer {
            it = next;
            it_index += 1;
        }

        #insert,scope(body_scope) body;
    }
}

/**
 * @brief Iterate over the user data attached to a `Window`.
 */
AttachedUserData :: (window: *Window, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    it := window.user_data;
    it_index := 0;
    #scope_bind(iterators)(it, it_index);

    while it {
        next := it.next;
        defer {
            it = next;
            it_index += 1;
        }

        #insert,scope(body_scope) body;
    }
}

AddWindowUserData :: inline (window: *Window, $T: Type) -> *T, is_new: bool, *WindowUserData {
    ptr, is_new, data := GetWindowUserData(window, T, true);
    data.callbacks = GetUserDataCallbacks(Window, T);
    if is_new {
        DeserializeUserData(window, data);
    }

    return ptr, is_new, data;
}

AddWindowUserData :: inline (window: *Window, str_id: string, $T: Type) -> *T, is_new: bool, *WindowUserData {
    ptr, is_new, data := GetWindowUserData(window, str_id, T, true);
    data.callbacks = GetUserDataCallbacks(Window, T);
    if is_new {
        DeserializeUserData(window, data);
    }

    return ptr, is_new, data;
}

AddWindowUserData :: inline (window: *Window, id: ID, $T: Type) -> *T, is_new: bool, *WindowUserData {
    ptr, is_new, data := GetWindowUserData(window, id, T, true);
    data.callbacks = GetUserDataCallbacks(Window, T);
    if is_new {
        DeserializeUserData(window, data);
    }

    return ptr, is_new, data;
}

AddWindowUserData :: (window: *Window, id: ID, size: int) -> *void, is_new: bool, *WindowUserData {
    ptr, is_new, data := GetWindowUserData(window, id, size, true);
    return ptr, is_new, data;
}

GetWindowUserData :: inline (window: *Window, $T: Type, create := false) -> *T, is_new: bool, *WindowUserData {
    ptr, is_new, data := GetWindowUserData(window, GetTypeID(T), T, create);
    return ptr, is_new, data;
}

GetWindowUserData :: inline (window: *Window, str_id: string, $T: Type, create := false) -> *T, is_new: bool, *WindowUserData {
    ptr, is_new, data := GetWindowUserData(window, GetID(str_id, false), T, create);
    return ptr, is_new, data;
}

GetWindowUserData :: inline (window: *Window, id: ID, $T: Type, create := false) -> *T, is_new: bool, *WindowUserData {
    ptr, is_new, data := GetWindowUserData(window, id, size_of(T), create);
    if is_new {
        Initialize(cast(*T, ptr));
    }

    return xx ptr, is_new, data;
}

GetWindowUserData :: (window: *Window, id: ID, size: int, create := false) -> *void, is_new: bool, *WindowUserData {
    for :AttachedUserData window {
        if it.id == id {
            return cast(*void, it + 1), false, it;
        }
    }

    if !create {
        return null, false, null;
    }

    ptr := alloc(size + size_of(WindowUserData) ,, context.omg.general_purpose_allocator);

    list_node := cast(*WindowUserData, ptr);
    list_node.* = .{};
    list_node.id = id;

    list_node.next = window.user_data;
    window.user_data = list_node;

    return cast(*void, list_node + 1), true, list_node;
}

/**
 * @brief Get the Window that has mouse focus.
 */
GetMouseFocusedWindow :: () -> *Window {
    for :Windows context.omg {
        if GetWindowFlags(it) & .HasMouseFocus {
            return it;
        }
    }

    return null;
}

/**
 * @brief Get a Window from a platform window handle.
 */
GetWindow :: (handle: PlatformWindowHandle) -> *Window {
    for :Windows context.omg {
        if it.platform_handle == handle {
            return it;
        }
    }

    return null;
}

/**
 * @brief Get a Window from an ID.
 */
GetWindow :: (id: ID) -> *Window {
    for :Windows context.omg {
        if it.id == id {
            return it;
        }
    }

    return null;
}

/**
 * @brief Get a Window from a string ID.
 */
GetWindow :: (str_id: string) -> *Window {
    id := GetID(str_id);
    for :Windows context.omg {
        if it.id == id {
            return it;
        }
    }

    return null;
}

/**
 * @brief Create a Window using a string ID and a platform window handle.
 */
CreateWindow :: (str_id: string, handle: PlatformWindowHandle) -> *Window {
    return CreateWindow(GetID(str_id), handle);
}

/**
 * @brief Create a Window using an ID and a platform window handle.
 */
CreateWindow :: (id: ID, handle: PlatformWindowHandle) -> *Window {
    assert(id != 0, "ID is 0");

    exists := false;
    id_collision := false;
    for :Windows context.omg {
        if it.platform_handle == handle {
            exists = true;
        }
        if it.id == id {
            id_collision = true;
        }
    }

    assert(!exists, "Window already exists for this platform window handle");
    assert(!id_collision, "Window with this ID already exists");

    w := New(Window);
    w.id = id;
    w.platform_handle = handle;
    w.next = context.omg.windows;
    if w.next {
        w.next.prev = w;
    }
    context.omg.windows = w;

    InitDrawList(*w.draw_list);

    if context.omg.platform_funcs.InitWindow {
        context.omg.platform_funcs.InitWindow(w);
    }
    if context.omg.renderer_funcs.InitWindow {
        context.omg.renderer_funcs.InitWindow(w);
    }

    return w;
}

/**
 * @brief Destroy the OMG window and its Nodes.
 *
 * Destroy the OMG window and its Nodes. Does not destroy the underlying platform window; this is the responsibility of the caller.
 */
DestroyWindow :: (window: *Window) {
    // Destroy user data
    for :AttachedUserData window {
        if it.callbacks && it.callbacks.destroy {
            it.callbacks.destroy(window, cast(*void, it + 1));
        }

        free(it ,, context.omg.general_purpose_allocator);
    }

    if window.prev {
        window.prev.next = window.next;
    }
    if window.next {
        window.next.prev = window.prev;
    }

    if context.omg.windows == window {
        context.omg.windows = window.next;
    }

    if context.omg.hovered_window == window {
        context.omg.hovered_window = null;
    }

    if context.omg.renderer_funcs.UninitWindow {
        context.omg.renderer_funcs.UninitWindow(window);
    }

    if context.omg.platform_funcs.UninitWindow {
        context.omg.platform_funcs.UninitWindow(window);
    }

    DestroyDrawList(*window.draw_list);

    if window.popup_root_node {
        FreeNode(window.popup_root_node);
    }

    if window.root_node {
        FreeNode(window.root_node);
    }

    free(window);
}

/**
 * @brief Convert a point from screen-space to window-space.
 */
ScreenToWindow :: (window: *Window, point: Vec2f) -> Vec2f {
    wx, wy := GetWindowPosition(window);

    return point - Vec2f.{xx wx, xx wy};
}

/**
 * @brief Convert a rectangle from screen-space to window-space.
 */
ScreenToWindow :: (window: *Window, rect: Vec4f) -> Vec4f {
    wx, wy := GetWindowPosition(window);

    return .{
        xy=rect.xy - Vec2f.{xx wx, xx wy},
        zw=rect.zw - Vec2f.{xx wx, xx wy},
    };
}

/**
 * @brief Convert a point from window-space to screen-space.
 */
WindowToScreen :: (window: *Window, point: Vec2f) -> Vec2f {
    wx, wy := GetWindowPosition(window);

    return point + Vec2f.{xx wx, xx wy};
}

/**
 * @brief Convert a rectangle from window-space to screen-space.
 */
WindowToScreen :: (window: *Window, rect: Vec4f) -> Vec4f {
    wx, wy := GetWindowPosition(window);

    return .{
        xy=rect.xy + Vec2f.{xx wx, xx wy},
        zw=rect.zw + Vec2f.{xx wx, xx wy},
    };
}

Init :: (platform_funcs: PlatformFunctions, renderer_funcs: RendererFunctions) {
    context.omg = New(Context);
    context.omg.platform_funcs = platform_funcs;
    context.omg.renderer_funcs = renderer_funcs;
    context.omg.general_purpose_allocator = context.allocator;
    context.omg.node_pool.allocator = context.allocator;
    set_allocators(*context.omg.node_text_pool, context.allocator);
    context.omg.node_text_allocator = .{pool_allocator_proc, *context.omg.node_text_pool};
    context.omg.node_user_data_recycle_bin.allocator = context.allocator;

    InitInput(*context.omg.input);

    InitSystemCursors();

    LoadDefaultFonts();

    SetupDefaultTheme(
        *g_default_theme_light,
        .{
            surface_color=MakeRGBA8(0.8, 0.8, 0.8, 1),
            accent_color=MakeRGBA8(0.3, 0.5, 0.8, 1),
            base_text_size=16,
        }
    );
    SetupDefaultTheme(
        *g_default_theme_dark,
        .{
            surface_color=MakeRGBA8(0.08, 0.08, 0.08, 1),
            accent_color=MakeRGBA8(0.3, 0.5, 0.8, 1),
            base_text_size=16,
        }
    );

    SetTheme(*g_default_theme_dark);

    InitDeserializer(*context.omg.deserializer);
    LoadStateFromFile();
} @Profile

Terminate :: () {
    SaveStateToFile();

    while context.omg.windows {
        DestroyWindow(context.omg.windows);
    }

    while context.omg.fonts {
        DestroyFont(context.omg.fonts);
    }

    // Destroy global user data
    for :AttachedUserData context.omg {
        if it.callbacks && it.callbacks.destroy {
            it.callbacks.destroy(cast(*void, it + 1));
        }

        free(it ,, context.omg.general_purpose_allocator);
    }

    // Destroy node user data
    for * node: context.omg.node_pool {
        for :AttachedUserData node {
            if it.callbacks && it.callbacks.destroy {
                it.callbacks.destroy(node, cast(*void, it + 1));
            }

            free(it ,, context.omg.general_purpose_allocator);
        }
    }

    // Destroy node user data in the recycle bin
    for context.omg.node_user_data_recycle_bin {
        data := it;
        while data {
            next := data.next;
            defer data = next;

            if data.callbacks && data.callbacks.destroy {
                data.callbacks.destroy(null, cast(*void, data + 1));
            }

            free(data ,, context.omg.general_purpose_allocator);
        }
    }

    HashMapFree(*context.omg.node_user_data_recycle_bin);

    array_reset(*context.omg.id_stack);
    array_reset(*context.omg.disabled_stack);
    array_reset(*context.omg.mouse_hovered_nodes);

    DestroyInput(*context.omg.input);
    DestroySystemCursors();

    release(*context.omg.node_text_pool);

    ResetDeserializer(*context.omg.deserializer);

    HashMapFree(*context.omg.nodes_by_id);
    bucket_array_reset(*context.omg.node_pool);

    free(context.omg);
    context.omg = null;
} @Profile

SetMouseFocus :: inline (node: *Node) {
    if context.omg.mouse_focused_node {
        context.omg.mouse_focused_node.state_flags &= ~.Focused;
    }

    context.omg.mouse_focused_node = node;

    if node {
        node.state_flags |= .Focused;
    }
}

HasMouseFocus :: inline (node: *Node) -> bool {
    return context.omg.mouse_focused_node == node;
}

SetScrollFocus :: inline (node: *Node) {
    context.omg.scroll_focused_node = node;
}

SetMouseCapture :: inline (node: *Node) {
    SetMouseCapture(node, .{});
}

SetMouseCapture :: inline (node: *Node, node_value: Vec4f) {
    if context.omg.mouse_capturing_node != node {
        context.omg.mouse_captured_at = GetMousePosition();
        context.omg.mouse_captured_node_value = node_value;
    }

    context.omg.mouse_capturing_node = node;
    context.omg.mouse_captured_this_frame = true;
}

IsCapturingMouse :: inline (node: *Node) -> bool {
    return context.omg.mouse_capturing_node == node;
}

/**
 * @brief Declare a new frame.
 */
NewFrame :: (delta_time: float) {
    FindMouseFocus :: (node: *Node) {
        omg := context.omg;

        if node.parent && MouseHitsNode(node) {
            array_add(*omg.mouse_hovered_nodes, node);
            omg.mouse_hovered_node = node;

            if !omg.mouse_capturing_node || omg.mouse_capturing_node == node {
                if node.flags & .Focusable {
                    omg.mouse_focused_node = node;
                }
                if node.flags & .Scrollable {
                    omg.scroll_focused_node = node;
                }
            }
        }

        for :Children node {
            FindMouseFocus(it);
        }
    }

    omg := context.omg;

    omg.frame_index += 1;
    omg.delta_time = delta_time;

    // Clear draw lists
    omg.num_vertices_last_frame = 0;
    omg.num_indices_last_frame = 0;
    for :Windows omg {
        omg.num_vertices_last_frame += it.draw_list.vertices.count;
        omg.num_indices_last_frame += it.draw_list.indices.count;

        ClearDrawList(*it.draw_list);
    }

    InputNewFrame(*omg.input);

    omg.hovered_window = GetMouseFocusedWindow();

    ProcessDockNodeSplitRequests();
    RemoveEmptyDockNodes();

    SetCursor(null);

    prev_mouse_hovered_node := omg.mouse_hovered_node;
    prev_mouse_focused_node := omg.mouse_focused_node;
    array_reset_keeping_memory(*omg.mouse_hovered_nodes);
    omg.mouse_hovered_node = null;
    omg.mouse_focused_node = null;
    omg.scroll_focused_node = null;

    for :Windows omg {
        it.hovered_area = .None;

        if omg.hovered_window && omg.hovered_window != it {
            continue;
        }

        if it.root_node {
            FindMouseFocus(it.root_node);
        }

        if it.popup_root_node {
            FindMouseFocus(it.popup_root_node);
        }
    }

    // Reset the text pool after performing mouse hit test, because the hit test reads the text
    reset(*omg.node_text_pool);

    for * omg.node_pool {
        it.text = ""; // Text pool has been reset so this points to invalid memory. Clear it.
        it.state_flags = (it.state_flags & .CurrentFrame) << (Num_Node_States - 1);
        it.interacting_mouse_buttons = (it.interacting_mouse_buttons & .CurrentFrame) << 3;
    }

    if omg.mouse_hovered_node && prev_mouse_hovered_node == omg.mouse_hovered_node {
        omg.mouse_hover_time += omg.delta_time;
    } else {
        omg.mouse_hover_time = 0;
    }

    if omg.mouse_focused_node && prev_mouse_focused_node == omg.mouse_focused_node {
        omg.mouse_focus_time += omg.delta_time;
    } else {
        omg.mouse_focus_time = 0;
    }

    for :Windows omg {
        if it.root_node {
            TouchNode(it.root_node);
        }
        if it.popup_root_node {
            TouchNode(it.popup_root_node);
        }
    }

    if omg.mouse_focused_node {
        omg.mouse_focused_node.state_flags |= .Focused;
    }
} @Profile

/**
 * @brief End and render the current frame, perform layout calculations and populate draw lists.
 */
Render :: () {
    omg := context.omg;
    omg.layout_time_last_frame = 0;
    omg.draw_time_last_frame = 0;
    omg.total_time_last_frame = 0;

    total_start := current_time_monotonic();

    if omg.id_stack.count > 0 {
        log_error("Mismatching number of push/pop for ID offset stack");
        omg.id_stack.count = 0;
    }

    if !omg.mouse_captured_this_frame {
        omg.mouse_capturing_node = null;

        if context.omg.platform_funcs.CaptureMouse {
            context.omg.platform_funcs.CaptureMouse(false);
        }
    } else {
        if context.omg.platform_funcs.CaptureMouse {
            context.omg.platform_funcs.CaptureMouse(true);
        }
    }
    omg.mouse_captured_this_frame = false;

    if omg.cursor_this_frame {
        if context.omg.platform_funcs.SetCursor {
            context.omg.platform_funcs.SetCursor(omg.cursor_this_frame);
        }
    } else {
        if context.omg.platform_funcs.SetCursor {
            context.omg.platform_funcs.SetCursor(GetSystemCursor(.Arrow));
        }
    }

    for * omg.node_pool {
        it.prev_frame_layout.size = it.size;
        it.prev_frame_layout.relative_position = it.relative_position;
        it.prev_frame_layout.absolute_position = it.rect.xy;

        it.layout = .{};
    }

    for :Windows omg {
        w, h := GetWindowSize(it);

        layout_start := current_time_monotonic();

        if it.root_node {
            SetSize(it.root_node, SizePx(xx w), SizePx(xx h));
            it.root_node.offset = .{};

            LayoutNodes(it.root_node);
        }

        if it.popup_root_node {
            SetLayout(it.popup_root_node, .None);
            SetChildAlign(it.popup_root_node, 0, 0);
            SetSize(it.popup_root_node, SizePx(xx w), SizePx(xx h));
            it.popup_root_node.offset = .{};
            it.popup_root_node.flags |= .SortChildren;

            LayoutNodes(it.popup_root_node);
        }

        layout_end := current_time_monotonic();
        omg.layout_time_last_frame += xx to_float64_seconds(layout_end - layout_start);

        draw_start := current_time_monotonic();

        if it.root_node {
            DrawNodes(*it.draw_list, it.root_node);
        }
        if it.popup_root_node {
            DrawNodes(*it.draw_list, it.popup_root_node);
        }

        draw_end := current_time_monotonic();
        omg.draw_time_last_frame += xx to_float64_seconds(draw_end - draw_start);
    }

    for * omg.node_pool {
        if it.last_used_on_frame != omg.frame_index {
            FreeNode(it, free_children=false);
        } else {
            it.tree_last_frame = it.tree;
        }
    }

    ResetInput(*omg.input);

    total_end := current_time_monotonic();
    omg.total_time_last_frame += xx to_float64_seconds(total_end - total_start);
} @Profile

LoadImageFromFile :: (filename: string) -> TextureHandle, width: u32, height: u32 {
    contents, ok := read_entire_file(filename);
    if !ok {
        return 0, 0, 0;
    }

    defer free(contents.data);

    handle, width, height := LoadImageFromFileContents(filename, contents);

    return handle, width, height;
} @Profile

LoadImageFromFileContents :: (filename: string, contents: string) -> TextureHandle, width: u32, height: u32 {
    if !context.omg.renderer_funcs.CreateRGBA8Texture {
        return 0, 0, 0;
    }

    w, h: s32;
    stbi_set_flip_vertically_on_load(0);
    data := stbi_load_from_memory(contents.data, xx contents.count, *w, *h, null, 4);
    if !data {
        log_error("Could not create cursor image");
        return 0, 0, 0;
    }

    defer stbi_image_free(data);

    handle := context.omg.renderer_funcs.CreateRGBA8Texture(tprint("Texture '%'", filename), data, xx w, xx h);

    return handle, xx w, xx h;
} @Profile

DestroyTexture :: inline (texture: TextureHandle) {
    if context.omg.renderer_funcs.DestroyTexture {
        context.omg.renderer_funcs.DestroyTexture(texture);
    }
}

EmbedFileContents :: (filename: string, location := #caller_location) -> string {
    absolute_filename := sprint("%/%", #filepath, filename);
    contents, ok := read_entire_file(absolute_filename);

    if !ok {
        #import "Compiler";
        compiler_report(sprint("Could not read file '%'", absolute_filename), loc=location);
    }

    return xx add_global_data(xx contents, .READ_ONLY);
}
