+++
title = 'Widgets/tables.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [TableColumnSortParams](/files/file_Widgets_tables_jai#tablecolumnsortparams_135829218468576) |  |
| [TableData](/files/file_Widgets_tables_jai#tabledata_135829218470576) |  |
| [TableRowStyle](/files/file_Widgets_tables_jai#tablerowstyle_135829218472976) |  |
| [TableSortParams](/files/file_Widgets_tables_jai#tablesortparams_135829218463776) |  |
| [TableStyle](/files/file_Widgets_tables_jai#tablestyle_135829218482576) |  |

Enums:

| Name | Brief Description |
| - | - |
| [TableColumnFlags](/files/file_Widgets_tables_jai#tablecolumnflags_135829219248224) |  |
| [TableFlags](/files/file_Widgets_tables_jai#tableflags_135829219247936) |  |
| [TableSortDirection](/files/file_Widgets_tables_jai#tablesortdirection_135829219249088) |  |

Functions:

| Name | Brief Description |
| - | - |
| [Apply](/files/file_Widgets_tables_jai#apply_135829219126992) |  |
| [ClearTableData](/files/file_Widgets_tables_jai#cleartabledata_135829219126576) |  |
| [GetColumnSortDirection](/files/file_Widgets_tables_jai#getcolumnsortdirection_135829220273136) |  |
| [GetTableSortParams](/files/file_Widgets_tables_jai#gettablesortparams_135829219126784) |  |
| [SetColumnSortDirection](/files/file_Widgets_tables_jai#setcolumnsortdirection_135829220272928) |  |
| [Table](/files/file_Widgets_tables_jai#table_135829220273344) |  |
| [TableAddColumn](/files/file_Widgets_tables_jai#tableaddcolumn_135829220288320) |  |
| [TableAddRow](/files/file_Widgets_tables_jai#tableaddrow_135829219126368) |  |
| [TableGetCell](/files/file_Widgets_tables_jai#tablegetcell_135829219125120) |  |
| [TableHeadersRow](/files/file_Widgets_tables_jai#tableheadersrow_135829219126160) |  |
| [TableNextColumn](/files/file_Widgets_tables_jai#tablenextcolumn_135829219125744) |  |
| [TableNextRow](/files/file_Widgets_tables_jai#tablenextrow_135829219125952) |  |
| [TableSetColumn](/files/file_Widgets_tables_jai#tablesetcolumn_135829219125328) |  |
| [TableSetColumn](/files/file_Widgets_tables_jai#tablesetcolumn_135829219125536) |  |


## Structs
### TableColumnSortParams {#tablecolumnsortparams_135829218468576}

Members:
| Name | Type | Description |
| - | -: | - |
| str_id | string |  |
| direction | TableSortDirection |  |

### TableData {#tabledata_135829218470576}

Members:
| Name | Type | Description |
| - | -: | - |
| content | *Node |  |
| sort_params | TableSortParams |  |
| columns | [..] Column |  |
| current_column | s64 |  |
| flags | TableFlags |  |

**Subtypes:**

Struct ***Column***:
| Name | Type | Description |
| - | -: | - |
| label | string |  |
| str_id | string |  |
| flags | TableColumnFlags |  |
| node_is_new | bool |  |
| node | *Node |  |
| rows | [..] *Node |  |
| previous_row_border_color | RGBA8 |  |
| previous_row_border_size | float32 |  |


### TableRowStyle {#tablerowstyle_135829218472976}

Members:
| Name | Type | Description |
| - | -: | - |
| height | float32 |  |
| border_color | RGBA8 |  |
| border_size | float32 |  |
| cell_padding | Vec4b |  |
| cell_child_align | Vector2 |  |
| background_colors | BoxColors |  |
| alternate_background_colors | BoxColors |  |
| inner_shadow_size | float32 |  |
| inner_shadow_color | RGBA8 |  |

### TableSortParams {#tablesortparams_135829218463776}

Members:
| Name | Type | Description |
| - | -: | - |
| column_params | [..] TableColumnSortParams |  |
| modified | bool |  |

### TableStyle {#tablestyle_135829218482576}

Members:
| Name | Type | Description |
| - | -: | - |
| corner_radiuses | Vector4 |  |
| padding | Vec4b |  |
| border_colors | BoxColors |  |
| border_size | float32 |  |
| vertical_inner_border_colors | BoxColors |  |
| vertical_inner_border_size | float32 |  |
| rows | TableRowStyle |  |
| header_row | TableRowStyle |  |
| header_text | TextStyle |  |
| header_sort_icon_size | float32 |  |
| header_sort_icon_style | (anonymous enum) |  |

**Subtypes:**

Member ***header_sort_icon_style*** (enum):
| Name | Description |
| - | - |
| Arrow |  |
| Chevron |  |


## Enums
### TableColumnFlags {#tablecolumnflags_135829219248224}

Values:
| Name | Description |
| - | - |
| Resizable |  |
| Hideable |  |
| Sortable |  |

### TableFlags {#tableflags_135829219247936}

Values:
| Name | Description |
| - | - |
| FitContent |  |

### TableSortDirection {#tablesortdirection_135829219249088}

Values:
| Name | Description |
| - | - |
| None |  |
| Ascending |  |
| Descending |  |

## Functions
### Apply {#apply_135829219126992}
```jai
Apply :: inline (node: *Node, style: TableRowStyle, alternate: bool)
```

### ClearTableData {#cleartabledata_135829219126576}
```jai
ClearTableData :: (data: *TableData)
```

### GetColumnSortDirection {#getcolumnsortdirection_135829220273136}
```jai
GetColumnSortDirection :: (params: *TableSortParams, str_id: string) -> TableSortDirection, order: int
```

### GetTableSortParams {#gettablesortparams_135829219126784}
```jai
GetTableSortParams :: (table: *Node) -> *TableSortParams
```

### SetColumnSortDirection {#setcolumnsortdirection_135829220272928}
```jai
SetColumnSortDirection :: (params: *TableSortParams, str_id: string, dir: TableSortDirection)
```

### Table {#table_135829220273344}
```jai
Table :: (parent: *Node, flags: TableFlags = 0, style: *TableStyle = null, location := #caller_location) -> *Node
```

### TableAddColumn {#tableaddcolumn_135829220288320}
```jai
TableAddColumn :: (table: *Node, label: string, str_id: string, initial_size: Size1D = .{kind=.FillParent, value=1}, flags: TableColumnFlags = 0)
```

### TableAddRow {#tableaddrow_135829219126368}
```jai
TableAddRow :: (table: *Node, style: *TableRowStyle)
```

### TableGetCell {#tablegetcell_135829219125120}
```jai
TableGetCell :: (table: *Node) -> *Node
```

### TableHeadersRow {#tableheadersrow_135829219126160}
```jai
TableHeadersRow :: (table: *Node)
```

### TableNextColumn {#tablenextcolumn_135829219125744}
```jai
TableNextColumn :: (table: *Node) -> cell: *Node
```

### TableNextRow {#tablenextrow_135829219125952}
```jai
TableNextRow :: (table: *Node, style: *TableRowStyle = null) -> cell: *Node
```

### TableSetColumn {#tablesetcolumn_135829219125328}
```jai
TableSetColumn :: (table: *Node, str_id: string) -> cell: *Node
```

### TableSetColumn {#tablesetcolumn_135829219125536}
```jai
TableSetColumn :: (table: *Node, index: int) -> cell: *Node
```

