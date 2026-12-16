+++
title = 'unicode.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [Utf8String](/files/file_unicode_jai#utf8string_135829218465376) |  |

Enums:

| Name | Brief Description |
| - | - |
| [UnicodeResult](/files/file_unicode_jai#unicoderesult_135829219255136) |  |

Functions:

| Name | Brief Description |
| - | - |
| [ByWord](/files/file_unicode_jai#byword_135829221081632) |  |
| [DecodeUtf8Character](/files/file_unicode_jai#decodeutf8character_135829220283328) |  |
| [DecodeUtf8String](/files/file_unicode_jai#decodeutf8string_135829220283952) |  |
| [DecodeUtf8String](/files/file_unicode_jai#decodeutf8string_135829220283744) |  |
| [DecodeUtf8String](/files/file_unicode_jai#decodeutf8string_135829220283536) |  |
| [EncodeCharacterAsUtf8](/files/file_unicode_jai#encodecharacterasutf8_135829220282496) |  |
| [EncodeCharacterAsUtf8](/files/file_unicode_jai#encodecharacterasutf8_135829220282704) |  |
| [EncodeStringAsUtf8](/files/file_unicode_jai#encodestringasutf8_135829220283120) |  |
| [EncodeStringAsUtf8](/files/file_unicode_jai#encodestringasutf8_135829220282912) |  |
| [GetUtf8DecodingSize](/files/file_unicode_jai#getutf8decodingsize_135829220246928) |  |
| [GetUtf8EncodingSize](/files/file_unicode_jai#getutf8encodingsize_135829220246512) |  |
| [GetUtf8EncodingSize](/files/file_unicode_jai#getutf8encodingsize_135829220246720) |  |
| [IsAlpha](/files/file_unicode_jai#isalpha_135829220246304) |  |
| [IsSpace](/files/file_unicode_jai#isspace_135829220246096) |  |
| [MakeUtf8String](/files/file_unicode_jai#makeutf8string_135829220247344) |  |
| [MakeUtf8String](/files/file_unicode_jai#makeutf8string_135829220247136) |  |
| [Utf8Length](/files/file_unicode_jai#utf8length_135829220284160) |  |
| [for_expansion](/files/file_unicode_jai#for_expansion_135829221081424) |  |


## Structs
### Utf8String {#utf8string_135829218465376}

Members:
| Name | Type | Description |
| - | -: | - |
| count | s64 |  |
| data | *u8 |  |

## Enums
### UnicodeResult {#unicoderesult_135829219255136}

Values:
| Name | Description |
| - | - |
| Ok |  |
| BufferTooSmall |  |
| SourceExhausted |  |
| SourceIllegal |  |

## Functions
### ByWord {#byword_135829221081632}
```jai
ByWord :: (str: Utf8String, body: Code, flags: For_Flags)
```

### DecodeUtf8Character {#decodeutf8character_135829220283328}
```jai
DecodeUtf8Character :: (buffer: []u8, byte_offset: s64) -> codepoint: u32, size: s64, UnicodeResult
```

### DecodeUtf8String {#decodeutf8string_135829220283952}
```jai
DecodeUtf8String :: (str: string) -> []u32, UnicodeResult
```

### DecodeUtf8String {#decodeutf8string_135829220283744}
```jai
DecodeUtf8String :: (str: string, buffer: []u32) -> written: s64, UnicodeResult
```

### DecodeUtf8String {#decodeutf8string_135829220283536}
```jai
DecodeUtf8String :: (str: string, buffer: *[..]u32) -> written: s64, UnicodeResult
```

### EncodeCharacterAsUtf8 {#encodecharacterasutf8_135829220282496}
```jai
EncodeCharacterAsUtf8 :: (codepoint: u32, buffer: *[..]u8) -> s64, UnicodeResult
```

### EncodeCharacterAsUtf8 {#encodecharacterasutf8_135829220282704}
```jai
EncodeCharacterAsUtf8 :: (codepoint: u32, buffer: []u8, byte_offset: s64) -> s64, UnicodeResult
```

### EncodeStringAsUtf8 {#encodestringasutf8_135829220283120}
```jai
EncodeStringAsUtf8 :: (str: []u32) -> string, UnicodeResult
```

### EncodeStringAsUtf8 {#encodestringasutf8_135829220282912}
```jai
EncodeStringAsUtf8 :: (str: []u32, buffer: []u8) -> written: s64, UnicodeResult
```

### GetUtf8DecodingSize {#getutf8decodingsize_135829220246928}
```jai
GetUtf8DecodingSize :: inline (first: u8) -> s64
```

### GetUtf8EncodingSize {#getutf8encodingsize_135829220246512}
```jai
GetUtf8EncodingSize :: inline (str: []u32) -> s64
```

### GetUtf8EncodingSize {#getutf8encodingsize_135829220246720}
```jai
GetUtf8EncodingSize :: inline (codepoint: u32) -> s64
```

### IsAlpha {#isalpha_135829220246304}
```jai
IsAlpha :: inline (codepoint: u32) -> bool
```

### IsSpace {#isspace_135829220246096}
```jai
IsSpace :: inline (codepoint: u32) -> bool
```

### MakeUtf8String {#makeutf8string_135829220247344}
```jai
MakeUtf8String :: inline (str: string) -> Utf8String
```

### MakeUtf8String {#makeutf8string_135829220247136}
```jai
MakeUtf8String :: inline (count: s64, data: *u8) -> Utf8String
```

### Utf8Length {#utf8length_135829220284160}
```jai
Utf8Length :: (str: string) -> s64, UnicodeResult
```

### for_expansion {#for_expansion_135829221081424}
```jai
for_expansion :: (str: Utf8String, body: Code, flags: For_Flags)
```

