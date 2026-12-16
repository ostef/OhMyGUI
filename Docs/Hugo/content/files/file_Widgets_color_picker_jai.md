+++
title = 'Widgets/color_picker.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [ColorInputStyle](/files/file_Widgets_color_picker_jai#colorinputstyle_135829218496976) |  |
| [ColorPickerData](/files/file_Widgets_color_picker_jai#colorpickerdata_135829218477376) |  |
| [ColorPickerStyle](/files/file_Widgets_color_picker_jai#colorpickerstyle_135829218494176) |  |
| [ColorPreviewStyle](/files/file_Widgets_color_picker_jai#colorpreviewstyle_135829218476976) |  |
| [ColoredSliderData](/files/file_Widgets_color_picker_jai#coloredsliderdata_135829218464176) |  |
| [HSVTriangleWheelStyle](/files/file_Widgets_color_picker_jai#hsvtrianglewheelstyle_135829218495776) |  |

Enums:

| Name | Brief Description |
| - | - |
| [ColorInputFlags](/files/file_Widgets_color_picker_jai#colorinputflags_135829219246496) |  |
| [ColorPickerFlags](/files/file_Widgets_color_picker_jai#colorpickerflags_135829219246208) |  |

Functions:

| Name | Brief Description |
| - | - |
| [ColorInput](/files/file_Widgets_color_picker_jai#colorinput_135829220270432) |  |
| [ColorInput](/files/file_Widgets_color_picker_jai#colorinput_135829220270640) |  |
| [ColorInput](/files/file_Widgets_color_picker_jai#colorinput_135829220268352) |  |
| [ColorPicker](/files/file_Widgets_color_picker_jai#colorpicker_135829220289776) |  |
| [ColorPickerPopup](/files/file_Widgets_color_picker_jai#colorpickerpopup_135829220270848) |  |
| [ColorPreview](/files/file_Widgets_color_picker_jai#colorpreview_135829219115760) |  |
| [ColoredSlider](/files/file_Widgets_color_picker_jai#coloredslider_135829219115968) |  |
| [GetColorAtMousePosition](/files/file_Widgets_color_picker_jai#getcoloratmouseposition_135829219115344) |  |
| [GetColorFromScreen](/files/file_Widgets_color_picker_jai#getcolorfromscreen_135829220268560) |  |
| [GetHSVWheelGeometricData](/files/file_Widgets_color_picker_jai#gethsvwheelgeometricdata_135829219116800) |  |
| [HSVTriangleWheel](/files/file_Widgets_color_picker_jai#hsvtrianglewheel_135829219116592) |  |
| [HueWheel](/files/file_Widgets_color_picker_jai#huewheel_135829219116176) |  |
| [LoadPickIconImage](/files/file_Widgets_color_picker_jai#loadpickiconimage_135829219117008) |  |
| [PickColorButton](/files/file_Widgets_color_picker_jai#pickcolorbutton_135829219115552) |  |
| [RGBToHSVPreserving](/files/file_Widgets_color_picker_jai#rgbtohsvpreserving_135829219115136) |  |
| [SaturationValueTriangle](/files/file_Widgets_color_picker_jai#saturationvaluetriangle_135829219116384) |  |


## Structs
### ColorInputStyle {#colorinputstyle_135829218496976}

Members:
| Name | Type | Description |
| - | -: | - |
| label_and_content | LabelAndContentStyle |  |
| number_input | TextInputStyle |  |
| number_input_gap | s8 |  |
| preview_gap | s8 |  |

### ColorPickerData {#colorpickerdata_135829218477376}

Members:
| Name | Type | Description |
| - | -: | - |
| hsv | HSV |  |
| modifying_hsv | bool |  |
| color_before_picking | Vector4 |  |
| picking_color | bool |  |

### ColorPickerStyle {#colorpickerstyle_135829218494176}

Members:
| Name | Type | Description |
| - | -: | - |
| popup | BoxStyle |  |
| tab_bar | BoxStyle |  |
| tab | TabStyle |  |
| wheel | HSVTriangleWheelStyle |  |
| label_and_slider | LabelAndContentStyle |  |
| red_slider | SliderStyle |  |
| green_slider | SliderStyle |  |
| blue_slider | SliderStyle |  |
| dynamic_rgb_slider_color | bool |  |
| hue_slider | SliderStyle |  |
| saturation_slider | SliderStyle |  |
| value_slider | SliderStyle |  |
| dynamic_hsv_slider_color | bool |  |
| opacity_slider | SliderStyle |  |
| dynamic_opacity_slider_color | bool |  |
| opacity_checkerboard_white | RGBA8 |  |
| opacity_checkerboard_black | RGBA8 |  |

### ColorPreviewStyle {#colorpreviewstyle_135829218476976}

Members:
| Name | Type | Description |
| - | -: | - |
| box | BoxStyle |  |
| opacity_checkerboard_white | RGBA8 |  |
| opacity_checkerboard_black | RGBA8 |  |

### ColoredSliderData {#coloredsliderdata_135829218464176}

Members:
| Name | Type | Description |
| - | -: | - |
| hue | bool |  |
| hsv | HSV |  |
| checkerboard_white | RGBA8 |  |
| checkerboard_black | RGBA8 |  |
| start_color | RGBA8 |  |
| end_color | RGBA8 |  |

### HSVTriangleWheelStyle {#hsvtrianglewheelstyle_135829218495776}

Members:
| Name | Type | Description |
| - | -: | - |
| padding | Vec4b |  |
| wheel_thickness | float32 |  |
| triangle_inset | float32 |  |
| border_size | float32 |  |
| border_color | RGBA8 |  |
| outer_shadow_color | RGBA8 |  |
| outer_shadow_size | float32 |  |
| outer_shadow_offset | Vector2 |  |
| wheel_cursor | StateStyle(T=CursorStateStyle) |  |
| triangle_cursor | StateStyle(T=CursorStateStyle) |  |

**Subtypes:**

Struct ***CursorStateStyle***:
| Name | Type | Description |
| - | -: | - |
| radius | float32 |  |
| border_colors | BoxColors |  |
| border_size | float32 |  |
| outer_shadow_color | RGBA8 |  |
| outer_shadow_size | float32 |  |
| outer_shadow_offset | Vector2 |  |


## Enums
### ColorInputFlags {#colorinputflags_135829219246496}

Values:
| Name | Description |
| - | - |
| IntegerMode |  |
| NoAlpha |  |
| NoPreview |  |
| NoColorPickerWindow |  |

### ColorPickerFlags {#colorpickerflags_135829219246208}

Values:
| Name | Description |
| - | - |
| NoAlpha |  |

## Functions
### ColorInput {#colorinput_135829220270432}
```jai
ColorInput :: (
    parent: *Node,
    value: *Vec3f,
    flags: ColorInputFlags = 0,
    style: *ColorInputStyle = null,
    location := #caller_location
) -> modified: bool
```

### ColorInput {#colorinput_135829220270640}
```jai
ColorInput :: (
    parent: *Node,
    value: *RGBA8,
    flags: ColorInputFlags = .IntegerMode,
    style: *ColorInputStyle = null,
    location := #caller_location
) -> modified: bool
```

### ColorInput {#colorinput_135829220268352}
```jai
ColorInput :: (
    parent: *Node,
    value: *Vec4f,
    flags: ColorInputFlags = 0,
    style: *ColorInputStyle = null,
    location := #caller_location
) -> modified: bool
```

### ColorPicker {#colorpicker_135829220289776}
```jai
ColorPicker :: (
    parent: *Node,
    color: *Vec4f,
    previous_color := Vec4f.{0,0,0,0},
    flags: ColorPickerFlags = 0,
    style: *ColorPickerStyle = null,
    location := #caller_location
) -> modified: bool, *Node
```

### ColorPickerPopup {#colorpickerpopup_135829220270848}
```jai
ColorPickerPopup :: (parent: *Node, color: *Vec4f, flags: ColorPickerFlags = 0, style: *ColorPickerStyle = null) -> modified: bool
```

### ColorPreview {#colorpreview_135829219115760}
```jai
ColorPreview :: (parent: *Node, color: RGBA8, style: *ColorPreviewStyle = null, location := #caller_location) -> *Node
```

### ColoredSlider {#coloredslider_135829219115968}
```jai
ColoredSlider :: (parent: *Node, value: *float, min: float, max: float, step: float, style: *SliderStyle, dynamic_color: bool, location := #caller_location) -> bool, slider: *Node, background: *Node, handle: *Node
```

### GetColorAtMousePosition {#getcoloratmouseposition_135829219115344}
```jai
GetColorAtMousePosition :: inline () -> RGBA8
```

### GetColorFromScreen {#getcolorfromscreen_135829220268560}
```jai
GetColorFromScreen :: (x: int, y: int) -> RGBA8
```

### GetHSVWheelGeometricData {#gethsvwheelgeometricdata_135829219116800}
```jai
GetHSVWheelGeometricData :: (style: *HSVTriangleWheelStyle, rect: Vec4f, hsv: HSV) -> struct
```

### HSVTriangleWheel {#hsvtrianglewheel_135829219116592}
```jai
HSVTriangleWheel :: (parent: *Node, using data: *ColorPickerData, style: *HSVTriangleWheelStyle, location := #caller_location) -> bool, *Node
```

### HueWheel {#huewheel_135829219116176}
```jai
HueWheel :: (parent: *Node, using data: *ColorPickerData, style: *HSVTriangleWheelStyle, location := #caller_location) -> bool
```

### LoadPickIconImage {#loadpickiconimage_135829219117008}
```jai
LoadPickIconImage :: ()
```

### PickColorButton {#pickcolorbutton_135829219115552}
```jai
PickColorButton :: (parent: *Node, color: *Vec4f, previous_color: Vec4f, data: *ColorPickerData, location := #caller_location) -> bool, *Node
```

### RGBToHSVPreserving {#rgbtohsvpreserving_135829219115136}
```jai
RGBToHSVPreserving :: (rgb: Vec3f, current: HSV) -> HSV
```

### SaturationValueTriangle {#saturationvaluetriangle_135829219116384}
```jai
SaturationValueTriangle :: (parent: *Node, using data: *ColorPickerData, style: *HSVTriangleWheelStyle, location := #caller_location) -> bool
```

