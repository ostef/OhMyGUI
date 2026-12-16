+++
title = 'Widgets/grid_view.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [GridViewData](/files/file_Widgets_grid_view_jai#gridviewdata_135829218472576) |  |
| [GridViewStyle](/files/file_Widgets_grid_view_jai#gridviewstyle_135829218480176) |  |

Functions:

| Name | Brief Description |
| - | - |
| [GridView](/files/file_Widgets_grid_view_jai#gridview_135829220261696) | Grid of fixed size items, wrapping to the available width. |
| [GridViewNextItem](/files/file_Widgets_grid_view_jai#gridviewnextitem_135829220232784) | Add an item to a GridView. |


## Structs
### GridViewData {#gridviewdata_135829218472576}

Members:
| Name | Type | Description |
| - | -: | - |
| item_size | Vector2 |  |
| item_count | s64 |  |
| num_columns | s64 |  |
| next_item_index | s64 |  |
| first_visible_row | s64 |  |
| last_visible_row | s64 |  |
| current_row | *Node |  |
| added_bottom_spacer | bool |  |

### GridViewStyle {#gridviewstyle_135829218480176}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |

## Functions
### GridView {#gridview_135829220261696}
```jai
GridView :: (parent: *Node, item_size: Vec2f, item_count := -1, style: *GridViewStyle = null, location := #caller_location) -> *Node
```

Items are added with GridViewNextItem. When the number of items is known, rows that are far from the visible area are replaced by spacers and GridViewNextItem returns null for their items, which keeps large grids cheap.

See also:
* GridViewNextItem

### GridViewNextItem {#gridviewnextitem_135829220232784}
```jai
GridViewNextItem :: (grid: *Node) -> cell: *Node
```

Add an item to a GridView.

**Returns:** The cell to fill, or null if the item is not visible and should be skipped.

