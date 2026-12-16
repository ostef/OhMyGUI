+++
title = 'Widgets/subwindow.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [GlobalSubwindowsData](/files/file_Widgets_subwindow_jai#globalsubwindowsdata_135829218497776) |  |
| [SubwindowData](/files/file_Widgets_subwindow_jai#subwindowdata_135829218476576) |  |
| [SubwindowStyle](/files/file_Widgets_subwindow_jai#subwindowstyle_135829218493376) |  |
| [SubwindowTitleBarStateStyle](/files/file_Widgets_subwindow_jai#subwindowtitlebarstatestyle_135829218482176) |  |
| [SubwindowTitleBarStyle](/files/file_Widgets_subwindow_jai#subwindowtitlebarstyle_135829218491376) |  |

Enums:

| Name | Brief Description |
| - | - |
| [ResizeHandle](/files/file_Widgets_subwindow_jai#resizehandle_135829219250240) |  |
| [SubwindowFlags](/files/file_Widgets_subwindow_jai#subwindowflags_135829219250816) |  |

Functions:

| Name | Brief Description |
| - | - |
| [GetGlobalSubwindowsData](/files/file_Widgets_subwindow_jai#getglobalsubwindowsdata_135829219130112) |  |
| [GetSubwindowData](/files/file_Widgets_subwindow_jai#getsubwindowdata_135829219129904) |  |
| [GetSubwindowTitleBar](/files/file_Widgets_subwindow_jai#getsubwindowtitlebar_135829219129488) |  |
| [Subwindow](/files/file_Widgets_subwindow_jai#subwindow_135829220289152) | Dockable subwindow widget. |
| [SubwindowResizeBehavior](/files/file_Widgets_subwindow_jai#subwindowresizebehavior_135829220274384) |  |
| [SubwindowResizeHandles](/files/file_Widgets_subwindow_jai#subwindowresizehandles_135829219129696) |  |
| [SubwindowTitleBar](/files/file_Widgets_subwindow_jai#subwindowtitlebar_135829220274592) |  |


## Structs
### GlobalSubwindowsData {#globalsubwindowsdata_135829218497776}

Members:
| Name | Type | Description |
| - | -: | - |
| entries | [..] SubwindowData |  |
| subwindow_spawn_position_cursors | HashMap(Key=*Window, Value=Vector2) |  |

**Subtypes:**


### SubwindowData {#subwindowdata_135829218476576}

Members:
| Name | Type | Description |
| - | -: | - |
| id | u64 |  |
| position | Vector2 |  |
| size | Vector2 |  |
| wants_close | bool |  |
| wants_collapse | bool |  |
| wants_expand | bool |  |
| collapsed | bool |  |
| was_docked | bool |  |
| was_undocked_using_mouse | bool |  |

### SubwindowStyle {#subwindowstyle_135829218493376}

Members:
| Name | Type | Description |
| - | -: | - |
| title_bar | SubwindowTitleBarStyle |  |
| background | BoxStyle |  |
| docked_background | BoxStyle |  |
| vertical_scrollbar | ScrollbarStyle |  |
| horizontal_scrollbar | ScrollbarStyle |  |
| resize_handle_size | float32 |  |
| resize_handle_inset | float32 |  |
| corner_resize_handle_size | float32 |  |

### SubwindowTitleBarStateStyle {#subwindowtitlebarstatestyle_135829218482176}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| text | TextStyle |  |
| text_align | Vector2 |  |
| cursor | *void |  |

### SubwindowTitleBarStyle {#subwindowtitlebarstyle_135829218491376}

Members:
| Name | Type | Description |
| - | -: | - |
| _ | StateStyle(T=SubwindowTitleBarStateStyle) |  |
| button_size | float32 |  |
| collapse_button | StateStyle(T=ButtonStateStyle) |  |
| close_button | StateStyle(T=ButtonStateStyle) |  |

## Enums
### ResizeHandle {#resizehandle_135829219250240}

Values:
| Name | Description |
| - | - |
| Top |  |
| Bottom |  |
| Left |  |
| Right |  |
| TopLeft |  |
| TopRight |  |
| BottomLeft |  |
| BottomRight |  |

### SubwindowFlags {#subwindowflags_135829219250816}

Values:
| Name | Description |
| - | - |
| NoScrollbar |  |
| NoScroll |  |
| NoTitleBar |  |
| NoClose |  |
| NoCollapse |  |
| NoResize |  |
| NoMove |  |
| NoMoveFromBackground |  |
| NoDocking |  |
| NoVerticalScrollbar |  |
| NoHorizontalScrollbar |  |
| NoVerticalScroll |  |
| NoHorizontalScroll |  |

## Functions
### GetGlobalSubwindowsData {#getglobalsubwindowsdata_135829219130112}
```jai
GetGlobalSubwindowsData :: () -> *GlobalSubwindowsData
```

### GetSubwindowData {#getsubwindowdata_135829219129904}
```jai
GetSubwindowData :: (id: ID) -> *SubwindowData, is_new: bool
```

### GetSubwindowTitleBar {#getsubwindowtitlebar_135829219129488}
```jai
GetSubwindowTitleBar :: (node: *Node) -> *Node
```

### Subwindow {#subwindow_135829220289152}
```jai
Subwindow :: (
    window: *Window,
    title: string,
    str_id: string,
    opened: *bool = null,
    initial_size: Vec2f = .{300,300},
    min_size: Vec2f = .{32,32},
    flags: SubwindowFlags = 0,
    style: *SubwindowStyle = null
) -> content: *Node, menu_container: *Node, subwindow: *Node
```

Dockable subwindow widget. The subwindow can be moved, resized, collapsed or closed unless specified otherwise. It creates a container for an optional menu area below the title bar as well as a content node that is scrollable using the mouse wheel and scrollbars.

**Returns:** The root node of the subwindow, where data is attached.

### SubwindowResizeBehavior {#subwindowresizebehavior_135829220274384}
```jai
SubwindowResizeBehavior :: (subwindow: *Node, handle: *Node, min_size: Vec2f, avail_area: Vec4f, direction: ResizeHandle)
```

### SubwindowResizeHandles {#subwindowresizehandles_135829219129696}
```jai
SubwindowResizeHandles :: (data: *SubwindowData, subwindow: *Node, min_size: Vec2f, style: *SubwindowStyle) -> *Node
```

### SubwindowTitleBar {#subwindowtitlebar_135829220274592}
```jai
SubwindowTitleBar :: (
    data: *SubwindowData,
    subwindow: *Node,
    parent: *Node,
    title: string,
    flags: SubwindowFlags,
    style: *SubwindowTitleBarStyle
) -> *Node
```

