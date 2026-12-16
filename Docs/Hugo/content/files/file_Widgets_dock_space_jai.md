+++
title = 'Widgets/dock_space.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [DockNode](/files/file_Widgets_dock_space_jai#docknode_135829218466576) |  |
| [DockSpaceStyle](/files/file_Widgets_dock_space_jai#dockspacestyle_135829218493776) |  |
| [GlobalDockSpaceData](/files/file_Widgets_dock_space_jai#globaldockspacedata_135829218490976) |  |

Enums:

| Name | Brief Description |
| - | - |
| [DockNodeSplit](/files/file_Widgets_dock_space_jai#docknodesplit_135829219249376) |  |
| [DockNodeSplitDirection](/files/file_Widgets_dock_space_jai#docknodesplitdirection_135829219250528) |  |

Functions:

| Name | Brief Description |
| - | - |
| [CreateDockNode](/files/file_Widgets_dock_space_jai#createdocknode_135829219129280) |  |
| [DockSpace](/files/file_Widgets_dock_space_jai#dockspace_135829219127200) |  |
| [DockSpace](/files/file_Widgets_dock_space_jai#dockspace_135829219127408) |  |
| [DockSubwindow](/files/file_Widgets_dock_space_jai#docksubwindow_135829220274176) |  |
| [DockSubwindow](/files/file_Widgets_dock_space_jai#docksubwindow_135829220273968) |  |
| [FreeDockNode](/files/file_Widgets_dock_space_jai#freedocknode_135829219129072) |  |
| [GetHoveredDockSpaceAndSplit](/files/file_Widgets_dock_space_jai#gethovereddockspaceandsplit_135829220273552) |  |
| [GetSubwindowDockNode](/files/file_Widgets_dock_space_jai#getsubwindowdocknode_135829219127616) |  |
| [GetSubwindowDockNode](/files/file_Widgets_dock_space_jai#getsubwindowdocknode_135829219127824) |  |
| [MergeDockNode](/files/file_Widgets_dock_space_jai#mergedocknode_135829219128032) |  |
| [ProcessDockNodeSplitRequests](/files/file_Widgets_dock_space_jai#processdocknodesplitrequests_135829219128864) |  |
| [RemoveDockNode](/files/file_Widgets_dock_space_jai#removedocknode_135829219128240) |  |
| [RemoveEmptyDockNodes](/files/file_Widgets_dock_space_jai#removeemptydocknodes_135829219128656) |  |
| [SplitDockNode](/files/file_Widgets_dock_space_jai#splitdocknode_135829220273760) |  |
| [UndockSubwindow](/files/file_Widgets_dock_space_jai#undocksubwindow_135829219128448) |  |


## Structs
### DockNode {#docknode_135829218466576}

Members:
| Name | Type | Description |
| - | -: | - |
| parent | *DockNode |  |
| children | [2] *DockNode |  |
| docked_subwindows | [..] u64 |  |
| split_dir | DockNodeSplitDirection |  |
| fill_ratio | float32 |  |
| created_by_docking | bool |  |
| split_request | DockNodeSplit |  |
| split_dock_requests | [..] u64 |  |
| show_split_hints | bool |  |
| show_target_split | bool |  |
| target_split | DockNodeSplit |  |
| node | *Node |  |
| tab_bar | *Node |  |
| split_hints | (anonymous struct) |  |

**Subtypes:**

Member ***split_hints*** (struct):
| Name | Type | Description |
| - | -: | - |
| left | *Node |  |
| right | *Node |  |
| top | *Node |  |
| bottom | *Node |  |
| center | *Node |  |


### DockSpaceStyle {#dockspacestyle_135829218493776}

Members:
| Name | Type | Description |
| - | -: | - |
| tab_bar | BoxStyle |  |
| tab | TabStyle |  |
| resize_handle | StateStyle(T=BoxStyle) |  |
| resize_handle_size | float32 |  |
| background | BoxStyle |  |
| target_split | BoxStyle |  |
| split_hint | BoxStyle |  |

### GlobalDockSpaceData {#globaldockspacedata_135829218490976}

Members:
| Name | Type | Description |
| - | -: | - |
| root_dock_nodes | HashMap(Key=u64, Value=*DockNode) |  |

**Subtypes:**


## Enums
### DockNodeSplit {#docknodesplit_135829219249376}

Values:
| Name | Description |
| - | - |
| None |  |
| Top |  |
| Bottom |  |
| Left |  |
| Right |  |

### DockNodeSplitDirection {#docknodesplitdirection_135829219250528}

Values:
| Name | Description |
| - | - |
| None |  |
| Horizontal |  |
| Vertical |  |

## Functions
### CreateDockNode {#createdocknode_135829219129280}
```jai
CreateDockNode :: (parent: *DockNode) -> *DockNode
```

### DockSpace {#dockspace_135829219127200}
```jai
DockSpace :: (parent: *Node, id: ID, dock_node: *DockNode, style: *DockSpaceStyle = null) -> *Node
```

### DockSpace {#dockspace_135829219127408}
```jai
DockSpace :: (parent: *Node, str_id: string, style: *DockSpaceStyle = null) -> *Node, *DockNode
```

### DockSubwindow {#docksubwindow_135829220274176}
```jai
DockSubwindow :: inline (node: *DockNode, subwindow_str_id: string, split: DockNodeSplit = .None) -> bool
```

### DockSubwindow {#docksubwindow_135829220273968}
```jai
DockSubwindow :: (node: *DockNode, subwindow_id: ID, split: DockNodeSplit = .None) -> bool
```

### FreeDockNode {#freedocknode_135829219129072}
```jai
FreeDockNode :: (node: *DockNode)
```

### GetHoveredDockSpaceAndSplit {#gethovereddockspaceandsplit_135829220273552}
```jai
GetHoveredDockSpaceAndSplit :: () -> *DockNode, is_hovering_split: bool, DockNodeSplit
```

### GetSubwindowDockNode {#getsubwindowdocknode_135829219127616}
```jai
GetSubwindowDockNode :: (subwindow_id: ID) -> content: *Node, dock_node: *DockNode
```

### GetSubwindowDockNode {#getsubwindowdocknode_135829219127824}
```jai
GetSubwindowDockNode :: inline (subwindow_str_id: string) -> content: *Node, dock_node: *DockNode
```

### MergeDockNode {#mergedocknode_135829219128032}
```jai
MergeDockNode :: (parent: *DockNode, child_index: int) -> bool
```

### ProcessDockNodeSplitRequests {#processdocknodesplitrequests_135829219128864}
```jai
ProcessDockNodeSplitRequests :: ()
```

### RemoveDockNode {#removedocknode_135829219128240}
```jai
RemoveDockNode :: (node: *DockNode) -> bool
```

### RemoveEmptyDockNodes {#removeemptydocknodes_135829219128656}
```jai
RemoveEmptyDockNodes :: ()
```

### SplitDockNode {#splitdocknode_135829220273760}
```jai
SplitDockNode :: (node: *DockNode, split: DockNodeSplit) -> *DockNode
```

### UndockSubwindow {#undocksubwindow_135829219128448}
```jai
UndockSubwindow :: (node: *DockNode, subwindow_id: ID) -> bool
```

