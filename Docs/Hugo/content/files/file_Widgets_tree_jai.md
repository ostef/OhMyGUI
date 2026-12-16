+++
title = 'Widgets/tree.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [TreeNodeData](/files/file_Widgets_tree_jai#treenodedata_135829218469376) |  |
| [TreeNodeStyle](/files/file_Widgets_tree_jai#treenodestyle_135829218494976) |  |

Enums:

| Name | Brief Description |
| - | - |
| [TreeNodeFlags](/files/file_Widgets_tree_jai#treenodeflags_135829219253984) |  |

Functions:

| Name | Brief Description |
| - | - |
| [CollapsingHeader](/files/file_Widgets_tree_jai#collapsingheader_135829220278336) | Collapsible header widget. |
| [TreeNode](/files/file_Widgets_tree_jai#treenode_135829220278544) | Collapsible tree node widget. |


## Structs
### TreeNodeData {#treenodedata_135829218469376}

Members:
| Name | Type | Description |
| - | -: | - |
| opened | bool |  |

**Subtypes:**


### TreeNodeStyle {#treenodestyle_135829218494976}

Members:
| Name | Type | Description |
| - | -: | - |
| tree_item | StateStyle(T=ButtonStateStyle) |  |
| arrow_size | float32 |  |
| arrow_style | (anonymous enum) |  |
| indent | s8 |  |

**Subtypes:**

Member ***arrow_style*** (enum):
| Name | Description |
| - | - |
| Arrow |  |
| Chevron |  |


## Enums
### TreeNodeFlags {#treenodeflags_135829219253984}

Values:
| Name | Description |
| - | - |
| Leaf |  |
| OpenByDefault |  |
| NoIndent |  |
| Selected |  |
| OpenOnArrowClick |  |
| OpenOnDoubleClick |  |
| ForceOpen |  |

## Functions
### CollapsingHeader {#collapsingheader_135829220278336}
```jai
CollapsingHeader :: (parent: *Node, text: string, flags: TreeNodeFlags = 0, style: *TreeNodeStyle = null, location := #caller_location) -> contents: *Node, tree_item: *Node, tree_node: *Node
```

Collapsible header widget.

### TreeNode {#treenode_135829220278544}
```jai
TreeNode :: (parent: *Node, text: string, flags: TreeNodeFlags = 0, style: *TreeNodeStyle = null, location := #caller_location) -> contents: *Node, tree_item: *Node, tree_node: *Node
```

Collapsible tree node widget.

