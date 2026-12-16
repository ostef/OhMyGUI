+++
title = 'node.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [Node](/files/file_node_jai#node_135829218487776) | UI element tree node |
| [NodeUserData](/files/file_node_jai#nodeuserdata_135829218461776) | Base struct for a `Node` user data |
| [NodeUserDataCallbacks](/files/file_node_jai#nodeuserdatacallbacks_135829218467776) | Struct containing callbacks for attached user data. |

Enums:

| Name | Brief Description |
| - | - |
| [NodeFlags](/files/file_node_jai#nodeflags_135829219251968) |  |
| [NodeInteractingMouseButtons](/files/file_node_jai#nodeinteractingmousebuttons_135829219257728) | Current and last frame mouse interaction |
| [NodeState](/files/file_node_jai#nodestate_135829219251104) | Describes the interaction state of a `Node`. |
| [NodeStateFlags](/files/file_node_jai#nodestateflags_135829219258880) | Current and last frame `Node` states |
| [NodeStylingFlags](/files/file_node_jai#nodestylingflags_135829219251680) |  |

Functions:

| Name | Brief Description |
| - | - |
| [AddUserData](/files/file_node_jai#adduserdata_135829219156112) |  |
| [AddUserData](/files/file_node_jai#adduserdata_135829221084752) |  |
| [AddUserData](/files/file_node_jai#adduserdata_135829221084960) |  |
| [AddUserData](/files/file_node_jai#adduserdata_135829221085168) |  |
| [AllocNode](/files/file_node_jai#allocnode_135829219155072) |  |
| [BringForward](/files/file_node_jai#bringforward_135829219149664) | Bing a Node on top of its siblings. |
| [Children](/files/file_node_jai#children_135829221084128) | Iterate over a node's children. |
| [DefaultHitTest](/files/file_node_jai#defaulthittest_135829219157776) |  |
| [FindNode](/files/file_node_jai#findnode_135829219151952) |  |
| [FindNode](/files/file_node_jai#findnode_135829219152160) |  |
| [FindPrevFrameNode](/files/file_node_jai#findprevframenode_135829219151536) |  |
| [FindPrevFrameNode](/files/file_node_jai#findprevframenode_135829219151744) |  |
| [FreeNode](/files/file_node_jai#freenode_135829219154864) |  |
| [GetBackgroundBlurSize](/files/file_node_jai#getbackgroundblursize_135829219136352) |  |
| [GetBorderEdges](/files/file_node_jai#getborderedges_135829220276880) |  |
| [GetID](/files/file_node_jai#getid_135829221086208) |  |
| [GetID](/files/file_node_jai#getid_135829219152784) |  |
| [GetID](/files/file_node_jai#getid_135829219153408) |  |
| [GetID](/files/file_node_jai#getid_135829219152992) |  |
| [GetID](/files/file_node_jai#getid_135829219153200) |  |
| [GetNode](/files/file_node_jai#getnode_135829219150496) | Get or declare a new Node. |
| [GetNode](/files/file_node_jai#getnode_135829219150912) | Get or declare a new Node with a Source_Code_Location id. |
| [GetNode](/files/file_node_jai#getnode_135829219150704) | Get or declare a new Node with a string id. |
| [GetNodeByGlobalID](/files/file_node_jai#getnodebyglobalid_135829219152576) | Get a node by its global ID. |
| [GetNodeStylingFlags](/files/file_node_jai#getnodestylingflags_135829220272720) |  |
| [GetNodeUserDataCallbacks](/files/file_node_jai#getnodeuserdatacallbacks_135829221083920) |  |
| [GetPopupNode](/files/file_node_jai#getpopupnode_135829219150288) | Get or declare a new popup Node in a Window. |
| [GetPopupNode](/files/file_node_jai#getpopupnode_135829219149872) | Get or declare a new popup Node in a Window. |
| [GetPopupNode](/files/file_node_jai#getpopupnode_135829219150080) | Get or declare a new popup Node in a Window. |
| [GetPopupRoot](/files/file_node_jai#getpopuproot_135829219151120) | Get a Window's popup root node. |
| [GetRoot](/files/file_node_jai#getroot_135829219151328) | Get a Window's root Node. |
| [GetState](/files/file_node_jai#getstate_135829220276464) |  |
| [GetState](/files/file_node_jai#getstate_135829220276048) |  |
| [GetStateLastFrame](/files/file_node_jai#getstatelastframe_135829220275840) |  |
| [GetStateLastFrame](/files/file_node_jai#getstatelastframe_135829220276256) |  |
| [GetTextEffects](/files/file_node_jai#gettexteffects_135829220276672) |  |
| [GetTypeID](/files/file_node_jai#gettypeid_135829221086000) |  |
| [GetUserData](/files/file_node_jai#getuserdata_135829219155280) |  |
| [GetUserData](/files/file_node_jai#getuserdata_135829221085376) |  |
| [GetUserData](/files/file_node_jai#getuserdata_135829221085792) |  |
| [GetUserData](/files/file_node_jai#getuserdata_135829221085584) |  |
| [IsDisabled](/files/file_node_jai#isdisabled_135829219154032) |  |
| [IsHovered](/files/file_node_jai#ishovered_135829219157152) |  |
| [IsInTree](/files/file_node_jai#isintree_135829219156736) | Check if a Node is a descendant of another. |
| [IsInTree](/files/file_node_jai#isintree_135829219156944) | Check if a Node is a descendant of another. |
| [IsTopmostHoveredFocusable](/files/file_node_jai#istopmosthoveredfocusable_135829219157360) | Is the node the first focusable node directly under the mouse? |
| [MouseHitsNode](/files/file_node_jai#mousehitsnode_135829219157568) |  |
| [PopDisabled](/files/file_node_jai#popdisabled_135829219154240) |  |
| [PopID](/files/file_node_jai#popid_135829219153616) |  |
| [PopRecycledUserData](/files/file_node_jai#poprecycleduserdata_135829219156528) |  |
| [PrevFrameChildren](/files/file_node_jai#prevframechildren_135829221084336) | Iterate over a node's previous frame children. |
| [PushChild](/files/file_node_jai#pushchild_135829219154656) |  |
| [PushDisabled](/files/file_node_jai#pushdisabled_135829219154448) |  |
| [PushID](/files/file_node_jai#pushid_135829219153824) |  |
| [RecycleUserData](/files/file_node_jai#recycleuserdata_135829219156320) |  |
| [SetBackgroundBlurSize](/files/file_node_jai#setbackgroundblursize_135829219136560) |  |
| [SetBorderColor](/files/file_node_jai#setbordercolor_135829219141136) |  |
| [SetBorderColor](/files/file_node_jai#setbordercolor_135829219140928) |  |
| [SetBorderColor](/files/file_node_jai#setbordercolor_135829219140720) |  |
| [SetBorderColors](/files/file_node_jai#setbordercolors_135829219140304) |  |
| [SetBorderColors](/files/file_node_jai#setbordercolors_135829219140512) |  |
| [SetBorderInset](/files/file_node_jai#setborderinset_135829219139888) |  |
| [SetBorderSize](/files/file_node_jai#setbordersize_135829219140096) |  |
| [SetChildAlign](/files/file_node_jai#setchildalign_135829219143632) |  |
| [SetChildAlign](/files/file_node_jai#setchildalign_135829219143424) |  |
| [SetChildGap](/files/file_node_jai#setchildgap_135829219144256) |  |
| [SetChildGap](/files/file_node_jai#setchildgap_135829219143840) |  |
| [SetChildGap](/files/file_node_jai#setchildgap_135829219144048) |  |
| [SetCornerRadius](/files/file_node_jai#setcornerradius_135829219142800) |  |
| [SetCornerRadiuses](/files/file_node_jai#setcornerradiuses_135829219142592) |  |
| [SetCornerRadiuses](/files/file_node_jai#setcornerradiuses_135829219142384) |  |
| [SetDraw](/files/file_node_jai#setdraw_135829220287488) |  |
| [SetFillColor](/files/file_node_jai#setfillcolor_135829219142176) |  |
| [SetFillColor](/files/file_node_jai#setfillcolor_135829219141760) |  |
| [SetFillColor](/files/file_node_jai#setfillcolor_135829219141968) |  |
| [SetFillColors](/files/file_node_jai#setfillcolors_135829219141552) |  |
| [SetFillColors](/files/file_node_jai#setfillcolors_135829219141344) |  |
| [SetHeight](/files/file_node_jai#setheight_135829219148000) |  |
| [SetHeight](/files/file_node_jai#setheight_135829219147792) |  |
| [SetHitTest](/files/file_node_jai#sethittest_135829221086624) |  |
| [SetImage](/files/file_node_jai#setimage_135829220291232) |  |
| [SetInnerShadowColor](/files/file_node_jai#setinnershadowcolor_135829219137392) |  |
| [SetInnerShadowColor](/files/file_node_jai#setinnershadowcolor_135829219137600) |  |
| [SetInnerShadowColor](/files/file_node_jai#setinnershadowcolor_135829219137184) |  |
| [SetInnerShadowOpacity](/files/file_node_jai#setinnershadowopacity_135829219136976) |  |
| [SetInnerShadowSize](/files/file_node_jai#setinnershadowsize_135829219136768) |  |
| [SetLayout](/files/file_node_jai#setlayout_135829220279584) |  |
| [SetMaxHeight](/files/file_node_jai#setmaxheight_135829219147168) |  |
| [SetMaxHeightFit](/files/file_node_jai#setmaxheightfit_135829219146960) |  |
| [SetMaxSize](/files/file_node_jai#setmaxsize_135829219145296) |  |
| [SetMaxSize](/files/file_node_jai#setmaxsize_135829219145088) |  |
| [SetMaxWidth](/files/file_node_jai#setmaxwidth_135829219148624) |  |
| [SetMaxWidthFit](/files/file_node_jai#setmaxwidthfit_135829219148416) |  |
| [SetMinHeight](/files/file_node_jai#setminheight_135829219147584) |  |
| [SetMinHeightFit](/files/file_node_jai#setminheightfit_135829219147376) |  |
| [SetMinMaxHeight](/files/file_node_jai#setminmaxheight_135829219146752) |  |
| [SetMinMaxWidth](/files/file_node_jai#setminmaxwidth_135829219148208) |  |
| [SetMinSize](/files/file_node_jai#setminsize_135829219145712) |  |
| [SetMinSize](/files/file_node_jai#setminsize_135829219145920) |  |
| [SetMinSizeFit](/files/file_node_jai#setminsizefit_135829219145504) |  |
| [SetMinWidth](/files/file_node_jai#setminwidth_135829219149040) |  |
| [SetMinWidthFit](/files/file_node_jai#setminwidthfit_135829219148832) |  |
| [SetOuterShadowColor](/files/file_node_jai#setoutershadowcolor_135829219138432) |  |
| [SetOuterShadowColor](/files/file_node_jai#setoutershadowcolor_135829219138640) |  |
| [SetOuterShadowColor](/files/file_node_jai#setoutershadowcolor_135829219138224) |  |
| [SetOuterShadowOffset](/files/file_node_jai#setoutershadowoffset_135829219138848) |  |
| [SetOuterShadowOffset](/files/file_node_jai#setoutershadowoffset_135829219139056) |  |
| [SetOuterShadowOpacity](/files/file_node_jai#setoutershadowopacity_135829219138016) |  |
| [SetOuterShadowSize](/files/file_node_jai#setoutershadowsize_135829219137808) |  |
| [SetPadding](/files/file_node_jai#setpadding_135829219144464) |  |
| [SetPadding](/files/file_node_jai#setpadding_135829219144880) |  |
| [SetPadding](/files/file_node_jai#setpadding_135829219144672) |  |
| [SetSize](/files/file_node_jai#setsize_135829219146544) |  |
| [SetSize](/files/file_node_jai#setsize_135829219146128) |  |
| [SetSize](/files/file_node_jai#setsize_135829219146336) |  |
| [SetText](/files/file_node_jai#settext_135829219143008) |  |
| [SetText](/files/file_node_jai#settext_135829219143216) |  |
| [SetTextColor](/files/file_node_jai#settextcolor_135829219139264) |  |
| [SetTextColor](/files/file_node_jai#settextcolor_135829219139680) |  |
| [SetTextColor](/files/file_node_jai#settextcolor_135829219139472) |  |
| [SetUserData](/files/file_node_jai#setuserdata_135829219155904) |  |
| [SetUserData](/files/file_node_jai#setuserdata_135829219155488) |  |
| [SetUserData](/files/file_node_jai#setuserdata_135829219155696) |  |
| [SetWidth](/files/file_node_jai#setwidth_135829219149456) |  |
| [SetWidth](/files/file_node_jai#setwidth_135829219149248) |  |
| [TouchNode](/files/file_node_jai#touchnode_135829219152368) | Make a node live for the current frame. |
| [UserData](/files/file_node_jai#userdata_135829221084544) | Iterate over a node's attached user data. |


## Structs
### Node {#node_135829218487776}
Nodes are the core building block of a UI. They contain all the information required to perform the layout calculations, as well as styling information and attached user data. Nodes form a tree structure, with each children enclosed and clipped by its parent.

Members:
| Name | Type | Description |
| - | -: | - |
| id | u64 | Global ID (local ID combined with the parent's global ID). |
| local_id | u64 | Local ID within the parent, unique within the node's siblings. |
| index | Bucket_Locator | Index in the node_pool Bucket_Array. |
| draw | procedure (*DrawList, *Node) -> bool |  |
| hit_test | procedure (*Node, Vector2) -> bool | Hit test function. Change this to perform custom hit test logic. Clipping test must be performed inside this function manually. |
| last_used_on_frame | u32 | Keeps track of when the node was last declared. If a node was not declared during the current frame it is freed. |
| z_index | s32 | Used when the parent wants to sort children. After sorting this is set to the actual index in the list of children. |
| user_data | *NodeUserData | Attached user data. |
| window | *Window | UI window the node was declared in. |
| parent | *Node |  |
| tree | (anonymous struct) |  |
| tree_last_frame | (anonymous struct) |  |
| layout | (anonymous struct) | Computed during the layout phase at the end of the frame. Before then it refers to the layout results of the previous frame. |
| properties | (anonymous struct) | User controlled properties that affect the layout, reset each frame except for scroll and offset |
| styling | (anonymous struct) | Styling properties, reset each frame. These do not affect the hit-test or layout results and are purely visual. |
| state_flags | NodeStateFlags | The state combination of the node in the current and last frames. |
| interacting_mouse_buttons | NodeInteractingMouseButtons | The mouse button(s) that are interacting with the node in the current and last frames. |

**Subtypes:**

Member ***tree*** (struct):
| Name | Type | Description |
| - | -: | - |
| first_child | *Node |  |
| last_child | *Node |  |
| next_sibling | *Node |  |
| num_children | s32 |  |

Member ***layout*** (struct):
| Name | Type | Description |
| - | -: | - |
| size | Vector2 |  |
| children_size | Vector2 |  |
| relative_position | Vector2 |  |
| rect | Vector4 |  |
| clipped_rect | Vector4 |  |

Member ***properties*** (struct):
| Name | Type | Description |
| - | -: | - |
| text | string | Text used for drawing, layout and hit test. Owned by `Context.node_text_pool`. |
| flags | NodeFlags |  |
| offset | Vector2 | Offset relative to the parent, after scroll is applied. Not reset each frame. |
| scroll | Vector2 | Scroll, additional offset applied to children. Not reset each frame. |
| child_align | Vector2 | Child alignment on each axis; 0 means the start of the axis, 1 means the end (depends on the layout direction). |
| desired_size | Size2D |  |
| min_size | Vector2 | Min size in pixels. |
| max_size | Vector2 | Max size in pixels. |
| min_max_size_fit | (anonymous enum) |  |
| child_gap | Vec2b | Gap between children (at most 127). The value on the cross layout axis is not used by the layout system, but might be useful for specific widgets. |
| padding | Vec4b | Inner padding applied on the left, top, right and bottom of the node (at most 127). |
| child_layout_mode | LayoutMode |  |
| font_id | u16 |  |
| text_size | u8 |  |

**Subtypes:**

Member ***min_max_size_fit*** (enum):
| Name | Description |
| - | - |
| MinFitWidth | The width should at least fit children on the X axis |
| MinFitHeight | The height should at least fit children on the Y axis |
| MaxFitWidth | The width should at most fit children on the X axis |
| MaxFitHeight | The height should at most fit children on the Y axis |


Member ***styling*** (struct):
| Name | Type | Description |
| - | -: | - |
| image | u64 |  |
| image_uv_bounds | Vector4 |  |
| corner_radiuses | Vector4 | Radius for the top-left, top-right, bottom-left and bottom-right corners. |
| fill_colors | BoxColors | Color for each corner. |
| border_colors | BoxColors | Color for each corner of the border. |
| border_size | float32 | Thickness of the border. Border is applied *within* the node. |
| border_inset | float32 | Amount of inset applied to the border, positive means the border will be smaller than the background, negative means it will be larger. |
| outer_shadow_size | float32 |  |
| outer_shadow_offset | Vector2 |  |
| outer_shadow_color | RGBA8 |  |
| inner_shadow_size | float32 |  |
| inner_shadow_color | RGBA8 |  |
| text_color | RGBA8 |  |
| background_blur_size | u8 | Size of the gaussian blur kernel for the background blur effect. |
| styling_flags | NodeStylingFlags |  |


### NodeUserData {#nodeuserdata_135829218461776}
Base struct used for a `Node`'s user data. User data can be added to a `Node` in a linked list. It is destroyed when the `Node` is freed. User data can also be added to the `Context` (i.e. global user data), in which case the `Node` is null.

Members:
| Name | Type | Description |
| - | -: | - |
| next | *NodeUserData | Linked list next element. |
| callbacks | *NodeUserDataCallbacks | Callbacks for destruction and serialization. |
| id | u64 | Unique id within the node. |
| recycle | bool | Keep this user data alive when the node is freed so it's reused next time. |

### NodeUserDataCallbacks {#nodeuserdatacallbacks_135829218467776}
Struct containing callbacks for attached user data.

Members:
| Name | Type | Description |
| - | -: | - |
| destroy | procedure (*Node, *void) |  |
| serialize | procedure (*Serializer, *void) |  |
| deserialize | procedure (*Deserializer, *void) |  |

## Enums
### NodeFlags {#nodeflags_135829219251968}

Values:
| Name | Description |
| - | - |
| TextNode | Perform specific logic for hit test, layout, ... |
| WrapText | Wrap the text when it goes outside the node width. Requires the TextNode flag. |
| JustifyText | When wrapping text, stretch the spaces between words so that wrapped lines span the full node width. Requires the WrapText flag. |
| Focusable | Capture mouse focus when hovered if no other foreground node has captured it. |
| Scrollable | Capture scroll focus when hovered if no other foreground node has captured it. |
| SortChildren | Before laying out nodes, sort the children based on `Node.z_index`. |
| NoClip | Don't clip nodes when drawing children nodes. |
| PadClipBox | Pad the clip box. |

### NodeInteractingMouseButtons {#nodeinteractingmousebuttons_135829219257728}
Describes the mouse buttons interacting with a `Node`. Usually only one value of this enum is set at a time. Keeps track of the previous frame's state too.

Values:
| Name | Description |
| - | - |
| Left |  |
| Middle |  |
| Right |  |
| CurrentFrame |  |
| LeftLastFrame |  |
| MiddleLastFrame |  |
| RightLastFrame |  |
| LastFrame |  |

### NodeState {#nodestate_135829219251104}
Describes the interaction state of a `Node`.

Values:
| Name | Description |
| - | - |
| Disabled | Block interactions. |
| Active | Dependent on the interaction type and what the user does with it but usually means a node is selected. |
| Hot | Currently being interacted with (e.g. pressed and holding a button). |
| Focused | Hovered by the mouse and capturing the mouse focus. @see NodeFlags.Focusable |
| None | Not interacting |

### NodeStateFlags {#nodestateflags_135829219258880}
Describes the combined interaction states of a `Node` (e.g. a `Node` can be `Active` and `Focused` at the same time). Keeps track of the previous frame's state too.

Values:
| Name | Description |
| - | - |
| Disabled |  |
| Active |  |
| Hot |  |
| Focused |  |
| CurrentFrame |  |
| DisabledLastFrame |  |
| ActiveLastFrame |  |
| HotLastFrame |  |
| FocusedLastFrame |  |
| LastFrame |  |

### NodeStylingFlags {#nodestylingflags_135829219251680}

Values:
| Name | Description |
| - | - |
| NoLeftBorder |  |
| NoRightBorder |  |
| NoTopBorder |  |
| NoBottomBorder |  |
| TextUnderline |  |
| TextStrikethrough |  |

## Functions
### AddUserData {#adduserdata_135829219156112}
```jai
AddUserData :: (node: *Node, id: ID, size: int, recycle := false) -> *void, is_new: bool, *NodeUserData
```

### AddUserData {#adduserdata_135829221084752}
```jai
AddUserData :: inline (node: *Node, $T: Type, recycle := false) -> *T, is_new: bool, *NodeUserData
```

### AddUserData {#adduserdata_135829221084960}
```jai
AddUserData :: inline (node: *Node, str_id: string, $T: Type, recycle := false) -> *T, is_new: bool, *NodeUserData
```

### AddUserData {#adduserdata_135829221085168}
```jai
AddUserData :: inline (node: *Node, id: ID, $T: Type, recycle := false) -> *T, is_new: bool, *NodeUserData
```

### AllocNode {#allocnode_135829219155072}
```jai
AllocNode :: () -> *Node
```

### BringForward {#bringforward_135829219149664}
```jai
BringForward :: inline (node: *Node)
```

Bring a Node on top of its siblings, only effective if the parent has the SortChildren flag.

See also:
* NodeFlags.SortChildren

### Children {#children_135829221084128}
```jai
Children :: (node: *Node, body: Code, flags: For_Flags)
```

Iterate over a node's children.

### DefaultHitTest {#defaulthittest_135829219157776}
```jai
DefaultHitTest :: (node: *Node, point: Vec2f) -> bool
```

### FindNode {#findnode_135829219151952}
```jai
FindNode :: (parent: *Node, id: ID) -> *Node
```

### FindNode {#findnode_135829219152160}
```jai
FindNode :: inline (parent: *Node, str_id: string) -> *Node
```

### FindPrevFrameNode {#findprevframenode_135829219151536}
```jai
FindPrevFrameNode :: (parent: *Node, id: ID) -> *Node
```

### FindPrevFrameNode {#findprevframenode_135829219151744}
```jai
FindPrevFrameNode :: inline (parent: *Node, str_id: string) -> *Node
```

### FreeNode {#freenode_135829219154864}
```jai
FreeNode :: (node: *Node, free_children := true, recycle_user_data := true)
```

### GetBackgroundBlurSize {#getbackgroundblursize_135829219136352}
```jai
GetBackgroundBlurSize :: inline (node: *Node) -> float
```

### GetBorderEdges {#getborderedges_135829220276880}
```jai
GetBorderEdges :: inline (flags: NodeStylingFlags) -> RectEdges
```

### GetID {#getid_135829221086208}
```jai
GetID :: inline (loc: Source_Code_Location, seed := true) -> ID
```

### GetID {#getid_135829219152784}
```jai
GetID :: inline (ptr: *void, seed := true) -> ID
```

### GetID {#getid_135829219153408}
```jai
GetID :: inline (id: ID, base: ID) -> ID
```

### GetID {#getid_135829219152992}
```jai
GetID :: inline (int_value: int, seed := true) -> ID
```

### GetID {#getid_135829219153200}
```jai
GetID :: inline (str: string, seed := true) -> ID
```

### GetNode {#getnode_135829219150496}
```jai
GetNode :: (parent: *Node, id: ID, is_global_id := false) -> *Node, is_new: bool
```

Get a children Node of `parent` that was declared prior in the frame, or create it if it does not exist.

### GetNode {#getnode_135829219150912}
```jai
GetNode :: inline (parent: *Node, location := #caller_location, is_global_id := false) -> *Node, is_new: bool
```

Get a children Node of `parent` that was declared prior in the frame, or create it if it does not exist.

### GetNode {#getnode_135829219150704}
```jai
GetNode :: inline (parent: *Node, str_id: string, is_global_id := false) -> *Node, is_new: bool
```

Get a children Node of `parent` that was declared prior in the frame, or create it if it does not exist.

### GetNodeByGlobalID {#getnodebyglobalid_135829219152576}
```jai
GetNodeByGlobalID :: inline (id: ID) -> *Node
```

Get a node by its global ID.

### GetNodeStylingFlags {#getnodestylingflags_135829220272720}
```jai
GetNodeStylingFlags :: inline (effects: TextEffects) -> NodeStylingFlags
```

### GetNodeUserDataCallbacks {#getnodeuserdatacallbacks_135829221083920}
```jai
GetNodeUserDataCallbacks :: inline ($T: Type) -> *NodeUserDataCallbacks
```

### GetPopupNode {#getpopupnode_135829219150288}
```jai
GetPopupNode :: inline (window: *Window, location := #caller_location, is_global_id := true) -> *Node, is_new: bool
```

Get or declare a new popup Node in a Window. A Window contains a root Node and a root popup Node for floating nodes.

### GetPopupNode {#getpopupnode_135829219149872}
```jai
GetPopupNode :: inline (window: *Window, id: ID, is_global_id := true) -> *Node, is_new: bool
```

Get or declare a new popup Node in a Window. A Window contains a root Node and a root popup Node for floating nodes.

### GetPopupNode {#getpopupnode_135829219150080}
```jai
GetPopupNode :: inline (window: *Window, str_id: string, is_global_id := true) -> *Node, is_new: bool
```

Get or declare a new popup Node in a Window. A Window contains a root Node and a root popup Node for floating nodes.

### GetPopupRoot {#getpopuproot_135829219151120}
```jai
GetPopupRoot :: (window: *Window) -> *Node, is_new: bool
```

Get the root Node of a Window use for popups. This node always sets its size to the window's size in pixels.

### GetRoot {#getroot_135829219151328}
```jai
GetRoot :: (window: *Window) -> *Node, is_new: bool
```

Get the root Node of a Window. This node always sets its size to the window's size in pixels.

### GetState {#getstate_135829220276464}
```jai
GetState :: inline (node: *Node) -> NodeState
```

### GetState {#getstate_135829220276048}
```jai
GetState :: inline (state_flags: NodeStateFlags) -> NodeState
```

### GetStateLastFrame {#getstatelastframe_135829220275840}
```jai
GetStateLastFrame :: inline (state_flags: NodeStateFlags) -> NodeState
```

### GetStateLastFrame {#getstatelastframe_135829220276256}
```jai
GetStateLastFrame :: inline (node: *Node) -> NodeState
```

### GetTextEffects {#gettexteffects_135829220276672}
```jai
GetTextEffects :: inline (flags: NodeStylingFlags) -> TextEffects
```

### GetTypeID {#gettypeid_135829221086000}
```jai
GetTypeID :: inline ($T: Type) -> ID
```

### GetUserData {#getuserdata_135829219155280}
```jai
GetUserData :: (node: *Node, id: ID, size: int, create := false, recycle := false) -> *void, is_new: bool, *NodeUserData
```

### GetUserData {#getuserdata_135829221085376}
```jai
GetUserData :: inline (node: *Node, $T: Type, create := false, recycle := false) -> *T, is_new: bool, *NodeUserData
```

### GetUserData {#getuserdata_135829221085792}
```jai
GetUserData :: inline (node: *Node, id: ID, $T: Type, create := false, recycle := false) -> *T, is_new: bool, *NodeUserData
```

### GetUserData {#getuserdata_135829221085584}
```jai
GetUserData :: inline (node: *Node, str_id: string, $T: Type, create := false, recycle := false) -> *T, is_new: bool, *NodeUserData
```

### IsDisabled {#isdisabled_135829219154032}
```jai
IsDisabled :: inline () -> bool
```

### IsHovered {#ishovered_135829219157152}
```jai
IsHovered :: (node: *Node) -> bool
```

### IsInTree {#isintree_135829219156736}
```jai
IsInTree :: (node: *Node, of: ID) -> bool
```

Check if a Node is a descendant of another.

**Returns:** true if `node` is a descendant of `of`, false otherwise.

### IsInTree {#isintree_135829219156944}
```jai
IsInTree :: (node: *Node, of: *Node) -> bool
```

Check if a Node is a descendant of another.

**Returns:** true if `node` is a descendant of `of`, false otherwise.

### IsTopmostHoveredFocusable {#istopmosthoveredfocusable_135829219157360}
```jai
IsTopmostHoveredFocusable :: (node: *Node) -> bool
```

Is the node the first focusable node directly under the mouse? Different from mouse_focused_node, because when capturing the mouse a node might also set the mouse focus. It's different from mouse_hovered_node because this take into account non focusable nodes. Use this function when you want a 'is hovered' for interactions.

### MouseHitsNode {#mousehitsnode_135829219157568}
```jai
MouseHitsNode :: (node: *Node) -> bool
```

### PopDisabled {#popdisabled_135829219154240}
```jai
PopDisabled :: inline ()
```

### PopID {#popid_135829219153616}
```jai
PopID :: inline ()
```

### PopRecycledUserData {#poprecycleduserdata_135829219156528}
```jai
PopRecycledUserData :: (node_id: ID, user_data_id: ID) -> *NodeUserData
```

### PrevFrameChildren {#prevframechildren_135829221084336}
```jai
PrevFrameChildren :: (node: *Node, body: Code, flags: For_Flags)
```

Iterate over a node's previous frame children.

### PushChild {#pushchild_135829219154656}
```jai
PushChild :: (parent: *Node, node: *Node)
```

### PushDisabled {#pushdisabled_135829219154448}
```jai
PushDisabled :: inline (disabled := true)
```

### PushID {#pushid_135829219153824}
```jai
PushID :: inline (id: ID)
```

### RecycleUserData {#recycleuserdata_135829219156320}
```jai
RecycleUserData :: (node_id: ID, user_data: *NodeUserData)
```

### SetBackgroundBlurSize {#setbackgroundblursize_135829219136560}
```jai
SetBackgroundBlurSize :: inline (node: *Node, amount: float)
```

### SetBorderColor {#setbordercolor_135829219141136}
```jai
SetBorderColor :: inline (node: *Node, r: float, g: float, b: float, a: float)
```

### SetBorderColor {#setbordercolor_135829219140928}
```jai
SetBorderColor :: inline (node: *Node, color: Vec4f)
```

### SetBorderColor {#setbordercolor_135829219140720}
```jai
SetBorderColor :: inline (node: *Node, color: RGBA8)
```

### SetBorderColors {#setbordercolors_135829219140304}
```jai
SetBorderColors :: inline (node: *Node, colors: BoxColors)
```

### SetBorderColors {#setbordercolors_135829219140512}
```jai
SetBorderColors :: inline (node: *Node, top_left: RGBA8, top_right: RGBA8, bottom_left: RGBA8, bottom_right: RGBA8)
```

### SetBorderInset {#setborderinset_135829219139888}
```jai
SetBorderInset :: inline (node: *Node, inset: float)
```

### SetBorderSize {#setbordersize_135829219140096}
```jai
SetBorderSize :: inline (node: *Node, size: float)
```

### SetChildAlign {#setchildalign_135829219143632}
```jai
SetChildAlign :: inline (node: *Node, align: Vec2f)
```

### SetChildAlign {#setchildalign_135829219143424}
```jai
SetChildAlign :: inline (node: *Node, x: float, y: float)
```

### SetChildGap {#setchildgap_135829219144256}
```jai
SetChildGap :: inline (node: *Node, gap: Vec2b)
```

### SetChildGap {#setchildgap_135829219143840}
```jai
SetChildGap :: inline (node: *Node, value: s8)
```

### SetChildGap {#setchildgap_135829219144048}
```jai
SetChildGap :: inline (node: *Node, x: s8, y: s8)
```

### SetCornerRadius {#setcornerradius_135829219142800}
```jai
SetCornerRadius :: inline (node: *Node, radius: float)
```

### SetCornerRadiuses {#setcornerradiuses_135829219142592}
```jai
SetCornerRadiuses :: inline (node: *Node, top_left: float, top_right: float, bottom_left: float, bottom_right: float)
```

### SetCornerRadiuses {#setcornerradiuses_135829219142384}
```jai
SetCornerRadiuses :: inline (node: *Node, radiuses: Vec4f)
```

### SetDraw {#setdraw_135829220287488}
```jai
SetDraw :: inline (node: *Node, draw: type_of(Node.draw))
```

### SetFillColor {#setfillcolor_135829219142176}
```jai
SetFillColor :: inline (node: *Node, r: float, g: float, b: float, a: float)
```

### SetFillColor {#setfillcolor_135829219141760}
```jai
SetFillColor :: inline (node: *Node, color: RGBA8)
```

### SetFillColor {#setfillcolor_135829219141968}
```jai
SetFillColor :: inline (node: *Node, color: Vec4f)
```

### SetFillColors {#setfillcolors_135829219141552}
```jai
SetFillColors :: inline (node: *Node, top_left: RGBA8, top_right: RGBA8, bottom_left: RGBA8, bottom_right: RGBA8)
```

### SetFillColors {#setfillcolors_135829219141344}
```jai
SetFillColors :: inline (node: *Node, colors: BoxColors)
```

### SetHeight {#setheight_135829219148000}
```jai
SetHeight :: inline (node: *Node, size: Size1D)
```

### SetHeight {#setheight_135829219147792}
```jai
SetHeight :: inline (node: *Node, size: Size1D, min: float, max: float)
```

### SetHitTest {#sethittest_135829221086624}
```jai
SetHitTest :: inline (node: *Node, hit_test: type_of(Node.hit_test))
```

### SetImage {#setimage_135829220291232}
```jai
SetImage :: inline (node: *Node, image: TextureHandle, uv_bounds := Vec4f.{0,0,1,1})
```

### SetInnerShadowColor {#setinnershadowcolor_135829219137392}
```jai
SetInnerShadowColor :: inline (node: *Node, color: Vec4f)
```

### SetInnerShadowColor {#setinnershadowcolor_135829219137600}
```jai
SetInnerShadowColor :: inline (node: *Node, r: float, g: float, b: float, a: float)
```

### SetInnerShadowColor {#setinnershadowcolor_135829219137184}
```jai
SetInnerShadowColor :: inline (node: *Node, color: RGBA8)
```

### SetInnerShadowOpacity {#setinnershadowopacity_135829219136976}
```jai
SetInnerShadowOpacity :: inline (node: *Node, alpha: float)
```

### SetInnerShadowSize {#setinnershadowsize_135829219136768}
```jai
SetInnerShadowSize :: inline (node: *Node, blur: float)
```

### SetLayout {#setlayout_135829220279584}
```jai
SetLayout :: inline (node: *Node, mode: LayoutMode)
```

### SetMaxHeight {#setmaxheight_135829219147168}
```jai
SetMaxHeight :: inline (node: *Node, size: float)
```

### SetMaxHeightFit {#setmaxheightfit_135829219146960}
```jai
SetMaxHeightFit :: inline (node: *Node, fit := true)
```

### SetMaxSize {#setmaxsize_135829219145296}
```jai
SetMaxSize :: inline (node: *Node, size: Vec2f)
```

### SetMaxSize {#setmaxsize_135829219145088}
```jai
SetMaxSize :: inline (node: *Node, x: float, y: float)
```

### SetMaxWidth {#setmaxwidth_135829219148624}
```jai
SetMaxWidth :: inline (node: *Node, size: float)
```

### SetMaxWidthFit {#setmaxwidthfit_135829219148416}
```jai
SetMaxWidthFit :: inline (node: *Node, fit := true)
```

### SetMinHeight {#setminheight_135829219147584}
```jai
SetMinHeight :: inline (node: *Node, size: float)
```

### SetMinHeightFit {#setminheightfit_135829219147376}
```jai
SetMinHeightFit :: inline (node: *Node, fit := true)
```

### SetMinMaxHeight {#setminmaxheight_135829219146752}
```jai
SetMinMaxHeight :: inline (node: *Node, min: float, max: float)
```

### SetMinMaxWidth {#setminmaxwidth_135829219148208}
```jai
SetMinMaxWidth :: inline (node: *Node, min: float, max: float)
```

### SetMinSize {#setminsize_135829219145712}
```jai
SetMinSize :: inline (node: *Node, x: float, y: float)
```

### SetMinSize {#setminsize_135829219145920}
```jai
SetMinSize :: inline (node: *Node, size: Vec2f)
```

### SetMinSizeFit {#setminsizefit_135829219145504}
```jai
SetMinSizeFit :: inline (node: *Node, x := true, y := true)
```

### SetMinWidth {#setminwidth_135829219149040}
```jai
SetMinWidth :: inline (node: *Node, size: float)
```

### SetMinWidthFit {#setminwidthfit_135829219148832}
```jai
SetMinWidthFit :: inline (node: *Node, fit := true)
```

### SetOuterShadowColor {#setoutershadowcolor_135829219138432}
```jai
SetOuterShadowColor :: inline (node: *Node, color: Vec4f)
```

### SetOuterShadowColor {#setoutershadowcolor_135829219138640}
```jai
SetOuterShadowColor :: inline (node: *Node, r: float, g: float, b: float, a: float)
```

### SetOuterShadowColor {#setoutershadowcolor_135829219138224}
```jai
SetOuterShadowColor :: inline (node: *Node, color: RGBA8)
```

### SetOuterShadowOffset {#setoutershadowoffset_135829219138848}
```jai
SetOuterShadowOffset :: inline (node: *Node, offset: Vec2f)
```

### SetOuterShadowOffset {#setoutershadowoffset_135829219139056}
```jai
SetOuterShadowOffset :: inline (node: *Node, x: float, y: float)
```

### SetOuterShadowOpacity {#setoutershadowopacity_135829219138016}
```jai
SetOuterShadowOpacity :: inline (node: *Node, alpha: float)
```

### SetOuterShadowSize {#setoutershadowsize_135829219137808}
```jai
SetOuterShadowSize :: inline (node: *Node, blur: float)
```

### SetPadding {#setpadding_135829219144464}
```jai
SetPadding :: inline (node: *Node, left: s8, top: s8, right: s8, bottom: s8)
```

### SetPadding {#setpadding_135829219144880}
```jai
SetPadding :: inline (node: *Node, padding: Vec4b)
```

### SetPadding {#setpadding_135829219144672}
```jai
SetPadding :: inline (node: *Node, x: s8, y: s8)
```

### SetSize {#setsize_135829219146544}
```jai
SetSize :: inline (node: *Node, size: Size2D)
```

### SetSize {#setsize_135829219146128}
```jai
SetSize :: inline (node: *Node, xy: Size1D)
```

### SetSize {#setsize_135829219146336}
```jai
SetSize :: inline (node: *Node, x: Size1D, y: Size1D)
```

### SetText {#settext_135829219143008}
```jai
SetText :: inline (node: *Node, font: *Font, size: u8, text: string)
```

### SetText {#settext_135829219143216}
```jai
SetText :: inline (node: *Node, text: string)
```

### SetTextColor {#settextcolor_135829219139264}
```jai
SetTextColor :: inline (node: *Node, color: RGBA8)
```

### SetTextColor {#settextcolor_135829219139680}
```jai
SetTextColor :: inline (node: *Node, r: float, g: float, b: float, a: float)
```

### SetTextColor {#settextcolor_135829219139472}
```jai
SetTextColor :: inline (node: *Node, color: Vec4f)
```

### SetUserData {#setuserdata_135829219155904}
```jai
SetUserData :: inline (node: *Node, value: $T) -> *T, is_new: bool, *NodeUserData
```

### SetUserData {#setuserdata_135829219155488}
```jai
SetUserData :: inline (node: *Node, id: ID, value: $T) -> *T, is_new: bool, *NodeUserData
```

### SetUserData {#setuserdata_135829219155696}
```jai
SetUserData :: inline (node: *Node, str_id: string, value: $T) -> *T, is_new: bool, *NodeUserData
```

### SetWidth {#setwidth_135829219149456}
```jai
SetWidth :: inline (node: *Node, size: Size1D)
```

### SetWidth {#setwidth_135829219149248}
```jai
SetWidth :: inline (node: *Node, size: Size1D, min: float, max: float)
```

### TouchNode {#touchnode_135829219152368}
```jai
TouchNode :: (node: *Node)
```

Make a node live for the current frame. Perform bookkeeping for the node and reset layout and styling properties. Push the node at the end of the list of siblings.

### UserData {#userdata_135829221084544}
```jai
UserData :: (node: *Node, body: Code, flags: For_Flags)
```

Iterate over a node's attached user data.

