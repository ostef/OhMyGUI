+++
title = 'serialization.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [Deserializer](/files/file_serialization_jai#deserializer_135829218486176) |  |
| [Serializer](/files/file_serialization_jai#serializer_135829218487376) |  |

Functions:

| Name | Brief Description |
| - | - |
| [BeginArray](/files/file_serialization_jai#beginarray_135829219166096) |  |
| [BeginArray](/files/file_serialization_jai#beginarray_135829219165888) |  |
| [BeginArray](/files/file_serialization_jai#beginarray_135829219170048) |  |
| [BeginMap](/files/file_serialization_jai#beginmap_135829219170464) |  |
| [BeginMap](/files/file_serialization_jai#beginmap_135829219166512) |  |
| [BeginMap](/files/file_serialization_jai#beginmap_135829219166720) |  |
| [DeserializeContext](/files/file_serialization_jai#deserializecontext_135829219161936) |  |
| [DeserializeUserData](/files/file_serialization_jai#deserializeuserdata_135829219161520) |  |
| [EndArray](/files/file_serialization_jai#endarray_135829219169840) |  |
| [EndArray](/files/file_serialization_jai#endarray_135829219165680) |  |
| [EndMap](/files/file_serialization_jai#endmap_135829219170256) |  |
| [EndMap](/files/file_serialization_jai#endmap_135829219166304) |  |
| [FindProperty](/files/file_serialization_jai#findproperty_135829219166928) |  |
| [InitDeserializer](/files/file_serialization_jai#initdeserializer_135829219167968) |  |
| [IsAtEndOfArray](/files/file_serialization_jai#isatendofarray_135829219165472) |  |
| [IsInArray](/files/file_serialization_jai#isinarray_135829219167136) |  |
| [IsInMap](/files/file_serialization_jai#isinmap_135829219167344) |  |
| [LoadStateFromFile](/files/file_serialization_jai#loadstatefromfile_135829219161104) |  |
| [ParseText](/files/file_serialization_jai#parsetext_135829219167552) |  |
| [ReadBool](/files/file_serialization_jai#readbool_135829219163808) |  |
| [ReadBool](/files/file_serialization_jai#readbool_135829219163600) |  |
| [ReadBoolValue](/files/file_serialization_jai#readboolvalue_135829219164016) |  |
| [ReadEnum](/files/file_serialization_jai#readenum_135829220292064) |  |
| [ReadEnum](/files/file_serialization_jai#readenum_135829220291648) |  |
| [ReadEnumValue](/files/file_serialization_jai#readenumvalue_135829220292272) |  |
| [ReadFloat](/files/file_serialization_jai#readfloat_135829219164224) |  |
| [ReadFloat](/files/file_serialization_jai#readfloat_135829219164432) |  |
| [ReadFloatValue](/files/file_serialization_jai#readfloatvalue_135829219164640) |  |
| [ReadInt](/files/file_serialization_jai#readint_135829219164848) |  |
| [ReadInt](/files/file_serialization_jai#readint_135829219165056) |  |
| [ReadIntValue](/files/file_serialization_jai#readintvalue_135829219165264) |  |
| [ReadString](/files/file_serialization_jai#readstring_135829219162560) |  |
| [ReadString](/files/file_serialization_jai#readstring_135829219163184) |  |
| [ReadString](/files/file_serialization_jai#readstring_135829219162976) |  |
| [ReadString](/files/file_serialization_jai#readstring_135829219162352) |  |
| [ReadStringValue](/files/file_serialization_jai#readstringvalue_135829219163392) |  |
| [ReadStringValueUnicode](/files/file_serialization_jai#readstringvalueunicode_135829219162768) |  |
| [ReadVector](/files/file_serialization_jai#readvector_135829220288736) |  |
| [ReadVector](/files/file_serialization_jai#readvector_135829220288944) |  |
| [ResetDeserializer](/files/file_serialization_jai#resetdeserializer_135829219167760) |  |
| [SaveStateToFile](/files/file_serialization_jai#savestatetofile_135829219161312) |  |
| [SerializeContext](/files/file_serialization_jai#serializecontext_135829219162144) |  |
| [SerializeUserData](/files/file_serialization_jai#serializeuserdata_135829219161728) |  |
| [WriteBool](/files/file_serialization_jai#writebool_135829219168800) |  |
| [WriteBool](/files/file_serialization_jai#writebool_135829219168592) |  |
| [WriteEnum](/files/file_serialization_jai#writeenum_135829220291856) |  |
| [WriteEnum](/files/file_serialization_jai#writeenum_135829220292480) |  |
| [WriteFloat](/files/file_serialization_jai#writefloat_135829219169008) |  |
| [WriteFloat](/files/file_serialization_jai#writefloat_135829219169216) |  |
| [WriteInt](/files/file_serialization_jai#writeint_135829219169632) |  |
| [WriteInt](/files/file_serialization_jai#writeint_135829219169424) |  |
| [WriteString](/files/file_serialization_jai#writestring_135829219168176) |  |
| [WriteString](/files/file_serialization_jai#writestring_135829219168384) |  |
| [WriteVector](/files/file_serialization_jai#writevector_135829220288528) |  |


## Structs
### Deserializer {#deserializer_135829218486176}

Members:
| Name | Type | Description |
| - | -: | - |
| pool | Pool |  |
| root_value | Value |  |
| value_stack | [..] (anonymous struct) |  |

**Subtypes:**

Struct ***Value***:
| Name | Type | Description |
| - | -: | - |
| kind | ValueKind |  |

Struct ***Property***:
| Name | Type | Description |
| - | -: | - |
| name | string |  |
| value | Value |  |

Enum ***ValueKind***:
| Name | Description |
| - | - |
| Map |  |
| Array |  |
| Int |  |
| Float |  |
| Bool |  |
| String |  |


### Serializer {#serializer_135829218487376}

Members:
| Name | Type | Description |
| - | -: | - |
| builder | String_Builder |  |
| indentation | s64 |  |

## Functions
### BeginArray {#beginarray_135829219166096}
```jai
BeginArray :: (using deserializer: *Deserializer) -> bool
```

### BeginArray {#beginarray_135829219165888}
```jai
BeginArray :: (using deserializer: *Deserializer, name: string) -> bool
```

### BeginArray {#beginarray_135829219170048}
```jai
BeginArray :: (using serializer: *Serializer, name := "")
```

### BeginMap {#beginmap_135829219170464}
```jai
BeginMap :: (using serializer: *Serializer, name := "")
```

### BeginMap {#beginmap_135829219166512}
```jai
BeginMap :: (using deserializer: *Deserializer, name: string) -> bool
```

### BeginMap {#beginmap_135829219166720}
```jai
BeginMap :: (using deserializer: *Deserializer) -> bool
```

### DeserializeContext {#deserializecontext_135829219161936}
```jai
DeserializeContext :: (text: string) -> bool
```

### DeserializeUserData {#deserializeuserdata_135829219161520}
```jai
DeserializeUserData :: (node: *Node, data: *NodeUserData)
```

### EndArray {#endarray_135829219169840}
```jai
EndArray :: (using serializer: *Serializer)
```

### EndArray {#endarray_135829219165680}
```jai
EndArray :: (using deserializer: *Deserializer)
```

### EndMap {#endmap_135829219170256}
```jai
EndMap :: (using serializer: *Serializer)
```

### EndMap {#endmap_135829219166304}
```jai
EndMap :: (using deserializer: *Deserializer)
```

### FindProperty {#findproperty_135829219166928}
```jai
FindProperty :: (using deserializer: *Deserializer, name: string) -> *Deserializer.Property
```

### InitDeserializer {#initdeserializer_135829219167968}
```jai
InitDeserializer :: (using deserializer: *Deserializer)
```

### IsAtEndOfArray {#isatendofarray_135829219165472}
```jai
IsAtEndOfArray :: (using deserializer: *Deserializer) -> bool
```

### IsInArray {#isinarray_135829219167136}
```jai
IsInArray :: inline (using deserializer: *Deserializer) -> bool
```

### IsInMap {#isinmap_135829219167344}
```jai
IsInMap :: inline (using deserializer: *Deserializer) -> bool
```

### LoadStateFromFile {#loadstatefromfile_135829219161104}
```jai
LoadStateFromFile :: (filename := "ohmygui.txt") -> bool
```

### ParseText {#parsetext_135829219167552}
```jai
ParseText :: (deserializer: *Deserializer, text: string) -> bool
```

### ReadBool {#readbool_135829219163808}
```jai
ReadBool :: (using deserializer: *Deserializer, result: *bool) -> bool
```

### ReadBool {#readbool_135829219163600}
```jai
ReadBool :: (using deserializer: *Deserializer, name: string, result: *bool) -> bool
```

### ReadBoolValue {#readboolvalue_135829219164016}
```jai
ReadBoolValue :: (value: Deserializer.Value, result: *bool) -> bool
```

### ReadEnum {#readenum_135829220292064}
```jai
ReadEnum :: (using deserializer: *Deserializer, result: *$T) -> bool
```

### ReadEnum {#readenum_135829220291648}
```jai
ReadEnum :: (using deserializer: *Deserializer, name: string, result: *$T) -> bool
```

### ReadEnumValue {#readenumvalue_135829220292272}
```jai
ReadEnumValue :: (value: Deserializer.Value, result: *$T) -> bool
```

### ReadFloat {#readfloat_135829219164224}
```jai
ReadFloat :: (using deserializer: *Deserializer, name: string, result: *$T/.[float32,float64]) -> bool
```

### ReadFloat {#readfloat_135829219164432}
```jai
ReadFloat :: (using deserializer: *Deserializer, result: *$T/.[float32,float64]) -> bool
```

### ReadFloatValue {#readfloatvalue_135829219164640}
```jai
ReadFloatValue :: (value: Deserializer.Value, result: *$T/.[float32,float64]) -> bool
```

### ReadInt {#readint_135829219164848}
```jai
ReadInt :: (using deserializer: *Deserializer, name: string, result: *$T/.[s8,s16,s32,s64,u8,u16,u32,u64]) -> bool
```

### ReadInt {#readint_135829219165056}
```jai
ReadInt :: (using deserializer: *Deserializer, result: *$T/.[s8,s16,s32,s64,u8,u16,u32,u64]) -> bool
```

### ReadIntValue {#readintvalue_135829219165264}
```jai
ReadIntValue :: (value: Deserializer.Value, result: *$T/.[s8,s16,s32,s64,u8,u16,u32,u64]) -> bool
```

### ReadString {#readstring_135829219162560}
```jai
ReadString :: (using deserializer: *Deserializer, result: *[..]u32) -> bool
```

### ReadString {#readstring_135829219163184}
```jai
ReadString :: (using deserializer: *Deserializer, result: *string) -> bool
```

### ReadString {#readstring_135829219162976}
```jai
ReadString :: (using deserializer: *Deserializer, name: string, result: *string) -> bool
```

### ReadString {#readstring_135829219162352}
```jai
ReadString :: (using deserializer: *Deserializer, name: string, result: *[..]u32) -> bool
```

### ReadStringValue {#readstringvalue_135829219163392}
```jai
ReadStringValue :: (value: Deserializer.Value, result: *string) -> bool
```

### ReadStringValueUnicode {#readstringvalueunicode_135829219162768}
```jai
ReadStringValueUnicode :: (value: Deserializer.Value, result: *[..]u32) -> bool
```

### ReadVector {#readvector_135829220288736}
```jai
ReadVector :: (using deserializer: *Deserializer, result: *$T/.[Vec2f,Vec3f,Vec4f,Vec2b,Vec4b]) -> bool
```

### ReadVector {#readvector_135829220288944}
```jai
ReadVector :: (using deserializer: *Deserializer, name: string, result: *$T/.[Vec2f,Vec3f,Vec4f,Vec2b,Vec4b]) -> bool
```

### ResetDeserializer {#resetdeserializer_135829219167760}
```jai
ResetDeserializer :: (using deserializer: *Deserializer)
```

### SaveStateToFile {#savestatetofile_135829219161312}
```jai
SaveStateToFile :: (filename := "ohmygui.txt") -> bool
```

### SerializeContext {#serializecontext_135829219162144}
```jai
SerializeContext :: () -> string
```

### SerializeUserData {#serializeuserdata_135829219161728}
```jai
SerializeUserData :: (serializer: *Serializer, data: *NodeUserData)
```

### WriteBool {#writebool_135829219168800}
```jai
WriteBool :: (serializer: *Serializer, value: bool)
```

### WriteBool {#writebool_135829219168592}
```jai
WriteBool :: (serializer: *Serializer, name: string, value: bool)
```

### WriteEnum {#writeenum_135829220291856}
```jai
WriteEnum :: (serializer: *Serializer, name: string, value: $T)
```

### WriteEnum {#writeenum_135829220292480}
```jai
WriteEnum :: (serializer: *Serializer, value: $T)
```

### WriteFloat {#writefloat_135829219169008}
```jai
WriteFloat :: (serializer: *Serializer, name: string, value: $T/.[float32,float64])
```

### WriteFloat {#writefloat_135829219169216}
```jai
WriteFloat :: (serializer: *Serializer, value: $T/.[float32,float64])
```

### WriteInt {#writeint_135829219169632}
```jai
WriteInt :: (serializer: *Serializer, value: $T/.[s8,s16,s32,s64,u8,u16,u32,u64])
```

### WriteInt {#writeint_135829219169424}
```jai
WriteInt :: (serializer: *Serializer, name: string, value: $T/.[s8,s16,s32,s64,u8,u16,u32,u64])
```

### WriteString {#writestring_135829219168176}
```jai
WriteString :: (serializer: *Serializer, name: string, value: string)
```

### WriteString {#writestring_135829219168384}
```jai
WriteString :: (serializer: *Serializer, value: string)
```

### WriteVector {#writevector_135829220288528}
```jai
WriteVector :: (serializer: *Serializer, name: string, value: $T/.[Vec2f,Vec3f,Vec4f,Vec2b,Vec4b])
```

