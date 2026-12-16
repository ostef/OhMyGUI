+++
title = 'Widgets/menus.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [ContextMenuData](/files/file_Widgets_menus_jai#contextmenudata_135829218461376) |  |
| [MenuData](/files/file_Widgets_menus_jai#menudata_135829218467376) |  |
| [MenuItemStyle](/files/file_Widgets_menus_jai#menuitemstyle_135829218494576) |  |
| [MenuStyle](/files/file_Widgets_menus_jai#menustyle_135829218474976) |  |

Functions:

| Name | Brief Description |
| - | - |
| [Apply](/files/file_Widgets_menus_jai#apply_135829219159232) |  |
| [CloseAllMenus](/files/file_Widgets_menus_jai#closeallmenus_135829219159648) | Close all of the menus in the hierarchy. |
| [CloseMenu](/files/file_Widgets_menus_jai#closemenu_135829219159856) |  |
| [ContextMenu](/files/file_Widgets_menus_jai#contextmenu_135829219158608) | Open a menu when right clicking on the Node. |
| [IsInMenuOrSubmenus](/files/file_Widgets_menus_jai#isinmenuorsubmenus_135829219159440) | Check if a Node is in a menu or one of its submenus. |
| [Menu](/files/file_Widgets_menus_jai#menu_135829219159024) | Menu item widget that opens a menu. |
| [Menu](/files/file_Widgets_menus_jai#menu_135829219158816) | Menu item widget that opens a menu. |
| [MenuBar](/files/file_Widgets_menus_jai#menubar_135829219160480) | Horizontal menu bar widget. |
| [MenuItem](/files/file_Widgets_menus_jai#menuitem_135829219160064) | Button widget used inside menus and menu bars. |
| [MenuItem](/files/file_Widgets_menus_jai#menuitem_135829219160272) | Button widget used inside menus and menu bars. |


## Structs
### ContextMenuData {#contextmenudata_135829218461376}

Members:
| Name | Type | Description |
| - | -: | - |
| opened | bool |  |

### MenuData {#menudata_135829218467376}

Members:
| Name | Type | Description |
| - | -: | - |
| wants_close | bool |  |
| parent_menu | *Node |  |
| submenus | [..] *Node |  |

**Subtypes:**


### MenuItemStyle {#menuitemstyle_135829218494576}

Members:
| Name | Type | Description |
| - | -: | - |
| button | StateStyle(T=ButtonStateStyle) |  |
| checkmark | CheckmarkStyle |  |
| checkmark_size | float32 |  |

### MenuStyle {#menustyle_135829218474976}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| min_width_px | float32 |  |
| max_width_px | float32 |  |
| max_height_px | float32 |  |

## Functions
### Apply {#apply_135829219159232}
```jai
Apply :: inline (node: *Node, style: MenuStyle)
```

### CloseAllMenus {#closeallmenus_135829219159648}
```jai
CloseAllMenus :: (node: *Node)
```

Close all of the menus in the hierarchy.

### CloseMenu {#closemenu_135829219159856}
```jai
CloseMenu :: (node: *Node)
```

### ContextMenu {#contextmenu_135829219158608}
```jai
ContextMenu :: (parent: *Node, style: *MenuStyle = null, location := #caller_location) -> *Node
```

Open a menu when right clicking on the Node.

### IsInMenuOrSubmenus {#isinmenuorsubmenus_135829219159440}
```jai
IsInMenuOrSubmenus :: (node: *Node, of: *Node) -> bool
```

Check if a Node is in a menu or one of its submenus.

### Menu {#menu_135829219159024}
```jai
Menu :: (
    parent: *Node,
    icon: TextureHandle,
    icon_size: float,
    text: string,
    menu_item_style: *MenuItemStyle = null,
    menu_style: *MenuStyle = null,
    location := #caller_location
) -> menu: *Node, menu_item: *Node
```

Menu item widget that opens a menu.

### Menu {#menu_135829219158816}
```jai
Menu :: (
    parent: *Node,
    text: string,
    menu_item_style: *MenuItemStyle = null,
    menu_style: *MenuStyle = null,
    location := #caller_location
) -> menu: *Node, menu_item: *Node
```

Menu item widget that opens a menu.

### MenuBar {#menubar_135829219160480}
```jai
MenuBar :: (parent: *Node, str_id: string, act_as_title_bar: bool = false, style: *BoxStyle = null) -> *Node
```

Horizontal menu bar widget.

### MenuItem {#menuitem_135829219160064}
```jai
MenuItem :: (parent: *Node, text: string, selected := false, style: *MenuItemStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Button widget used inside menus and menu bars.

### MenuItem {#menuitem_135829219160272}
```jai
MenuItem :: (parent: *Node, icon: TextureHandle, icon_size: float, text: string, selected := false, style: *MenuItemStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Button widget used inside menus and menu bars.

