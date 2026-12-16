+++
title = 'layout.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [Size1D](/files/file_layout_jai#size1d_135829218471776) | Layout size description for one axis. |
| [Size2D](/files/file_layout_jai#size2d_135829218485776) | Layout size description on the X and Y axes. |

Enums:

| Name | Brief Description |
| - | - |
| [Axis](/files/file_layout_jai#axis_135829219252832) |  |
| [AxisFlags](/files/file_layout_jai#axisflags_135829219253120) |  |
| [LayoutMode](/files/file_layout_jai#layoutmode_135829219253408) | Layout mode of a node's children. |

Functions:

| Name | Brief Description |
| - | - |
| [GetCrossAxis](/files/file_layout_jai#getcrossaxis_135829220282288) |  |
| [GetLayoutAxis](/files/file_layout_jai#getlayoutaxis_135829220280000) |  |
| [GetLayoutAxis](/files/file_layout_jai#getlayoutaxis_135829220282080) |  |
| [IsLayoutReverseDirection](/files/file_layout_jai#islayoutreversedirection_135829220241312) |  |
| [IsLayoutReverseDirection](/files/file_layout_jai#islayoutreversedirection_135829220279792) |  |
| [LayoutFillAndPercentSizing](/files/file_layout_jai#layoutfillandpercentsizing_135829220281664) |  |
| [LayoutFixedAndFitSizing](/files/file_layout_jai#layoutfixedandfitsizing_135829220281872) |  |
| [LayoutNodes](/files/file_layout_jai#layoutnodes_135829220240688) |  |
| [LayoutPosition](/files/file_layout_jai#layoutposition_135829220240480) |  |
| [LayoutWrapText](/files/file_layout_jai#layoutwraptext_135829220240272) |  |
| [MergeSort](/files/file_layout_jai#mergesort_135829220241104) |  |
| [SizeFill](/files/file_layout_jai#sizefill_135829220241728) | Fill the remainder after all siblings have been sized. `value` is normalized between siblings (two siblings at fill{2} is the same then fill{1}). |
| [SizeFit](/files/file_layout_jai#sizefit_135829220241520) |  |
| [SizePercent](/files/file_layout_jai#sizepercent_135829220241936) |  |
| [SizePx](/files/file_layout_jai#sizepx_135829220242144) |  |
| [SortChildren](/files/file_layout_jai#sortchildren_135829220240896) |  |


## Structs
### Size1D {#size1d_135829218471776}
Layout size description for one axis.

Members:
| Name | Type | Description |
| - | -: | - |
| kind | Kind |  |
| value | float32 |  |

**Subtypes:**

Enum ***Kind***:
| Name | Description |
| - | - |
| Pixels | Size is a fixed pixel value. |
| ParentPercent | Size is a multiple of the parent's size. |
| FillParent | Size fills the remainder after all siblings have been sized. `value` is normalized between siblings (two siblings at fill{2} is the same then fill{1}). |
| FitChildren | Size is the sum of the children's size, plus padding and child gap. |


### Size2D {#size2d_135829218485776}
Layout size description on the X and Y axes.

Members:
| Name | Type | Description |
| - | -: | - |
| x | Size1D |  |
| y | Size1D |  |

## Enums
### Axis {#axis_135829219252832}

Values:
| Name | Description |
| - | - |
| X |  |
| Y |  |

### AxisFlags {#axisflags_135829219253120}

Values:
| Name | Description |
| - | - |
| X |  |
| Y |  |

### LayoutMode {#layoutmode_135829219253408}
The layout mode only affects the children's position.

Values:
| Name | Description |
| - | - |
| None | Do not position children. |
| LeftToRight | Position children from left-to-right. Children declared first appear leftmost. Child alignment goes from left to right. |
| RightToLeft | Position children from right-to-left. Children declared first appear rightmost. Child alignment goes from right to left. |
| TopToBottom | Position children from top-to-bottom. Children declared first appear topmost. Child alignment goes from top to bottom. |
| BottomToTop | Position children from bottom-to-top. Children declared first appear bottommost. Child alignment goes from bottom to top. |

## Functions
### GetCrossAxis {#getcrossaxis_135829220282288}
```jai
GetCrossAxis :: inline (axis: Axis) -> Axis
```

### GetLayoutAxis {#getlayoutaxis_135829220280000}
```jai
GetLayoutAxis :: inline (mode: LayoutMode) -> Axis
```

### GetLayoutAxis {#getlayoutaxis_135829220282080}
```jai
GetLayoutAxis :: inline (node: *Node) -> Axis
```

### IsLayoutReverseDirection {#islayoutreversedirection_135829220241312}
```jai
IsLayoutReverseDirection :: inline (node: *Node) -> bool, float
```

### IsLayoutReverseDirection {#islayoutreversedirection_135829220279792}
```jai
IsLayoutReverseDirection :: inline (mode: LayoutMode) -> bool, float
```

### LayoutFillAndPercentSizing {#layoutfillandpercentsizing_135829220281664}
```jai
LayoutFillAndPercentSizing :: (node: *Node, axis: Axis)
```

### LayoutFixedAndFitSizing {#layoutfixedandfitsizing_135829220281872}
```jai
LayoutFixedAndFitSizing :: (node: *Node, axis: Axis)
```

### LayoutNodes {#layoutnodes_135829220240688}
```jai
LayoutNodes :: (root: *Node)
```

### LayoutPosition {#layoutposition_135829220240480}
```jai
LayoutPosition :: (node: *Node)
```

### LayoutWrapText {#layoutwraptext_135829220240272}
```jai
LayoutWrapText :: (node: *Node)
```

### MergeSort {#mergesort_135829220241104}
```jai
MergeSort :: (first: *Node) -> *Node
```

### SizeFill {#sizefill_135829220241728}
```jai
SizeFill :: inline (ratio := 1.0) -> Size1D
```

Fill the remainder after all siblings have been sized. `value` is normalized between siblings (two siblings at fill{2} is the same then fill{1}). On the cross layout axis, value is ignored and the node always fills all the available space.

### SizeFit {#sizefit_135829220241520}
```jai
SizeFit :: inline () -> Size1D
```

### SizePercent {#sizepercent_135829220241936}
```jai
SizePercent :: inline (value: float) -> Size1D
```

### SizePx {#sizepx_135829220242144}
```jai
SizePx :: inline (value: float) -> Size1D
```

### SortChildren {#sortchildren_135829220240896}
```jai
SortChildren :: (node: *Node)
```

