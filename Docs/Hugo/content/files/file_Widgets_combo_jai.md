+++
title = 'Widgets/combo.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [ComboStyle](/files/file_Widgets_combo_jai#combostyle_135829218495376) |  |

Functions:

| Name | Brief Description |
| - | - |
| [Combo](/files/file_Widgets_combo_jai#combo_135829219158400) | Combo box widget with string values. |
| [Combo](/files/file_Widgets_combo_jai#combo_135829219158192) | Combo box widget with callback. |
| [ComboMenu](/files/file_Widgets_combo_jai#combomenu_135829219157984) | Combo box widget with empty menu. |
| [EnumCombo](/files/file_Widgets_combo_jai#enumcombo_135829221083712) | Combo box widget for enum values. |
| [EnumCombo](/files/file_Widgets_combo_jai#enumcombo_135829220291440) | Combo box widget for enum values. |


## Structs
### ComboStyle {#combostyle_135829218495376}

Members:
| Name | Type | Description |
| - | -: | - |
| button | StateStyle(T=ButtonStateStyle) |  |
| menu | MenuStyle |  |
| item | MenuItemStyle |  |
| arrow_size | Vector2 |  |
| arrow_style | (anonymous enum) |  |

**Subtypes:**

Member ***arrow_style*** (enum):
| Name | Description |
| - | - |
| Arrow |  |
| Chevron |  |


## Functions
### Combo {#combo_135829219158400}
```jai
Combo :: inline (
    parent: *Node,
    selected: *int,
    items: []string,
    style: *ComboStyle = null,
    location := #caller_location
) -> modified: bool, button: *Node, menu: *Node
```

Combo box widget with string values.

### Combo {#combo_135829219158192}
```jai
Combo :: (
    parent: *Node,
    preview_text: string,
    num_items: int,
    get_item: (index: int, user_data: *void) -> (string, selected: bool),
    user_data: *void = null,
    style: *ComboStyle = null,
    location := #caller_location
) -> clicked_item: int, button: *Node, menu: *Node
```

Combo box widget with callback.

### ComboMenu {#combomenu_135829219157984}
```jai
ComboMenu :: (
    parent: *Node,
    preview_text: string,
    style: *ComboStyle = null,
    location := #caller_location
) -> menu: *Node, button: *Node
```

Combo box widget with empty menu.

### EnumCombo {#enumcombo_135829221083712}
```jai
EnumCombo :: inline (
    parent: *Node,
    type: *Type_Info_Enum,
    ptr: *void,
    style: *ComboStyle = null,
    location := #caller_location
) -> modified: bool, button: *Node, menu: *Node
```

Combo box widget for enum values.

### EnumCombo {#enumcombo_135829220291440}
```jai
EnumCombo :: inline (
    parent: *Node,
    value: *$T,
    style: *ComboStyle = null,
    location := #caller_location
) -> modified: bool, button: *Node, menu: *Node
```

Combo box widget for enum values.

