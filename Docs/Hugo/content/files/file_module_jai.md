+++
title = 'module.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [Context](/files/file_module_jai#context_135829218498976) | Global OhMyGUI context. |
| [PlatformFunctions](/files/file_module_jai#platformfunctions_135829218472176) | Hooks for platform layer implementation. |
| [RendererFunctions](/files/file_module_jai#rendererfunctions_135829218470176) | Hooks for renderer layer implementation. |
| [Window](/files/file_module_jai#window_135829218469776) | OS window. |

Enums:

| Name | Brief Description |
| - | - |
| [PlatformWindowFlags](/files/file_module_jai#platformwindowflags_135829219256864) |  |
| [WindowArea](/files/file_module_jai#windowarea_135829219255424) |  |

Functions:

| Name | Brief Description |
| - | - |
| [AddGlobalUserData](/files/file_module_jai#addglobaluserdata_135829220257120) |  |
| [AddGlobalUserData](/files/file_module_jai#addglobaluserdata_135829220293312) |  |
| [AddGlobalUserData](/files/file_module_jai#addglobaluserdata_135829220293520) |  |
| [AddGlobalUserData](/files/file_module_jai#addglobaluserdata_135829220293728) |  |
| [CreateWindow](/files/file_module_jai#createwindow_135829220257744) | Create a Window using a string ID and a platform window handle. |
| [CreateWindow](/files/file_module_jai#createwindow_135829220257536) | Create a Window using an ID and a platform window handle. |
| [DestroyTexture](/files/file_module_jai#destroytexture_135829220254416) |  |
| [DestroyWindow](/files/file_module_jai#destroywindow_135829220257328) | Destroy the OMG window and its Nodes. |
| [DisableCustomWindowDecorations](/files/file_module_jai#disablecustomwindowdecorations_135829220261072) |  |
| [EmbedFileContents](/files/file_module_jai#embedfilecontents_135829220254208) |  |
| [EnableCustomWindowDecorations](/files/file_module_jai#enablecustomwindowdecorations_135829220261280) |  |
| [Fonts](/files/file_module_jai#fonts_135829220292688) | Iterate over the fonts. |
| [GetClipboardText](/files/file_module_jai#getclipboardtext_135829220259616) |  |
| [GetGlobalUserData](/files/file_module_jai#getglobaluserdata_135829220294144) |  |
| [GetGlobalUserData](/files/file_module_jai#getglobaluserdata_135829220294352) |  |
| [GetGlobalUserData](/files/file_module_jai#getglobaluserdata_135829220256912) |  |
| [GetGlobalUserData](/files/file_module_jai#getglobaluserdata_135829220293936) |  |
| [GetMouseFocusedWindow](/files/file_module_jai#getmousefocusedwindow_135829220258576) | Get the Window that has mouse focus. |
| [GetTheme](/files/file_module_jai#gettheme_135829220258992) |  |
| [GetWindow](/files/file_module_jai#getwindow_135829220258368) | Get a Window from a platform window handle. |
| [GetWindow](/files/file_module_jai#getwindow_135829220257952) | Get a Window from a string ID. |
| [GetWindow](/files/file_module_jai#getwindow_135829220258160) | Get a Window from an ID. |
| [GetWindowFlags](/files/file_module_jai#getwindowflags_135829220286656) |  |
| [GetWindowPosition](/files/file_module_jai#getwindowposition_135829220260448) |  |
| [GetWindowSize](/files/file_module_jai#getwindowsize_135829220260032) |  |
| [GetWindowTitle](/files/file_module_jai#getwindowtitle_135829220260864) |  |
| [HasClipboardText](/files/file_module_jai#hasclipboardtext_135829220259200) |  |
| [HasMouseFocus](/files/file_module_jai#hasmousefocus_135829220256080) |  |
| [Init](/files/file_module_jai#init_135829220256704) |  |
| [IsCapturingMouse](/files/file_module_jai#iscapturingmouse_135829220255456) |  |
| [LoadImageFromFile](/files/file_module_jai#loadimagefromfile_135829220254832) |  |
| [LoadImageFromFileContents](/files/file_module_jai#loadimagefromfilecontents_135829220254624) |  |
| [NewFrame](/files/file_module_jai#newframe_135829220255248) | Declare a new frame. |
| [Render](/files/file_module_jai#render_135829220255040) | End and render the current frame, perform layout calculations and populate draw lists. |
| [ScreenToWindow](/files/file_module_jai#screentowindow_135829220263360) | Convert a point from screen-space to window-space. |
| [ScreenToWindow](/files/file_module_jai#screentowindow_135829220268144) | Convert a rectangle from screen-space to window-space. |
| [SetClipboardText](/files/file_module_jai#setclipboardtext_135829220259408) |  |
| [SetMouseCapture](/files/file_module_jai#setmousecapture_135829220255664) |  |
| [SetMouseCapture](/files/file_module_jai#setmousecapture_135829220267728) |  |
| [SetMouseFocus](/files/file_module_jai#setmousefocus_135829220256288) |  |
| [SetScrollFocus](/files/file_module_jai#setscrollfocus_135829220255872) |  |
| [SetTheme](/files/file_module_jai#settheme_135829220258784) |  |
| [SetWindowPosition](/files/file_module_jai#setwindowposition_135829220260240) |  |
| [SetWindowSize](/files/file_module_jai#setwindowsize_135829220259824) |  |
| [SetWindowTitle](/files/file_module_jai#setwindowtitle_135829220260656) |  |
| [Terminate](/files/file_module_jai#terminate_135829220256496) |  |
| [UserData](/files/file_module_jai#userdata_135829220293104) | Iterate over the user data attached to the context. |
| [WindowToScreen](/files/file_module_jai#windowtoscreen_135829220263152) | Convert a point from window-space to screen-space. |
| [WindowToScreen](/files/file_module_jai#windowtoscreen_135829220267936) | Convert a rectangle from window-space to screen-space. |
| [Windows](/files/file_module_jai#windows_135829220292896) | Iterate over the Windows. |


## Structs
### Context {#context_135829218498976}
Global OhMyGUI context.

Members:
| Name | Type | Description |
| - | -: | - |
| frame_index | u32 |  |
| delta_time | float32 |  |
| layout_time_last_frame | float32 | Time taken in seconds for the layout last frame. |
| draw_time_last_frame | float32 | Time taken in seconds for drawing on the CPU last frame. |
| total_time_last_frame | float32 | Time taken in seconds to render (layout, drawing, bookkeeping) last frame. |
| num_vertices_last_frame | s64 | Number of vertices drawn last frame. |
| num_indices_last_frame | s64 | Number of indices drawn last frame. |
| platform_data | *void |  |
| platform_funcs | PlatformFunctions |  |
| renderer_data | *void |  |
| renderer_funcs | RendererFunctions |  |
| default_draw_node | procedure (*DrawList, *Node) -> bool | Global default Node draw function. |
| general_purpose_allocator | Allocator | Allocator used for non temporary things. Initialized to the context's allocator. |
| node_text_pool | Pool | Pool used to allocate text for Nodes. Reset in NewFrame after mouse hit tests has been performed. |
| node_text_allocator | Allocator | Allocator used to allocate text for Nodes. |
| mouse_wheel_multiplier | float32 | Multiplier value for the mouse wheel. |
| input | InputContext |  |
| cursor_this_frame | *void |  |
| windows | *Window | Linked list of windows. |
| hovered_window | *Window | Window under the mouse in the current frame. |
| fonts | *Font | Linked list of loaded fonts. |
| font_id_counter | u16 |  |
| node_pool | Bucket_Array(type=Node, items_per_bucket=300) |  |
| nodes_by_id | HashMap(Key=u64, Value=*Node) |  |
| user_data | *NodeUserData | Global attached user data list. |
| node_user_data_recycle_bin | HashMap(Key=u64, Value=*NodeUserData) | Node user data to be recycled. |
| theme | *Theme | Active theme. |
| id_stack | [..] u64 | Stack of IDs. The top of the stack is used as a seed for `GetID`. |
| disabled_stack | [..] bool |  |
| global_polygon_resolution | float32 | Global polygon resolution multiplier. |
| anti_alias_margin | float32 | Margin used for anti-aliasing. Drawings are anti-aliased with additional polygons at the edges of shapes. |
| mouse_hovered_nodes | [..] *Node | All the nodes under the mouse in the current frame. |
| mouse_hovered_node | *Node | Node directly under the mouse in the current frame. |
| mouse_hover_time | float32 |  |
| mouse_focused_node | *Node |  |
| mouse_focus_time | float32 |  |
| mouse_capturing_node | *Node |  |
| mouse_captured_this_frame | bool |  |
| mouse_captured_at | Vector2 |  |
| mouse_captured_node_value | Vector4 | Value that nodes can specify upon capturing the mouse. |
| scroll_focused_node | *Node |  |
| deserializer | Deserializer |  |

### PlatformFunctions {#platformfunctions_135829218472176}
Hooks for platform layer implementation.

Members:
| Name | Type | Description |
| - | -: | - |
| InitWindow | procedure (*Window) |  |
| UninitWindow | procedure (*Window) |  |
| EnableCustomWindowDecorations | procedure (*Window) -> bool |  |
| DisableCustomWindowDecorations | procedure (*Window) |  |
| GetWindowTitle | procedure (*Window) -> string |  |
| SetWindowTitle | procedure (*Window, string) |  |
| GetWindowPosition | procedure (*Window) -> (s64, s64) |  |
| SetWindowPosition | procedure (*Window, s64, s64) |  |
| GetWindowSize | procedure (*Window) -> (s64, s64) |  |
| SetWindowSize | procedure (*Window, s64, s64) |  |
| GetWindowFlags | procedure (*Window) -> PlatformWindowFlags |  |
| GetMousePosition | procedure () -> (s64, s64) |  |
| CaptureMouse | procedure (bool) |  |
| SetCursor | procedure (*void) |  |
| CreateRGBA8Cursor | procedure (*void, u32, u32, float32, float32) -> *void |  |
| CreateSystemCursor | procedure (SystemCursor) -> *void |  |
| DestroyCursor | procedure (*void) |  |
| GetClipboardText | procedure () -> string |  |
| SetClipboardText | procedure (string) |  |
| HasClipboardText | procedure () -> bool |  |

### RendererFunctions {#rendererfunctions_135829218470176}
Hooks for renderer layer implementation.

Members:
| Name | Type | Description |
| - | -: | - |
| InitWindow | procedure (*Window) |  |
| UninitWindow | procedure (*Window) |  |
| CreateR8Texture | procedure (string, *void, u32, u32) -> u64 |  |
| CreateRGBA8Texture | procedure (string, *void, u32, u32) -> u64 |  |
| DestroyTexture | procedure (u64) |  |

### Window {#window_135829218469776}
Contains data for an OS window like the root Node, the popup root Node, the DrawList etc. The application is responsible for creating and destroying the underlying OS window as well as this OMG Window data, OhMyGUI does not manage the lifetime of windows.

Members:
| Name | Type | Description |
| - | -: | - |
| id | u64 |  |
| platform_handle | *void |  |
| prev | *Window |  |
| next | *Window |  |
| has_custom_decorations | bool |  |
| hovered_area | WindowArea | What part of the OS window is hovered. Only used when custom window decorations are enabled. |
| root_node | *Node |  |
| popup_root_node | *Node |  |
| draw_list | DrawList |  |
| platform_data | *void | Platform implementation specific data |
| renderer_data | *void | Renderer implementation specific data |

## Enums
### PlatformWindowFlags {#platformwindowflags_135829219256864}

Values:
| Name | Description |
| - | - |
| HasInputFocus |  |
| HasMouseFocus |  |
| Minimized |  |
| Maximized |  |
| Resizable |  |

### WindowArea {#windowarea_135829219255424}

Values:
| Name | Description |
| - | - |
| None |  |
| Draggable |  |

## Functions
### AddGlobalUserData {#addglobaluserdata_135829220257120}
```jai
AddGlobalUserData :: (id: ID, size: int) -> *void, is_new: bool, *NodeUserData
```

### AddGlobalUserData {#addglobaluserdata_135829220293312}
```jai
AddGlobalUserData :: inline ($T: Type) -> *T, is_new: bool, *NodeUserData
```

### AddGlobalUserData {#addglobaluserdata_135829220293520}
```jai
AddGlobalUserData :: inline (str_id: string, $T: Type) -> *T, is_new: bool, *NodeUserData
```

### AddGlobalUserData {#addglobaluserdata_135829220293728}
```jai
AddGlobalUserData :: inline (id: ID, $T: Type) -> *T, is_new: bool, *NodeUserData
```

### CreateWindow {#createwindow_135829220257744}
```jai
CreateWindow :: (str_id: string, handle: PlatformWindowHandle) -> *Window
```

Create a Window using a string ID and a platform window handle.

### CreateWindow {#createwindow_135829220257536}
```jai
CreateWindow :: (id: ID, handle: PlatformWindowHandle) -> *Window
```

Create a Window using an ID and a platform window handle.

### DestroyTexture {#destroytexture_135829220254416}
```jai
DestroyTexture :: inline (texture: TextureHandle)
```

### DestroyWindow {#destroywindow_135829220257328}
```jai
DestroyWindow :: (window: *Window)
```

Destroy the OMG window and its Nodes. Does not destroy the underlying platform window; this is the responsibility of the caller.

### DisableCustomWindowDecorations {#disablecustomwindowdecorations_135829220261072}
```jai
DisableCustomWindowDecorations :: inline (window: *Window)
```

### EmbedFileContents {#embedfilecontents_135829220254208}
```jai
EmbedFileContents :: (filename: string, location := #caller_location) -> string
```

### EnableCustomWindowDecorations {#enablecustomwindowdecorations_135829220261280}
```jai
EnableCustomWindowDecorations :: inline (window: *Window) -> bool
```

### Fonts {#fonts_135829220292688}
```jai
Fonts :: (ctx: *Context, body: Code, flags: For_Flags)
```

Iterate over the fonts.

### GetClipboardText {#getclipboardtext_135829220259616}
```jai
GetClipboardText :: inline () -> string
```

### GetGlobalUserData {#getglobaluserdata_135829220294144}
```jai
GetGlobalUserData :: inline (str_id: string, $T: Type, create := false) -> *T, is_new: bool, *NodeUserData
```

### GetGlobalUserData {#getglobaluserdata_135829220294352}
```jai
GetGlobalUserData :: inline (id: ID, $T: Type, create := false) -> *T, is_new: bool, *NodeUserData
```

### GetGlobalUserData {#getglobaluserdata_135829220256912}
```jai
GetGlobalUserData :: (id: ID, size: int, create := false) -> *void, is_new: bool, *NodeUserData
```

### GetGlobalUserData {#getglobaluserdata_135829220293936}
```jai
GetGlobalUserData :: inline ($T: Type, create := false) -> *T, is_new: bool, *NodeUserData
```

### GetMouseFocusedWindow {#getmousefocusedwindow_135829220258576}
```jai
GetMouseFocusedWindow :: () -> *Window
```

Get the Window that has mouse focus.

### GetTheme {#gettheme_135829220258992}
```jai
GetTheme :: inline () -> *Theme
```

### GetWindow {#getwindow_135829220258368}
```jai
GetWindow :: (handle: PlatformWindowHandle) -> *Window
```

Get a Window from a platform window handle.

### GetWindow {#getwindow_135829220257952}
```jai
GetWindow :: (str_id: string) -> *Window
```

Get a Window from a string ID.

### GetWindow {#getwindow_135829220258160}
```jai
GetWindow :: (id: ID) -> *Window
```

Get a Window from an ID.

### GetWindowFlags {#getwindowflags_135829220286656}
```jai
GetWindowFlags :: inline (window: *Window) -> PlatformWindowFlags
```

### GetWindowPosition {#getwindowposition_135829220260448}
```jai
GetWindowPosition :: inline (window: *Window) -> int, int
```

### GetWindowSize {#getwindowsize_135829220260032}
```jai
GetWindowSize :: inline (window: *Window) -> int, int
```

### GetWindowTitle {#getwindowtitle_135829220260864}
```jai
GetWindowTitle :: inline (window: *Window) -> string
```

### HasClipboardText {#hasclipboardtext_135829220259200}
```jai
HasClipboardText :: inline () -> bool
```

### HasMouseFocus {#hasmousefocus_135829220256080}
```jai
HasMouseFocus :: inline (node: *Node) -> bool
```

### Init {#init_135829220256704}
```jai
Init :: (platform_funcs: PlatformFunctions, renderer_funcs: RendererFunctions)
```

### IsCapturingMouse {#iscapturingmouse_135829220255456}
```jai
IsCapturingMouse :: inline (node: *Node) -> bool
```

### LoadImageFromFile {#loadimagefromfile_135829220254832}
```jai
LoadImageFromFile :: (filename: string) -> TextureHandle, width: u32, height: u32
```

### LoadImageFromFileContents {#loadimagefromfilecontents_135829220254624}
```jai
LoadImageFromFileContents :: (filename: string, contents: string) -> TextureHandle, width: u32, height: u32
```

### NewFrame {#newframe_135829220255248}
```jai
NewFrame :: (delta_time: float)
```

Declare a new frame.

### Render {#render_135829220255040}
```jai
Render :: ()
```

End and render the current frame, perform layout calculations and populate draw lists.

### ScreenToWindow {#screentowindow_135829220263360}
```jai
ScreenToWindow :: (window: *Window, point: Vec2f) -> Vec2f
```

Convert a point from screen-space to window-space.

### ScreenToWindow {#screentowindow_135829220268144}
```jai
ScreenToWindow :: (window: *Window, rect: Vec4f) -> Vec4f
```

Convert a rectangle from screen-space to window-space.

### SetClipboardText {#setclipboardtext_135829220259408}
```jai
SetClipboardText :: inline (text: string)
```

### SetMouseCapture {#setmousecapture_135829220255664}
```jai
SetMouseCapture :: inline (node: *Node)
```

### SetMouseCapture {#setmousecapture_135829220267728}
```jai
SetMouseCapture :: inline (node: *Node, node_value: Vec4f)
```

### SetMouseFocus {#setmousefocus_135829220256288}
```jai
SetMouseFocus :: inline (node: *Node)
```

### SetScrollFocus {#setscrollfocus_135829220255872}
```jai
SetScrollFocus :: inline (node: *Node)
```

### SetTheme {#settheme_135829220258784}
```jai
SetTheme :: inline (theme: *Theme)
```

### SetWindowPosition {#setwindowposition_135829220260240}
```jai
SetWindowPosition :: inline (window: *Window, x: int, y: int)
```

### SetWindowSize {#setwindowsize_135829220259824}
```jai
SetWindowSize :: inline (window: *Window, width: int, height: int)
```

### SetWindowTitle {#setwindowtitle_135829220260656}
```jai
SetWindowTitle :: inline (window: *Window, title: string)
```

### Terminate {#terminate_135829220256496}
```jai
Terminate :: ()
```

### UserData {#userdata_135829220293104}
```jai
UserData :: (ctx: *Context, body: Code, flags: For_Flags)
```

Iterate over the user data attached to the context.

### WindowToScreen {#windowtoscreen_135829220263152}
```jai
WindowToScreen :: (window: *Window, point: Vec2f) -> Vec2f
```

Convert a point from window-space to screen-space.

### WindowToScreen {#windowtoscreen_135829220267936}
```jai
WindowToScreen :: (window: *Window, rect: Vec4f) -> Vec4f
```

Convert a rectangle from window-space to screen-space.

### Windows {#windows_135829220292896}
```jai
Windows :: (ctx: *Context, body: Code, flags: For_Flags)
```

Iterate over the Windows.

