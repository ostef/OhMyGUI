+++
title = 'Widgets/debug_view.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [DebugViewData](/files/file_Widgets_debug_view_jai#debugviewdata_135829218462176) |  |
| [DebugViewStyle](/files/file_Widgets_debug_view_jai#debugviewstyle_135829218475376) |  |

Functions:

| Name | Brief Description |
| - | - |
| [DebugView](/files/file_Widgets_debug_view_jai#debugview_135829219135312) |  |
| [DebugViewNodeProperties](/files/file_Widgets_debug_view_jai#debugviewnodeproperties_135829219135728) |  |
| [DebugViewNodeTree](/files/file_Widgets_debug_view_jai#debugviewnodetree_135829219136144) |  |
| [DebugViewOverlay](/files/file_Widgets_debug_view_jai#debugviewoverlay_135829219135520) |  |
| [DebugViewProperty](/files/file_Widgets_debug_view_jai#debugviewproperty_135829219135936) |  |
| [DebugViewWindow](/files/file_Widgets_debug_view_jai#debugviewwindow_135829219135104) |  |


## Structs
### DebugViewData {#debugviewdata_135829218462176}

Members:
| Name | Type | Description |
| - | -: | - |
| selected_node_id | u64 |  |
| hovered_node_id | u64 |  |

### DebugViewStyle {#debugviewstyle_135829218475376}

Members:
| Name | Type | Description |
| - | -: | - |
| gap | s8 |  |
| properties | (anonymous struct) |  |
| selected_overlay | BoxStyle |  |
| hovered_overlay | BoxStyle |  |

**Subtypes:**

Member ***properties*** (struct):
| Name | Type | Description |
| - | -: | - |
| padding | Vec4b |  |
| fill_colors | BoxColors |  |
| alternate_fill_colors | BoxColors |  |


## Functions
### DebugView {#debugview_135829219135312}
```jai
DebugView :: (parent: *Node, style: *DebugViewStyle = null, location := #caller_location)
```

### DebugViewNodeProperties {#debugviewnodeproperties_135829219135728}
```jai
DebugViewNodeProperties :: (data: *DebugViewData, parent: *Node, style: *DebugViewStyle)
```

### DebugViewNodeTree {#debugviewnodetree_135829219136144}
```jai
DebugViewNodeTree :: (data: *DebugViewData, parent: *Node)
```

### DebugViewOverlay {#debugviewoverlay_135829219135520}
```jai
DebugViewOverlay :: (data: *DebugViewData, style: *DebugViewStyle)
```

### DebugViewProperty {#debugviewproperty_135829219135936}
```jai
DebugViewProperty :: (parent: *Node, alternate: *bool, label: string, fmt_str: string, args: ..Any, style: *DebugViewStyle = null, location := #caller_location)
```

### DebugViewWindow {#debugviewwindow_135829219135104}
```jai
DebugViewWindow :: (window: *Window, str_id: string, opened: *bool, style: *DebugViewStyle = null)
```

