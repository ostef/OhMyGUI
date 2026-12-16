+++
title = 'Widgets/sliders.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [ScrollbarStateStyle](/files/file_Widgets_sliders_jai#scrollbarstatestyle_135829218474576) |  |
| [ScrollbarStyle](/files/file_Widgets_sliders_jai#scrollbarstyle_135829218492176) |  |
| [SliderStateStyle](/files/file_Widgets_sliders_jai#sliderstatestyle_135829218474176) |  |
| [SliderStyle](/files/file_Widgets_sliders_jai#sliderstyle_135829218491776) |  |

Enums:

| Name | Brief Description |
| - | - |
| [SliderFlags](/files/file_Widgets_sliders_jai#sliderflags_135829219251392) |  |

Functions:

| Name | Brief Description |
| - | - |
| [FillSlider](/files/file_Widgets_sliders_jai#fillslider_135829220281040) | Slider widget using the "fill_slider" style. |
| [KnobSlider](/files/file_Widgets_sliders_jai#knobslider_135829220281248) | Slider widget using the "knob_slider" style. |
| [Scrollbar](/files/file_Widgets_sliders_jai#scrollbar_135829220280624) | Scrollbar widget. |
| [SetColors](/files/file_Widgets_sliders_jai#setcolors_135829219160688) |  |
| [SetColors](/files/file_Widgets_sliders_jai#setcolors_135829219160896) |  |
| [Slider](/files/file_Widgets_sliders_jai#slider_135829220280832) | Slider widget. |


## Structs
### ScrollbarStateStyle {#scrollbarstatestyle_135829218474576}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| handle | BoxStyle |  |

### ScrollbarStyle {#scrollbarstyle_135829218492176}

Members:
| Name | Type | Description |
| - | -: | - |
| _ | StateStyle(T=ScrollbarStateStyle) |  |
| background_size | float32 |  |
| handle_size | Vector2 |  |

### SliderStateStyle {#sliderstatestyle_135829218474176}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| fill | BoxStyle |  |
| handle | BoxStyle |  |
| text | TextStyle |  |

### SliderStyle {#sliderstyle_135829218491776}

Members:
| Name | Type | Description |
| - | -: | - |
| _ | StateStyle(T=SliderStateStyle) |  |
| background_size | float32 |  |
| handle_outside_background | bool |  |
| handle_size | Vector2 |  |
| text_align | Vector2 |  |

## Enums
### SliderFlags {#sliderflags_135829219251392}

Values:
| Name | Description |
| - | - |
| NoScrollX |  |
| NoScrollY |  |

## Functions
### FillSlider {#fillslider_135829220281040}
```jai
FillSlider :: (
    parent: *Node,
    value: *$T,
    min: T, max: T, step: T,
    axis := Axis.X,
    to_string: (T) -> string = null,
    style: *SliderStyle = null,
    flags: SliderFlags = 0,
    location := #caller_location
) -> bool, slider: *Node, background: *Node, handle: *Node
```

Slider widget using the "fill_slider" style.

### KnobSlider {#knobslider_135829220281248}
```jai
KnobSlider :: (
    parent: *Node,
    value: *$T,
    min: T, max: T, step: T,
    axis := Axis.X,
    to_string: (T) -> string = null,
    style: *SliderStyle = null,
    flags: SliderFlags = 0,
    location := #caller_location
) -> bool, slider: *Node, background: *Node, handle: *Node
```

Slider widget using the "knob_slider" style.

### Scrollbar {#scrollbar_135829220280624}
```jai
Scrollbar :: (parent: *Node, target: *Node, axis: Axis, style: *ScrollbarStyle = null, location := #caller_location) -> background: *Node, handle: *Node
```

Scrollbar widget.

### SetColors {#setcolors_135829219160688}
```jai
SetColors :: (using style: *ScrollbarStyle, base_background_color: RGBA8, base_handle_color: RGBA8)
```

### SetColors {#setcolors_135829219160896}
```jai
SetColors :: (using style: *SliderStyle, base_background_color: RGBA8, base_fill_color: RGBA8, base_handle_color: RGBA8)
```

### Slider {#slider_135829220280832}
```jai
Slider :: (
    parent: *Node,
    value: *$T,
    min: T, max: T, step: T,
    axis := Axis.X,
    to_string: (T) -> string = null,
    style: *SliderStyle = null,
    flags: SliderFlags = 0,
    location := #caller_location
) -> bool, slider: *Node, background: *Node, handle: *Node
```

Slider widget.

