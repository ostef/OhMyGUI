+++
title = 'hash_map.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [HashMap](/files/file_hash_map_jai#hashmap_135829218490176) |  |

Functions:

| Name | Brief Description |
| - | - |
| [HashMapClear](/files/file_hash_map_jai#hashmapclear_135829220253584) |  |
| [HashMapContains](/files/file_hash_map_jai#hashmapcontains_135829220252336) |  |
| [HashMapFree](/files/file_hash_map_jai#hashmapfree_135829220253792) |  |
| [HashMapGet](/files/file_hash_map_jai#hashmapget_135829220251712) |  |
| [HashMapGet](/files/file_hash_map_jai#hashmapget_135829220251920) |  |
| [HashMapGetPtr](/files/file_hash_map_jai#hashmapgetptr_135829220252128) |  |
| [HashMapGrow](/files/file_hash_map_jai#hashmapgrow_135829220253376) |  |
| [HashMapInit](/files/file_hash_map_jai#hashmapinit_135829220254000) |  |
| [HashMapInsert](/files/file_hash_map_jai#hashmapinsert_135829220252752) |  |
| [HashMapInsert](/files/file_hash_map_jai#hashmapinsert_135829220252960) |  |
| [HashMapProbe](/files/file_hash_map_jai#hashmapprobe_135829220253168) |  |
| [HashMapRemove](/files/file_hash_map_jai#hashmapremove_135829220252544) |  |
| [for_expansion](/files/file_hash_map_jai#for_expansion_135829221081216) |  |


## Structs
### HashMap {#hashmap_135829218490176}

Members:
| Name | Type | Description |
| - | -: | - |
| count | void |  |
| allocated | void |  |
| occupied | void |  |
| entries | void |  |
| allocator | void |  |

**Subtypes:**

Struct ***Entry***:
| Name | Type | Description |
| - | -: | - |
| hash | void |  |
| key | void |  |
| value | void |  |


## Functions
### HashMapClear {#hashmapclear_135829220253584}
```jai
HashMapClear :: (using map: *HashMap)
```

### HashMapContains {#hashmapcontains_135829220252336}
```jai
HashMapContains :: inline (map: *HashMap, key: map.Key) -> bool
```

### HashMapFree {#hashmapfree_135829220253792}
```jai
HashMapFree :: (using map: *HashMap)
```

### HashMapGet {#hashmapget_135829220251712}
```jai
HashMapGet :: inline (map: *HashMap, key: map.Key) -> map.Value, found: bool
```

### HashMapGet {#hashmapget_135829220251920}
```jai
HashMapGet :: inline (map: *HashMap, key: map.Key, fallback: map.Value) -> map.Value, found: bool
```

### HashMapGetPtr {#hashmapgetptr_135829220252128}
```jai
HashMapGetPtr :: inline (map: *HashMap, key: map.Key) -> *map.Value
```

### HashMapGrow {#hashmapgrow_135829220253376}
```jai
HashMapGrow :: (map: *HashMap)
```

### HashMapInit {#hashmapinit_135829220254000}
```jai
HashMapInit :: (map: *HashMap, capacity: s64)
```

### HashMapInsert {#hashmapinsert_135829220252752}
```jai
HashMapInsert :: inline (map: *HashMap, key: map.Key, value: map.Value) -> *map.Value, is_new: bool
```

### HashMapInsert {#hashmapinsert_135829220252960}
```jai
HashMapInsert :: (map: *HashMap, key: map.Key, $initialize_if_new := true) -> *map.Value, is_new: bool
```

### HashMapProbe {#hashmapprobe_135829220253168}
```jai
HashMapProbe :: (map: *HashMap, key: map.Key) -> hash: map.HashType, index: s64, is_present: bool
```

### HashMapRemove {#hashmapremove_135829220252544}
```jai
HashMapRemove :: (map: *HashMap, key: map.Key) -> found: bool, removed: map.Value, removed_key: map.Key
```

### for_expansion {#for_expansion_135829221081216}
```jai
for_expansion :: (map: *HashMap, body: Code, flags: For_Flags)
```

