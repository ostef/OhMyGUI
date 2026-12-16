+++
title = 'Widgets/buttons.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [ButtonResult](/files/file_Widgets_buttons_jai#buttonresult_135829218460976) | Button interaction result. |
| [ButtonStateStyle](/files/file_Widgets_buttons_jai#buttonstatestyle_135829218473376) | Button style for one state (background, text and cursor). |
| [CheckboxStateStyle](/files/file_Widgets_buttons_jai#checkboxstatestyle_135829218483376) |  |
| [CheckmarkStyle](/files/file_Widgets_buttons_jai#checkmarkstyle_135829218482976) | Style for nodes that use the DrawCheckmark drawing function. |
| [RadioButtonStateStyle](/files/file_Widgets_buttons_jai#radiobuttonstatestyle_135829218473776) |  |

Functions:

| Name | Brief Description |
| - | - |
| [Apply](/files/file_Widgets_buttons_jai#apply_135829219171504) |  |
| [Button](/files/file_Widgets_buttons_jai#button_135829221091200) | Empty button widget. |
| [Button](/files/file_Widgets_buttons_jai#button_135829221090784) | Button widget with icon and text. |
| [Button](/files/file_Widgets_buttons_jai#button_135829221090992) | Button widget with text. |
| [ButtonBehavior](/files/file_Widgets_buttons_jai#buttonbehavior_135829220285616) | Perform button interaction logic for a Node. |
| [Checkbox](/files/file_Widgets_buttons_jai#checkbox_135829221087872) | Checkbox widget. |
| [ChevronButton](/files/file_Widgets_buttons_jai#chevronbutton_135829221088288) |  |
| [CloseButton](/files/file_Widgets_buttons_jai#closebutton_135829221088496) |  |
| [CloseButton](/files/file_Widgets_buttons_jai#closebutton_135829221088704) |  |
| [CollapseButton](/files/file_Widgets_buttons_jai#collapsebutton_135829221089744) |  |
| [CollapseButton](/files/file_Widgets_buttons_jai#collapsebutton_135829221089952) |  |
| [DrawCheckmark](/files/file_Widgets_buttons_jai#drawcheckmark_135829219171296) | Checkmark Node drawing function. |
| [MaximizeButton](/files/file_Widgets_buttons_jai#maximizebutton_135829221089536) |  |
| [MaximizeButton](/files/file_Widgets_buttons_jai#maximizebutton_135829221089328) |  |
| [RadioButton](/files/file_Widgets_buttons_jai#radiobutton_135829221087456) | Radio button widget. |
| [RadioButton](/files/file_Widgets_buttons_jai#radiobutton_135829221087248) | Radio button widget. |
| [SetColors](/files/file_Widgets_buttons_jai#setcolors_135829221088080) |  |
| [SetColors](/files/file_Widgets_buttons_jai#setcolors_135829221091616) | Set all ButtonStyle's state colors using a base background color. |
| [SetColors](/files/file_Widgets_buttons_jai#setcolors_135829221091408) | Set all ButtonStyle's state colors using a base background color and text color. |
| [SetColors](/files/file_Widgets_buttons_jai#setcolors_135829221087664) |  |
| [Toggle](/files/file_Widgets_buttons_jai#toggle_135829221090160) | Toggle widget with icon and text. |
| [Toggle](/files/file_Widgets_buttons_jai#toggle_135829221090576) | Empty toggle button widget. |
| [Toggle](/files/file_Widgets_buttons_jai#toggle_135829221090368) | Toggle button widget with text. |
| [UnmaximizeButton](/files/file_Widgets_buttons_jai#unmaximizebutton_135829221088912) |  |
| [UnmaximizeButton](/files/file_Widgets_buttons_jai#unmaximizebutton_135829221089120) |  |


## Structs
### ButtonResult {#buttonresult_135829218460976}
Button interaction result.

Members:
| Name | Type | Description |
| - | -: | - |
| down | bool | Was the mouse button down while the node was focused? |
| pressed | bool | Was the mouse button pressed while the node was focused and hovered? |
| double_clicked | bool | Was the mouse button double clicked while the node was focused and hovered? |
| released | bool | Was the mouse button released while the node was focused and hovered? |

### ButtonStateStyle {#buttonstatestyle_135829218473376}
Button style for one state (background, text and cursor).

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| text | TextStyle |  |
| cursor | *void |  |

### CheckboxStateStyle {#checkboxstatestyle_135829218483376}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| checkmark | CheckmarkStyle |  |

### CheckmarkStyle {#checkmarkstyle_135829218482976}
Style for nodes that use the DrawCheckmark drawing function.

Members:
| Name | Type | Description |
| - | -: | - |
| thickness | float32 |  |
| offset | Vector2 |  |
| left_size | float32 |  |
| right_size | float32 |  |
| angle | float32 |  |
| background_color | RGBA8 |  |
| outer_shadow_size | float32 |  |
| outer_shadow_offset | Vector2 |  |
| outer_shadow_color | RGBA8 |  |

### RadioButtonStateStyle {#radiobuttonstatestyle_135829218473776}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| active_mark | BoxStyle |  |

## Functions
### Apply {#apply_135829219171504}
```jai
Apply :: inline (node: *Node, style: CheckmarkStyle)
```

### Button {#button_135829221091200}
```jai
Button :: (parent: *Node, width: Size1D, height: Size1D, style: *ButtonStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Empty button widget.

### Button {#button_135829221090784}
```jai
Button :: (parent: *Node, icon: TextureHandle, icon_size: float, text: string, style: *ButtonStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Button widget with icon and text.

### Button {#button_135829221090992}
```jai
Button :: (parent: *Node, text: string, style: *ButtonStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Button widget with text.

### ButtonBehavior {#buttonbehavior_135829220285616}
```jai
ButtonBehavior :: (node: *Node, mouse_button := MouseButton.Left) -> ButtonResult
```

Perform button interaction logic for a Node if the node is not being interacted with by another mouse button. This function is idempotent, so calling ButtonBehavior multiple times for the same mouse button yields the same result.

### Checkbox {#checkbox_135829221087872}
```jai
Checkbox :: (parent: *Node, value: *bool, size := 0.0, style: *CheckboxStyle = null, location := #caller_location) -> modified: bool, *Node
```

Checkbox widget.

### ChevronButton {#chevronbutton_135829221088288}
```jai
ChevronButton :: (parent: *Node, size: float, direction: ArrowDirection, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

### CloseButton {#closebutton_135829221088496}
```jai
CloseButton :: (parent: *Node, size: float, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

### CloseButton {#closebutton_135829221088704}
```jai
CloseButton :: (parent: *Node, width: Size1D, height: Size1D, icon_size: float, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

### CollapseButton {#collapsebutton_135829221089744}
```jai
CollapseButton :: (parent: *Node, size: float, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

### CollapseButton {#collapsebutton_135829221089952}
```jai
CollapseButton :: (parent: *Node, width: Size1D, height: Size1D, icon_size: float, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

### DrawCheckmark {#drawcheckmark_135829219171296}
```jai
DrawCheckmark :: (draw_list: *DrawList, node: *Node) -> bool
```

Checkmark Node drawing function. The Node needs to have a StateStyle(CheckmarkStyle) user data attached.

See also:
* CheckmarkStyle

### MaximizeButton {#maximizebutton_135829221089536}
```jai
MaximizeButton :: (parent: *Node, width: Size1D, height: Size1D, icon_size: float, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

### MaximizeButton {#maximizebutton_135829221089328}
```jai
MaximizeButton :: (parent: *Node, size: float, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

### RadioButton {#radiobutton_135829221087456}
```jai
RadioButton :: (parent: *Node, value: *$T, for_value: T, size := 0.0, style: *RadioButtonStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Radio button widget.

### RadioButton {#radiobutton_135829221087248}
```jai
RadioButton :: (parent: *Node, active: bool, size := 0.0, style: *RadioButtonStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Radio button widget.

### SetColors {#setcolors_135829221088080}
```jai
SetColors :: (using style: *CheckboxStyle, base_background_color: RGBA8, checkmark_color: RGBA8)
```

### SetColors {#setcolors_135829221091616}
```jai
SetColors :: (style: *ButtonStyle, base_background_color: RGBA8)
```

Set all ButtonStyle's state colors using a base background color. Text color is chosen based on the background.

### SetColors {#setcolors_135829221091408}
```jai
SetColors :: (using style: *ButtonStyle, base_background_color: RGBA8, text_color: RGBA8)
```

Set all ButtonStyle's state colors using a base background color and text color.

### SetColors {#setcolors_135829221087664}
```jai
SetColors :: (using style: *RadioButtonStyle, base_background_color: RGBA8, active_mark_color: RGBA8)
```

### Toggle {#toggle_135829221090160}
```jai
Toggle :: (parent: *Node, icon: TextureHandle, icon_size: float, text: string, value: *bool, style: *ButtonStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Toggle widget with icon and text.

### Toggle {#toggle_135829221090576}
```jai
Toggle :: (parent: *Node, width: Size1D, height: Size1D, value: *bool, style: *ButtonStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Empty toggle button widget.

### Toggle {#toggle_135829221090368}
```jai
Toggle :: (parent: *Node, text: string, value: *bool, style: *ButtonStyle = null, location := #caller_location) -> clicked: bool, *Node
```

Toggle button widget with text.

### UnmaximizeButton {#unmaximizebutton_135829221088912}
```jai
UnmaximizeButton :: (parent: *Node, size: float, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

### UnmaximizeButton {#unmaximizebutton_135829221089120}
```jai
UnmaximizeButton :: (parent: *Node, width: Size1D, height: Size1D, icon_size: float, style: *ButtonStyle = null, location := #caller_location) -> bool, *Node
```

