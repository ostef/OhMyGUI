+++
title = 'Widgets/widgets.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [ClickableTextStateStyle](/files/file_Widgets_widgets_jai#clickabletextstatestyle_135829218484976) |  |
| [ContainerStyle](/files/file_Widgets_widgets_jai#containerstyle_135829218496576) |  |
| [LabelAndContentStyle](/files/file_Widgets_widgets_jai#labelandcontentstyle_135829218485376) |  |
| [ProgressBarStyle](/files/file_Widgets_widgets_jai#progressbarstyle_135829218483776) |  |
| [SeparatorStyle](/files/file_Widgets_widgets_jai#separatorstyle_135829218484576) |  |
| [TooltipStyle](/files/file_Widgets_widgets_jai#tooltipstyle_135829218484176) |  |

Enums:

| Name | Brief Description |
| - | - |
| [ArrowDirection](/files/file_Widgets_widgets_jai#arrowdirection_135829219253696) |  |
| [ContainerFlags](/files/file_Widgets_widgets_jai#containerflags_135829219254560) |  |
| [TextFlags](/files/file_Widgets_widgets_jai#textflags_135829219254272) | Flags for the text widgets |

Functions:

| Name | Brief Description |
| - | - |
| [Arrow](/files/file_Widgets_widgets_jai#arrow_135829220278960) | Triangular arrow widget. |
| [Chevron](/files/file_Widgets_widgets_jai#chevron_135829220278752) | Chevron widget. |
| [ClickableText](/files/file_Widgets_widgets_jai#clickabletext_135829221087040) | Clickable text widget with string formatting. |
| [Container](/files/file_Widgets_widgets_jai#container_135829220279168) | Container widget that can be scrolled via the mouse wheel or scrollbars. |
| [DragBehavior](/files/file_Widgets_widgets_jai#dragbehavior_135829220289360) | Perform mouse drag interaction logic for a Node. |
| [DrawArrow](/files/file_Widgets_widgets_jai#drawarrow_135829220237360) | Draw a rotated triangular arrow. |
| [DrawChevron](/files/file_Widgets_widgets_jai#drawchevron_135829220237152) | Draw a rotated chevron. |
| [FocusTooltip](/files/file_Widgets_widgets_jai#focustooltip_135829220238192) | Show a tooltip widget with text when the Node has been hovered for a certain amount of time. |
| [FocusTooltip](/files/file_Widgets_widgets_jai#focustooltip_135829220238400) | Show a tooltip widget when the Node has been hovered for a certain amount of time. |
| [HorizontalSeparator](/files/file_Widgets_widgets_jai#horizontalseparator_135829220239440) | Horizontal separator line. |
| [HorizontalSeparatorText](/files/file_Widgets_widgets_jai#horizontalseparatortext_135829220239232) | Horizontal separator line with formatted text. |
| [Image](/files/file_Widgets_widgets_jai#image_135829220289568) | Image widget. |
| [LabelAndContent](/files/file_Widgets_widgets_jai#labelandcontent_135829220240064) | Container widget for label followed by content. |
| [ProgressBar](/files/file_Widgets_widgets_jai#progressbar_135829220237568) | Progress bar widget. |
| [ScrollBehavior](/files/file_Widgets_widgets_jai#scrollbehavior_135829220261904) | Capture mouse wheel for a Node. |
| [ScrollViewBehavior](/files/file_Widgets_widgets_jai#scrollviewbehavior_135829220280416) | Perform mouse wheel scroll interaction logic for a Node. |
| [ScrollViewBehavior](/files/file_Widgets_widgets_jai#scrollviewbehavior_135829220280208) | Perform mouse wheel scroll interaction logic for a Node. |
| [Separator](/files/file_Widgets_widgets_jai#separator_135829220239648) | Separator line. Horizontal or vertical depending on the parent layout. |
| [SetContentScroll](/files/file_Widgets_widgets_jai#setcontentscroll_135829220281456) | Set scroll value, clamped by the content size |
| [SetContentScrollX](/files/file_Widgets_widgets_jai#setcontentscrollx_135829220237984) | Set scroll value, clamped by the content size |
| [SetContentScrollY](/files/file_Widgets_widgets_jai#setcontentscrolly_135829220237776) | Set scroll value, clamped by the content size |
| [Spacing](/files/file_Widgets_widgets_jai#spacing_135829220239856) |  |
| [Text](/files/file_Widgets_widgets_jai#text_135829220279376) | Text widget with string formatting. |
| [Tooltip](/files/file_Widgets_widgets_jai#tooltip_135829220238816) | Tooltip widget over all the other elements. |
| [Tooltip](/files/file_Widgets_widgets_jai#tooltip_135829220238608) | Tooltip widget with text contents. |
| [VerticalSeparator](/files/file_Widgets_widgets_jai#verticalseparator_135829220239024) | Vertical separator line. |


## Structs
### ClickableTextStateStyle {#clickabletextstatestyle_135829218484976}

Members:
| Name | Type | Description |
| - | -: | - |
| text | TextStyle |  |
| cursor | *void |  |

### ContainerStyle {#containerstyle_135829218496576}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| horizontal_scrollbar | ScrollbarStyle |  |
| vertical_scrollbar | ScrollbarStyle |  |

### LabelAndContentStyle {#labelandcontentstyle_135829218485376}

Members:
| Name | Type | Description |
| - | -: | - |
| padding | Vec4b |  |
| child_gap | Vec2b |  |
| child_align | Vector2 |  |
| text | TextStyle |  |
| text_fill | float32 |  |

### ProgressBarStyle {#progressbarstyle_135829218483776}

Members:
| Name | Type | Description |
| - | -: | - |
| height | float32 |  |
| background | BoxStyle |  |
| fill | BoxStyle |  |

### SeparatorStyle {#separatorstyle_135829218484576}

Members:
| Name | Type | Description |
| - | -: | - |
| color_start | RGBA8 |  |
| color_end | RGBA8 |  |
| thickness | float32 |  |
| spacing | float32 |  |
| padding | Vec4b |  |
| text_gap | s8 |  |
| text_padding | float32 |  |
| text_offset | float32 |  |
| text_align | float32 |  |
| text | TextStyle |  |

### TooltipStyle {#tooltipstyle_135829218484176}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| text | TextStyle |  |

## Enums
### ArrowDirection {#arrowdirection_135829219253696}

Values:
| Name | Description |
| - | - |
| Up |  |
| Down |  |
| Left |  |
| Right |  |

### ContainerFlags {#containerflags_135829219254560}

Values:
| Name | Description |
| - | - |
| Scroll |  |
| Scollbar |  |
| NoBackground |  |
| ScrollX |  |
| ScrollY |  |
| ScrollbarX |  |
| ScrollbarY |  |

### TextFlags {#textflags_135829219254272}
Flags for the text widgets

Values:
| Name | Description |
| - | - |
| Wrap | Wrap the text when it goes outside the node width. |
| Justify | When wrapping text, stretch the spaces between words so that wrapped lines span the full node width. |

## Functions
### Arrow {#arrow_135829220278960}
```jai
Arrow :: (parent: *Node, width: Size1D, height: Size1D, direction: ArrowDirection, color: RGBA8, location := #caller_location) -> *Node
```

Triangular arrow widget.

### Chevron {#chevron_135829220278752}
```jai
Chevron :: (parent: *Node, width: Size1D, height: Size1D, direction: ArrowDirection, color: RGBA8, location := #caller_location) -> *Node
```

Chevron widget.

### ClickableText {#clickabletext_135829221087040}
```jai
ClickableText :: (parent: *Node, fmt_str: string, args: ..Any, style: *ClickableTextStyle = null, location := #caller_location) -> clicked: bool, double_clicked: bool, *Node
```

Clickable text widget with string formatting.

### Container {#container_135829220279168}
```jai
Container :: (parent: *Node, width: Size1D, height: Size1D, flags: ContainerFlags = 0, style: *ContainerStyle = null, location := #caller_location) -> contents: *Node, container: *Node
```

Container widget that can be scrolled via the mouse wheel or scrollbars.

### DragBehavior {#dragbehavior_135829220289360}
```jai
DragBehavior :: (target: *Node, node: *Node, avail_area := Vec4f.{-FLOAT32_INFINITY,-FLOAT32_INFINITY,FLOAT32_INFINITY,FLOAT32_INFINITY}) -> ButtonResult,  delta: Vec2f
```

Perform mouse drag interaction logic for a Node.

### DrawArrow {#drawarrow_135829220237360}
```jai
DrawArrow :: (draw_list: *DrawList, node: *Node, rotation: float) -> bool
```

Draw a rotated triangular arrow. Use #bake_arguments with a constant rotation to make this into a Node draw function.

### DrawChevron {#drawchevron_135829220237152}
```jai
DrawChevron :: (draw_list: *DrawList, node: *Node, rotation: float) -> bool
```

Draw a rotated chevron. Use #bake_arguments with a constant rotation to make this into a Node draw function.

### FocusTooltip {#focustooltip_135829220238192}
```jai
FocusTooltip :: (node: *Node, fmt_str: string, args: ..Any, min_focus_time := 0.5) -> *Node
```

Show a tooltip widget with text when the Node has been hovered for a certain amount of time.

### FocusTooltip {#focustooltip_135829220238400}
```jai
FocusTooltip :: (node: *Node, min_focus_time := 0.5) -> *Node
```

Show a tooltip widget when the Node has been hovered for a certain amount of time.

### HorizontalSeparator {#horizontalseparator_135829220239440}
```jai
HorizontalSeparator :: (parent: *Node, style: *SeparatorStyle = null, location := #caller_location) -> *Node
```

Horizontal separator line.

### HorizontalSeparatorText {#horizontalseparatortext_135829220239232}
```jai
HorizontalSeparatorText :: (parent: *Node, fmt_str: string, args: ..Any, style: *SeparatorStyle = null, location := #caller_location) -> *Node
```

Horizontal separator line with formatted text.

### Image {#image_135829220289568}
```jai
Image :: (parent: *Node, image: TextureHandle, width: u32, height: u32, uv_bounds: Vec4f = .{0,0,1,1}, location := #caller_location) -> *Node
```

Image widget.

### LabelAndContent {#labelandcontent_135829220240064}
```jai
LabelAndContent :: (parent: *Node, label: string, style: *LabelAndContentStyle = null, location := #caller_location) -> *Node, container: *Node
```

Container widget for label followed by content.

### ProgressBar {#progressbar_135829220237568}
```jai
ProgressBar :: (parent: *Node, value: float, style: *ProgressBarStyle = null, location := #caller_location) -> *Node
```

Progress bar widget.

### ScrollBehavior {#scrollbehavior_135829220261904}
```jai
ScrollBehavior :: (node: *Node) -> Vec2f
```

Capture mouse wheel for a Node.

### ScrollViewBehavior {#scrollviewbehavior_135829220280416}
```jai
ScrollViewBehavior :: (node: *Node, axis: AxisFlags)
```

Perform mouse wheel scroll interaction logic for a Node.

### ScrollViewBehavior {#scrollviewbehavior_135829220280208}
```jai
ScrollViewBehavior :: (node: *Node, target: *Node, axis: AxisFlags)
```

Perform mouse wheel scroll interaction logic for a Node.

### Separator {#separator_135829220239648}
```jai
Separator :: (parent: *Node, style: *SeparatorStyle = null, location := #caller_location) -> *Node
```

Separator line. Horizontal or vertical depending on the parent layout.

### SetContentScroll {#setcontentscroll_135829220281456}
```jai
SetContentScroll :: inline (node: *Node, axis: Axis, value: float)
```

Set scroll value, clamped by the content size

### SetContentScrollX {#setcontentscrollx_135829220237984}
```jai
SetContentScrollX :: inline (node: *Node, value: float)
```

Set scroll value, clamped by the content size

### SetContentScrollY {#setcontentscrolly_135829220237776}
```jai
SetContentScrollY :: inline (node: *Node, value: float)
```

Set scroll value, clamped by the content size

### Spacing {#spacing_135829220239856}
```jai
Spacing :: (parent: *Node, amount: float)
```

### Text {#text_135829220279376}
```jai
Text :: (parent: *Node, fmt_str: string, args: ..Any, flags: TextFlags = 0, style: *TextStyle = null, location := #caller_location) -> *Node
```

Text widget with string formatting.

### Tooltip {#tooltip_135829220238816}
```jai
Tooltip :: (window: *Window = null) -> *Node
```

Tooltip widget over all the other elements.

### Tooltip {#tooltip_135829220238608}
```jai
Tooltip :: (fmt_str: string, args: ..Any, window: *Window = null) -> *Node
```

Tooltip widget with text contents.

### VerticalSeparator {#verticalseparator_135829220239024}
```jai
VerticalSeparator :: (parent: *Node, style: *SeparatorStyle = null, location := #caller_location) -> *Node
```

Vertical separator line.

