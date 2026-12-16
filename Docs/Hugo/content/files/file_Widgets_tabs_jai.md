+++
title = 'Widgets/tabs.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [TabBarData](/files/file_Widgets_tabs_jai#tabbardata_135829218468976) |  |
| [TabStyle](/files/file_Widgets_tabs_jai#tabstyle_135829218492976) |  |

Functions:

| Name | Brief Description |
| - | - |
| [Tab](/files/file_Widgets_tabs_jai#tab_135829220236320) | Tab widget |
| [TabBar](/files/file_Widgets_tabs_jai#tabbar_135829220236944) | Tab bar widget |
| [TabBar](/files/file_Widgets_tabs_jai#tabbar_135829220236528) | Tab bar widget |
| [TabBar](/files/file_Widgets_tabs_jai#tabbar_135829220236736) | Tab bar widget |


## Structs
### TabBarData {#tabbardata_135829218468976}

Members:
| Name | Type | Description |
| - | -: | - |
| active_tab | u64 |  |
| next_active_tab | u64 |  |

**Subtypes:**


### TabStyle {#tabstyle_135829218492976}

Members:
| Name | Type | Description |
| - | -: | - |
| button | StateStyle(T=ButtonStateStyle) |  |
| close_button | StateStyle(T=ButtonStateStyle) |  |
| close_button_size | float32 |  |

## Functions
### Tab {#tab_135829220236320}
```jai
Tab :: (parent: *Node, label: string, str_id: string, opened: *bool = null, style: *TabStyle = null) -> bool, *Node
```

Tab widget

See also:
* TabBar

### TabBar {#tabbar_135829220236944}
```jai
TabBar :: inline (parent: *Node, str_id: string, size := 0.0, style: *BoxStyle = null) -> *Node
```

Tab bar widget

See also:
* Tab

### TabBar {#tabbar_135829220236528}
```jai
TabBar :: (parent: *Node, local_id: ID, size := 0.0, style: *BoxStyle = null) -> *Node
```

Tab bar widget

See also:
* Tab

### TabBar {#tabbar_135829220236736}
```jai
TabBar :: inline (parent: *Node, size := 0.0, style: *BoxStyle = null, location := #caller_location) -> *Node
```

Tab bar widget

See also:
* Tab

