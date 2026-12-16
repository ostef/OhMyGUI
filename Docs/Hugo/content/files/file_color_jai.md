+++
title = 'color.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [HSV](/files/file_color_jai#hsv_135829218460176) | Color as hue, saturation and value. |

Functions:

| Name | Brief Description |
| - | - |
| [AnalogousColors](/files/file_color_jai#analogouscolors_135829220264400) |  |
| [Brighten](/files/file_color_jai#brighten_135829220248592) | Brighten a color. |
| [Brighten](/files/file_color_jai#brighten_135829220265648) | Brighten a color. |
| [ChooseTextColor](/files/file_color_jai#choosetextcolor_135829220284368) |  |
| [ComplementaryColor](/files/file_color_jai#complementarycolor_135829220264816) |  |
| [Darken](/files/file_color_jai#darken_135829220248800) | Darken a color. |
| [Darken](/files/file_color_jai#darken_135829220265856) | Darken a color. |
| [GetRGB](/files/file_color_jai#getrgb_135829220266688) | Get the RGB components of a color as floats. |
| [GetRGBAU8](/files/file_color_jai#getrgbau8_135829220249216) |  |
| [HSVToRGB](/files/file_color_jai#hsvtorgb_135829220266064) | Convert a HSV color to a RGB float color. |
| [HSVToRGB](/files/file_color_jai#hsvtorgb_135829220249008) | Convert a HSV color to a RGB float color. |
| [InvertColor](/files/file_color_jai#invertcolor_135829220247968) |  |
| [InvertColor](/files/file_color_jai#invertcolor_135829220265024) |  |
| [MakeRGBA8](/files/file_color_jai#makergba8_135829220267520) |  |
| [MakeRGBA8](/files/file_color_jai#makergba8_135829220249632) |  |
| [MakeRGBA8](/files/file_color_jai#makergba8_135829220266480) |  |
| [MakeTone](/files/file_color_jai#maketone_135829220248176) | Make a tone from the color. |
| [MakeTone](/files/file_color_jai#maketone_135829220265232) | Make a tone from the color. |
| [MixColors](/files/file_color_jai#mixcolors_135829220247552) | Mix two colors together. |
| [PackRGBA8](/files/file_color_jai#packrgba8_135829220249424) |  |
| [PerceivedBrightnessYIQ](/files/file_color_jai#perceivedbrightnessyiq_135829220263568) |  |
| [PerceivedBrightnessYIQ](/files/file_color_jai#perceivedbrightnessyiq_135829220247760) |  |
| [RGBToHSV](/files/file_color_jai#rgbtohsv_135829220261488) | Convert a RGB float color to HSV. |
| [RGBToHSV](/files/file_color_jai#rgbtohsv_135829220266272) | Convert a RGB float color to HSV. |
| [SetAlpha](/files/file_color_jai#setalpha_135829220249840) | Set the alpha component of a color as float. |
| [SetAlpha](/files/file_color_jai#setalpha_135829220250048) | Set the alpha component of a color as float. |
| [SetRGB](/files/file_color_jai#setrgb_135829220267104) | Set the RGB components of a color as floats. |
| [SetRGB](/files/file_color_jai#setrgb_135829220266896) | Set the RGB components of a color as floats. |
| [SplitComplementaryColors](/files/file_color_jai#splitcomplementarycolors_135829220264608) |  |
| [SquareColors](/files/file_color_jai#squarecolors_135829220263776) |  |
| [TetradicColors](/files/file_color_jai#tetradiccolors_135829220263984) |  |
| [ToVec4f](/files/file_color_jai#tovec4f_135829220267312) |  |
| [TriadicColors](/files/file_color_jai#triadiccolors_135829220264192) |  |
| [Whiten](/files/file_color_jai#whiten_135829220248384) | Whiten a color. |
| [Whiten](/files/file_color_jai#whiten_135829220265440) | Whiten a color. |


## Structs
### HSV {#hsv_135829218460176}
Color as hue, saturation and value.

Members:
| Name | Type | Description |
| - | -: | - |
| hue | float32 |  |
| saturation | float32 |  |
| value | float32 |  |

## Functions
### AnalogousColors {#analogouscolors_135829220264400}
```jai
AnalogousColors :: (rgb: Vec3f, hue_shift := 30.0) -> Vec3f, Vec3f
```

### Brighten {#brighten_135829220248592}
```jai
Brighten :: inline (rgba: RGBA8, amount: float) -> RGBA8
```

Increase the value component of the color. Converts RGB to HSV then back to RGB.

### Brighten {#brighten_135829220265648}
```jai
Brighten :: (rgb: Vec3f, amount: float) -> Vec3f
```

Increase the value component of the color. Converts RGB to HSV then back to RGB.

### ChooseTextColor {#choosetextcolor_135829220284368}
```jai
ChooseTextColor :: inline (background: RGBA8, dark: RGBA8 = 0x0d0d0dff, light: RGBA8 = 0xf2f2f2ff, $choose: (RGBA8) -> bool = (color) => PerceivedBrightnessYIQ(color) > 0.5) -> RGBA8
```

### ComplementaryColor {#complementarycolor_135829220264816}
```jai
ComplementaryColor :: (rgb: Vec3f) -> Vec3f
```

### Darken {#darken_135829220248800}
```jai
Darken :: inline (rgba: RGBA8, amount: float) -> RGBA8
```

Reduce the value component of the color. Converts RGB to HSV then back to RGB.

### Darken {#darken_135829220265856}
```jai
Darken :: (rgb: Vec3f, amount: float) -> Vec3f
```

Reduce the value component of the color. Converts RGB to HSV then back to RGB.

### GetRGB {#getrgb_135829220266688}
```jai
GetRGB :: inline (color: RGBA8) -> Vec3f
```

Get the RGB components of a color as floats.

### GetRGBAU8 {#getrgbau8_135829220249216}
```jai
GetRGBAU8 :: inline (rgba: RGBA8) -> r: u8, g: u8, b: u8, a: u8
```

### HSVToRGB {#hsvtorgb_135829220266064}
```jai
HSVToRGB :: inline (hsv: HSV) -> Vec3f
```

Convert a HSV color to a RGB float color.

### HSVToRGB {#hsvtorgb_135829220249008}
```jai
HSVToRGB :: (h: $T, s: T, v: T) -> r: T, g: T, b: T
```

Convert a HSV color to a RGB float color.

### InvertColor {#invertcolor_135829220247968}
```jai
InvertColor :: (rgba: RGBA8, t := 1.0) -> RGBA8
```

### InvertColor {#invertcolor_135829220265024}
```jai
InvertColor :: (rgb: Vec3f, t := 1.0) -> Vec3f
```

### MakeRGBA8 {#makergba8_135829220267520}
```jai
MakeRGBA8 :: inline (rgba: Vec4f) -> RGBA8
```

### MakeRGBA8 {#makergba8_135829220249632}
```jai
MakeRGBA8 :: inline (r: float, g: float, b: float, a: float) -> RGBA8
```

### MakeRGBA8 {#makergba8_135829220266480}
```jai
MakeRGBA8 :: inline (rgb: Vec3f, alpha: float = 1.0) -> RGBA8
```

### MakeTone {#maketone_135829220248176}
```jai
MakeTone :: inline (rgba: RGBA8, t: float) -> RGBA8
```

Make the color greyer, move the value towards 0.5 and the saturation towards 0. Converts RGB to HSV then back to RGB.

### MakeTone {#maketone_135829220265232}
```jai
MakeTone :: (rgb: Vec3f, t: float) -> Vec3f
```

Make the color greyer, move the value towards 0.5 and the saturation towards 0. Converts RGB to HSV then back to RGB.

### MixColors {#mixcolors_135829220247552}
```jai
MixColors :: (a: RGBA8, b: RGBA8, t: float) -> RGBA8
```

Mix two colors together, interpolate each component from a to b by a factor of t.

### PackRGBA8 {#packrgba8_135829220249424}
```jai
PackRGBA8 :: inline (r: u8, g: u8, b: u8, a: u8) -> RGBA8
```

### PerceivedBrightnessYIQ {#perceivedbrightnessyiq_135829220263568}
```jai
PerceivedBrightnessYIQ :: inline (rgb: Vec3f) -> float
```

### PerceivedBrightnessYIQ {#perceivedbrightnessyiq_135829220247760}
```jai
PerceivedBrightnessYIQ :: inline (rgba: RGBA8) -> float
```

### RGBToHSV {#rgbtohsv_135829220261488}
```jai
RGBToHSV :: (r: $T, g: T, b: T) -> h: T, s: T, v: T
```

Convert a RGB float color to HSV.

### RGBToHSV {#rgbtohsv_135829220266272}
```jai
RGBToHSV :: inline (rgb: Vec3f) -> HSV
```

Convert a RGB float color to HSV.

### SetAlpha {#setalpha_135829220249840}
```jai
SetAlpha :: inline (color: RGBA8, alpha: float) -> RGBA8
```

Set the alpha component of a color as float.

### SetAlpha {#setalpha_135829220250048}
```jai
SetAlpha :: inline (color: *RGBA8, alpha: float)
```

Set the alpha component of a color as float.

### SetRGB {#setrgb_135829220267104}
```jai
SetRGB :: inline (color: *RGBA8, rgb: Vec3f)
```

Set the RGB components of a color as floats.

### SetRGB {#setrgb_135829220266896}
```jai
SetRGB :: inline (color: RGBA8, rgb: Vec3f) -> RGBA8
```

Set the RGB components of a color as floats.

### SplitComplementaryColors {#splitcomplementarycolors_135829220264608}
```jai
SplitComplementaryColors :: (rgb: Vec3f, hue_shift := 30.0) -> Vec3f, Vec3f
```

### SquareColors {#squarecolors_135829220263776}
```jai
SquareColors :: (rgb: Vec3f, hue_shift := 30.0) -> Vec3f, Vec3f, Vec3f
```

### TetradicColors {#tetradiccolors_135829220263984}
```jai
TetradicColors :: (rgb: Vec3f, hue_shift := 30.0) -> Vec3f, Vec3f, Vec3f
```

### ToVec4f {#tovec4f_135829220267312}
```jai
ToVec4f :: inline (rgba: RGBA8) -> Vec4f
```

### TriadicColors {#triadiccolors_135829220264192}
```jai
TriadicColors :: (rgb: Vec3f) -> Vec3f, Vec3f
```

### Whiten {#whiten_135829220248384}
```jai
Whiten :: inline (rgba: RGBA8, amount: float) -> RGBA8
```

Increase the value and decrease the saturation components of the color. Converts RGB to HSV then back to RGB.

### Whiten {#whiten_135829220265440}
```jai
Whiten :: (rgb: Vec3f, amount: float) -> Vec3f
```

Increase the value and decrease the saturation components of the color. Converts RGB to HSV then back to RGB.

