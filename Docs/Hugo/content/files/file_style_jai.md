+++
title = 'style.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [BoxColors](/files/file_style_jai#boxcolors_135829218464576) | List of colors for a box |
| [BoxStyle](/files/file_style_jai#boxstyle_135829218480976) | Styling properties for a box. |
| [StateStyle](/files/file_style_jai#statestyle_135829218489776) | Styles for each state of a Node. |
| [TextStyle](/files/file_style_jai#textstyle_135829218480576) | Styling properties for text. |
| [Theme](/files/file_style_jai#theme_135829218499376) | Base theme struct |

Enums:

| Name | Brief Description |
| - | - |
| [AnimFunc](/files/file_style_jai#animfunc_135829219252544) |  |
| [SystemCursor](/files/file_style_jai#systemcursor_135829219252256) |  |

Functions:

| Name | Brief Description |
| - | - |
| [Animate](/files/file_style_jai#animate_135829220277712) |  |
| [Animate](/files/file_style_jai#animate_135829220277920) |  |
| [Animate](/files/file_style_jai#animate_135829220277088) |  |
| [Animate](/files/file_style_jai#animate_135829220277296) |  |
| [AnimateStyle](/files/file_style_jai#animatestyle_135829220277504) |  |
| [Apply](/files/file_style_jai#apply_135829220234448) | Apply the TextStyle onto the Node. |
| [Apply](/files/file_style_jai#apply_135829220234656) | Apply the BoxStyle onto the Node. |
| [CreateCursorFromFile](/files/file_style_jai#createcursorfromfile_135829220233200) |  |
| [CreateCursorFromFileContents](/files/file_style_jai#createcursorfromfilecontents_135829220233408) |  |
| [DestroyCursor](/files/file_style_jai#destroycursor_135829220232992) |  |
| [DestroySystemCursors](/files/file_style_jai#destroysystemcursors_135829220233824) |  |
| [EnsureStyle](/files/file_style_jai#ensurestyle_135829220235904) | Ensure the provided style is not null. |
| [GetColor](/files/file_style_jai#getcolor_135829220235280) | Interpolate corner colors. |
| [GetStyle](/files/file_style_jai#getstyle_135829221082672) | Find a style by name in the active Theme. |
| [GetStyle](/files/file_style_jai#getstyle_135829221082880) | Find a style by name in the specified Theme. |
| [GetSystemCursor](/files/file_style_jai#getsystemcursor_135829220278128) |  |
| [HasCursorControl](/files/file_style_jai#hascursorcontrol_135829220233616) | Should a node be able to affect the cursor icon ? |
| [InitSystemCursors](/files/file_style_jai#initsystemcursors_135829220234032) |  |
| [MakeBoxColors](/files/file_style_jai#makeboxcolors_135829220235696) |  |
| [SetAlpha](/files/file_style_jai#setalpha_135829220235072) |  |
| [SetAlpha](/files/file_style_jai#setalpha_135829220234864) |  |
| [SetColors](/files/file_style_jai#setcolors_135829221086832) |  |
| [SetColors](/files/file_style_jai#setcolors_135829220235488) | Set the color of all corners of a BoxColors. |
| [SetCursor](/files/file_style_jai#setcursor_135829220234240) | Set the cursor for the current frame. |
| [SetStyle](/files/file_style_jai#setstyle_135829220236112) | Set a value in the Theme's styles map |


## Structs
### BoxColors {#boxcolors_135829218464576}
Color for each corners of a box.

Members:
| Name | Type | Description |
| - | -: | - |
| top_left | RGBA8 |  |
| top_right | RGBA8 |  |
| bottom_left | RGBA8 |  |
| bottom_right | RGBA8 |  |

### BoxStyle {#boxstyle_135829218480976}
Styling properties for a box. Reflects what exists in the Node struct.

Members:
| Name | Type | Description |
| - | -: | - |
| padding | Vec4b | Node padding, this affects layout. |
| child_gap | Vec2b | Node child gap, this affects layout. |
| corner_radiuses | Vector4 | Radius for the top-left, top-right, bottom-left and bottom-right corners. |
| fill_colors | BoxColors | Color for each corner. |
| border_colors | BoxColors | Color for each corner of the border. |
| border_size | float32 | Thickness of the border. |
| border_inset | float32 | Amount of inset applied to the border, positive means the border will be smaller than the background, negative means it will go outside. |
| outer_shadow_size | float32 |  |
| outer_shadow_offset | Vector2 |  |
| outer_shadow_color | RGBA8 |  |
| inner_shadow_size | float32 |  |
| inner_shadow_color | RGBA8 | Size of the inner shadow. Warning: Currently a size greater than the smallest corner radius will produce visual artifacts (except for a size or min corner radius of 0) |
| background_blur_size | float32 |  |
| styling_flags | NodeStylingFlags |  |

### StateStyle {#statestyle_135829218489776}
Styles for each state of a Node.

Members:
| Name | Type | Description |
| - | -: | - |
| disabled | void |  |
| active | void |  |
| hot | void |  |
| focused | void |  |
| normal | void |  |

### TextStyle {#textstyle_135829218480576}
Styling properties for text. Reflects what exists in the Node struct.

Members:
| Name | Type | Description |
| - | -: | - |
| font | *Font |  |
| text_size | u8 |  |
| text_color | RGBA8 |  |
| text_effects | TextEffects |  |
| outer_shadow_size | float32 |  |
| outer_shadow_offset | Vector2 |  |
| outer_shadow_color | RGBA8 |  |

### Theme {#theme_135829218499376}
Base theme struct. Simple record of name to Any value.

Members:
| Name | Type | Description |
| - | -: | - |
| styles | HashMap(Key=string, Value=Any) | Record of style name to Any value. Values are not owned by this map. |

## Enums
### AnimFunc {#animfunc_135829219252544}

Values:
| Name | Description |
| - | - |
| Linear |  |
| CubicIn |  |
| CubicOut |  |
| CubicInOut |  |
| ElasticIn |  |
| ElasticOut |  |
| ElasticInOut |  |
| BackIn |  |
| BackOut |  |
| BackInOut |  |

### SystemCursor {#systemcursor_135829219252256}
List of cursors loaded and available by default.

Values:
| Name | Description |
| - | - |
| Arrow |  |
| IBeam |  |
| Busy |  |
| Crosshair |  |
| ArrowBusy |  |
| ResizeNWSE |  |
| ResizeNESW |  |
| ResizeHorizontal |  |
| ResizeVertical |  |
| ResizeAll |  |
| Forbidden |  |
| Hand |  |
| EyeDropper |  |
| Count |  |

## Functions
### Animate {#animate_135829220277712}
```jai
Animate :: inline (a: RGBA8, b: RGBA8, t: float, func: AnimFunc) -> RGBA8
```

### Animate {#animate_135829220277920}
```jai
Animate :: inline (a: float, b: float, t: float, func: AnimFunc) -> float
```

### Animate {#animate_135829220277088}
```jai
Animate :: inline (a: Vec2f, b: Vec2f, t: float, func: AnimFunc) -> Vec2f
```

### Animate {#animate_135829220277296}
```jai
Animate :: inline (a: Vec4f, b: Vec4f, t: float, func: AnimFunc) -> Vec4f
```

### AnimateStyle {#animatestyle_135829220277504}
```jai
AnimateStyle :: (a: $T, b: T, t: float, func: AnimFunc) -> T
```

### Apply {#apply_135829220234448}
```jai
Apply :: inline (node: *Node, style: TextStyle)
```

Apply the TextStyle onto the Node.

### Apply {#apply_135829220234656}
```jai
Apply :: inline (node: *Node, style: BoxStyle)
```

Apply the BoxStyle onto the Node.

### CreateCursorFromFile {#createcursorfromfile_135829220233200}
```jai
CreateCursorFromFile :: (filename: string, hot_x_01: float, hot_y_01: float) -> PlatformCursorHandle
```

### CreateCursorFromFileContents {#createcursorfromfilecontents_135829220233408}
```jai
CreateCursorFromFileContents :: (contents: string, hot_x_01: float, hot_y_01: float) -> PlatformCursorHandle
```

### DestroyCursor {#destroycursor_135829220232992}
```jai
DestroyCursor :: inline (cursor: PlatformCursorHandle)
```

### DestroySystemCursors {#destroysystemcursors_135829220233824}
```jai
DestroySystemCursors :: ()
```

### EnsureStyle {#ensurestyle_135829220235904}
```jai
EnsureStyle :: inline (style: **$T, name: string)
```

Fetch the style inside the active theme if it's null. Asserts that the result exists and is of the correct type.

### GetColor {#getcolor_135829220235280}
```jai
GetColor :: inline (colors: BoxColors, x: float, y: float) -> RGBA8
```

Interpolate corner colors.

**Returns:** The interpolated color between all corners of the BoxColors.

### GetStyle {#getstyle_135829221082672}
```jai
GetStyle :: inline (name: string, $T: Type) -> *T
```

Find a style by name in the active Theme.

### GetStyle {#getstyle_135829221082880}
```jai
GetStyle :: (theme: *Theme, name: string, $T: Type) -> *T
```

Find a style by name in the specified Theme.

### GetSystemCursor {#getsystemcursor_135829220278128}
```jai
GetSystemCursor :: inline (cursor: SystemCursor) -> PlatformCursorHandle
```

### HasCursorControl {#hascursorcontrol_135829220233616}
```jai
HasCursorControl :: (node: *Node) -> bool
```

Should a node be able to affect the cursor icon ?

### InitSystemCursors {#initsystemcursors_135829220234032}
```jai
InitSystemCursors :: ()
```

### MakeBoxColors {#makeboxcolors_135829220235696}
```jai
MakeBoxColors :: inline (color: RGBA8) -> BoxColors
```

### SetAlpha {#setalpha_135829220235072}
```jai
SetAlpha :: inline (colors: *BoxColors, alpha: float)
```

### SetAlpha {#setalpha_135829220234864}
```jai
SetAlpha :: inline (colors: BoxColors, alpha: float) -> BoxColors
```

### SetColors {#setcolors_135829221086832}
```jai
SetColors :: (using style: *StateStyle(BoxStyle), base_fill_color: RGBA8)
```

### SetColors {#setcolors_135829220235488}
```jai
SetColors :: inline (colors: *BoxColors, color: RGBA8)
```

Set the color of all corners of a BoxColors.

### SetCursor {#setcursor_135829220234240}
```jai
SetCursor :: inline (cursor: PlatformCursorHandle)
```

Set the cursor for the current frame. The cursor is reset each frame.

### SetStyle {#setstyle_135829220236112}
```jai
SetStyle :: (theme: *Theme, name: string, value: Any)
```

Set a value in the Theme's styles map

