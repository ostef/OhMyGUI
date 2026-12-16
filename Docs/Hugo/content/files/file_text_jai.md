+++
title = 'text.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [Font](/files/file_text_jai#font_135829218498576) |  |
| [FontConfig](/files/file_text_jai#fontconfig_135829218464976) |  |
| [Glyph](/files/file_text_jai#glyph_135829218481776) |  |
| [GlyphRange](/files/file_text_jai#glyphrange_135829218459776) |  |
| [TextGlyphIterator](/files/file_text_jai#textglyphiterator_135829218481376) |  |

Functions:

| Name | Brief Description |
| - | - |
| [CalculateTextSize](/files/file_text_jai#calculatetextsize_135829220262112) |  |
| [ComputeJustifiedLineSpacing](/files/file_text_jai#computejustifiedlinespacing_135829220242560) |  |
| [DestroyFont](/files/file_text_jai#destroyfont_135829220244224) |  |
| [EllipsizeText](/files/file_text_jai#ellipsizetext_135829220242352) |  |
| [GetDefaultFont](/files/file_text_jai#getdefaultfont_135829220245888) |  |
| [GetDefaultFontBold](/files/file_text_jai#getdefaultfontbold_135829220245472) |  |
| [GetDefaultFontMedium](/files/file_text_jai#getdefaultfontmedium_135829220245680) |  |
| [GetFont](/files/file_text_jai#getfont_135829220244016) |  |
| [GetFont](/files/file_text_jai#getfont_135829220243808) |  |
| [GetFontID](/files/file_text_jai#getfontid_135829220243600) |  |
| [GetGlyph](/files/file_text_jai#getglyph_135829220243392) |  |
| [GetLineHeight](/files/file_text_jai#getlineheight_135829220245264) |  |
| [IterText](/files/file_text_jai#itertext_135829220242976) |  |
| [Lines](/files/file_text_jai#lines_135829221082256) | Iterate over text lines. |
| [LoadDefaultFonts](/files/file_text_jai#loaddefaultfonts_135829220245056) |  |
| [LoadFontFromFile](/files/file_text_jai#loadfontfromfile_135829220244640) |  |
| [LoadFontFromFile](/files/file_text_jai#loadfontfromfile_135829220244848) |  |
| [LoadFontFromMemory](/files/file_text_jai#loadfontfrommemory_135829220244432) |  |
| [Newline](/files/file_text_jai#newline_135829220242768) |  |
| [ResetPen](/files/file_text_jai#resetpen_135829220243184) |  |
| [WordWrap](/files/file_text_jai#wordwrap_135829221082048) | Iterate over word wrapped text glyphs. |
| [WordWrappedLines](/files/file_text_jai#wordwrappedlines_135829221082464) | Iterate over text word wrapped lines. |
| [for_expansion](/files/file_text_jai#for_expansion_135829221081840) | Iterate over text glyphs. |


## Structs
### Font {#font_135829218498576}

Members:
| Name | Type | Description |
| - | -: | - |
| prev | *Font |  |
| next | *Font |  |
| id | u16 |  |
| filename | string |  |
| name | string |  |
| glyph_map | HashMap(Key=u32, Value=Glyph) |  |
| resolution | u32 |  |
| space_advance | float32 |  |
| desired_underline_position | float32 |  |
| desired_underline_thickness | float32 |  |
| sdf_range | float32 |  |
| texture | u64 |  |
| unicode_replacement_glyph | Glyph |  |
| ascii_glyphs | [128] Glyph |  |

### FontConfig {#fontconfig_135829218464976}

Members:
| Name | Type | Description |
| - | -: | - |
| resolution | u32 |  |
| glyph_ranges | [] GlyphRange |  |
| atlas_width | u32 |  |
| atlas_height | u32 |  |

### Glyph {#glyph_135829218481776}

Members:
| Name | Type | Description |
| - | -: | - |
| codepoint | u32 |  |
| texture_size | Vector2 |  |
| size | Vector2 |  |
| hori_bearing | Vector2 |  |
| vert_bearing | Vector2 |  |
| hori_advance | float32 |  |
| vert_advance | float32 |  |
| uv_rect | Vector4 |  |

### GlyphRange {#glyphrange_135829218459776}

Members:
| Name | Type | Description |
| - | -: | - |
| start | u32 |  |
| end | u32 |  |

### TextGlyphIterator {#textglyphiterator_135829218481376}

Members:
| Name | Type | Description |
| - | -: | - |
| text | string |  |
| font | *Font |  |
| font_size | float32 |  |
| bounds | Vector2 |  |
| include_newlines | bool |  |
| include_all_characters | bool |  |
| justify | bool |  |
| new_line | bool |  |
| pen | Vector2 |  |
| computed_size | Vector2 |  |

## Functions
### CalculateTextSize {#calculatetextsize_135829220262112}
```jai
CalculateTextSize :: (font: *Font, size: float, text: string) -> Vec2f
```

### ComputeJustifiedLineSpacing {#computejustifiedlinespacing_135829220242560}
```jai
ComputeJustifiedLineSpacing :: (iter: *TextGlyphIterator, text: string) -> extra_spacing: float, num_gaps: int
```

### DestroyFont {#destroyfont_135829220244224}
```jai
DestroyFont :: (font: *Font)
```

### EllipsizeText {#ellipsizetext_135829220242352}
```jai
EllipsizeText :: (font: *Font, size: float, text: string, max_width: float, ellipsis := "...") -> string
```

### GetDefaultFont {#getdefaultfont_135829220245888}
```jai
GetDefaultFont :: inline () -> *Font
```

### GetDefaultFontBold {#getdefaultfontbold_135829220245472}
```jai
GetDefaultFontBold :: inline () -> *Font
```

### GetDefaultFontMedium {#getdefaultfontmedium_135829220245680}
```jai
GetDefaultFontMedium :: inline () -> *Font
```

### GetFont {#getfont_135829220244016}
```jai
GetFont :: (id: FontID) -> *Font
```

### GetFont {#getfont_135829220243808}
```jai
GetFont :: (name: string) -> *Font
```

### GetFontID {#getfontid_135829220243600}
```jai
GetFontID :: (name: string) -> FontID
```

### GetGlyph {#getglyph_135829220243392}
```jai
GetGlyph :: (font: *Font, codepoint: u32, replace_if_missing := true) -> *Glyph
```

### GetLineHeight {#getlineheight_135829220245264}
```jai
GetLineHeight :: inline (font: *Font, size: float) -> float
```

### IterText {#itertext_135829220242976}
```jai
IterText :: inline (node: *Node) -> TextGlyphIterator
```

### Lines {#lines_135829221082256}
```jai
Lines :: (iter: *TextGlyphIterator, body: Code, flags: For_Flags)
```

Iterate over text lines.

### LoadDefaultFonts {#loaddefaultfonts_135829220245056}
```jai
LoadDefaultFonts :: ()
```

### LoadFontFromFile {#loadfontfromfile_135829220244640}
```jai
LoadFontFromFile :: (name: string, filename: string, config: FontConfig) -> *Font
```

### LoadFontFromFile {#loadfontfromfile_135829220244848}
```jai
LoadFontFromFile :: (filename: string, config: FontConfig) -> *Font
```

### LoadFontFromMemory {#loadfontfrommemory_135829220244432}
```jai
LoadFontFromMemory :: (name: string, data: string, config: FontConfig) -> *Font
```

### Newline {#newline_135829220242768}
```jai
Newline :: (iter: *TextGlyphIterator)
```

### ResetPen {#resetpen_135829220243184}
```jai
ResetPen :: (using iter: *TextGlyphIterator)
```

### WordWrap {#wordwrap_135829221082048}
```jai
WordWrap :: (iter: *TextGlyphIterator, body: Code, flags: For_Flags)
```

Iterate over word wrapped text glyphs.

### WordWrappedLines {#wordwrappedlines_135829221082464}
```jai
WordWrappedLines :: (iter: *TextGlyphIterator, body: Code, flags: For_Flags)
```

Iterate over text word wrapped lines.

### for_expansion {#for_expansion_135829221081840}
```jai
for_expansion :: (iter: *TextGlyphIterator, body: Code, flags: For_Flags)
```

Iterate over text glyphs.

