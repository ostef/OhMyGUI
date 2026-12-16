+++
title = 'Widgets/text_input.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [TextInputData](/files/file_Widgets_text_input_jai#textinputdata_135829218468176) |  |
| [TextInputEdit](/files/file_Widgets_text_input_jai#textinputedit_135829218471376) |  |
| [TextInputStateStyle](/files/file_Widgets_text_input_jai#textinputstatestyle_135829218476176) |  |
| [TextInputStyle](/files/file_Widgets_text_input_jai#textinputstyle_135829218492576) |  |

Enums:

| Name | Brief Description |
| - | - |
| [NumberInputFlags](/files/file_Widgets_text_input_jai#numberinputflags_135829219249952) |  |
| [TextInputFlags](/files/file_Widgets_text_input_jai#textinputflags_135829219249664) |  |

Functions:

| Name | Brief Description |
| - | - |
| [Activate](/files/file_Widgets_text_input_jai#activate_135829219133232) |  |
| [Backspace](/files/file_Widgets_text_input_jai#backspace_135829219132400) |  |
| [BackspaceWord](/files/file_Widgets_text_input_jai#backspaceword_135829219132608) |  |
| [ClearTextInputData](/files/file_Widgets_text_input_jai#cleartextinputdata_135829219134896) |  |
| [Delete](/files/file_Widgets_text_input_jai#delete_135829219132192) |  |
| [DeleteWord](/files/file_Widgets_text_input_jai#deleteword_135829219131984) |  |
| [DrawTextInputText](/files/file_Widgets_text_input_jai#drawtextinputtext_135829219130320) | Draw the text for a text input. |
| [FloatInput](/files/file_Widgets_text_input_jai#floatinput_135829220275216) | Float text input widget. |
| [GetEditText](/files/file_Widgets_text_input_jai#getedittext_135829219133856) |  |
| [GetTextInputResult](/files/file_Widgets_text_input_jai#gettextinputresult_135829219134272) |  |
| [GetTextInputResultUtf32](/files/file_Widgets_text_input_jai#gettextinputresultutf32_135829219134480) |  |
| [Insert](/files/file_Widgets_text_input_jai#insert_135829219132816) |  |
| [IntInput](/files/file_Widgets_text_input_jai#intinput_135829220275008) | Integer text input widget. |
| [MoveCursorLeft](/files/file_Widgets_text_input_jai#movecursorleft_135829219131360) |  |
| [MoveCursorLeftByWord](/files/file_Widgets_text_input_jai#movecursorleftbyword_135829219131776) |  |
| [MoveCursorRight](/files/file_Widgets_text_input_jai#movecursorright_135829219131152) |  |
| [MoveCursorRightByWord](/files/file_Widgets_text_input_jai#movecursorrightbyword_135829219131568) |  |
| [NumberInput](/files/file_Widgets_text_input_jai#numberinput_135829220274800) | Number text input widget. |
| [ParseIntInput](/files/file_Widgets_text_input_jai#parseintinput_135829221086416) |  |
| [PopEdit](/files/file_Widgets_text_input_jai#popedit_135829219134064) |  |
| [PushEdit](/files/file_Widgets_text_input_jai#pushedit_135829220287696) |  |
| [PushEdit](/files/file_Widgets_text_input_jai#pushedit_135829220287904) |  |
| [PushEdit](/files/file_Widgets_text_input_jai#pushedit_135829220288112) |  |
| [Redo](/files/file_Widgets_text_input_jai#redo_135829219133440) |  |
| [SelectAll](/files/file_Widgets_text_input_jai#selectall_135829219133024) |  |
| [SetColors](/files/file_Widgets_text_input_jai#setcolors_135829219130528) |  |
| [SetCursor](/files/file_Widgets_text_input_jai#setcursor_135829219130944) |  |
| [SetTextInputResult](/files/file_Widgets_text_input_jai#settextinputresult_135829219134688) |  |
| [TextInput](/files/file_Widgets_text_input_jai#textinput_135829220275424) | Single line text input widget. |
| [TextInputBehavior](/files/file_Widgets_text_input_jai#textinputbehavior_135829220275632) | Perform text input interaction logic for a Node. |
| [TextInputMouseSelectionBehavior](/files/file_Widgets_text_input_jai#textinputmouseselectionbehavior_135829219130736) | Perform text input mouse selection interaction logic for a Node. |
| [Undo](/files/file_Widgets_text_input_jai#undo_135829219133648) |  |


## Structs
### TextInputData {#textinputdata_135829218468176}

Members:
| Name | Type | Description |
| - | -: | - |
| buffer | [..] u32 |  |
| selection | s32 |  |
| cursor | s32 |  |
| cursor_blink_time | float32 |  |
| edit_history | [..] TextInputEdit |  |
| edit_buffer | [..] u32 |  |
| edit_history_cursor | s64 |  |

**Subtypes:**


### TextInputEdit {#textinputedit_135829218471376}

Members:
| Name | Type | Description |
| - | -: | - |
| cursor | s32 |  |
| edit_buffer_offset | s32 |  |
| length | s32 |  |
| kind | Kind |  |

**Subtypes:**

Enum ***Kind***:
| Name | Description |
| - | - |
| Insert |  |
| Delete |  |
| BatchBegin |  |
| BatchEnd |  |


### TextInputStateStyle {#textinputstatestyle_135829218476176}

Members:
| Name | Type | Description |
| - | -: | - |
| background | BoxStyle |  |
| text | TextStyle |  |
| cursor | *void |  |

### TextInputStyle {#textinputstyle_135829218492576}

Members:
| Name | Type | Description |
| - | -: | - |
| _ | StateStyle(T=TextInputStateStyle) |  |
| cursor | BoxStyle |  |
| selection | BoxStyle |  |
| password_codepoint | u32 |  |

## Enums
### NumberInputFlags {#numberinputflags_135829219249952}

Values:
| Name | Description |
| - | - |
| NoDragging |  |
| NoSubmitOnClickAway |  |

### TextInputFlags {#textinputflags_135829219249664}

Values:
| Name | Description |
| - | - |
| Password |  |
| NoSubmitOnClickAway |  |

## Functions
### Activate {#activate_135829219133232}
```jai
Activate :: (input: *TextInputData)
```

### Backspace {#backspace_135829219132400}
```jai
Backspace :: (input: *TextInputData) -> bool
```

### BackspaceWord {#backspaceword_135829219132608}
```jai
BackspaceWord :: (input: *TextInputData) -> bool
```

### ClearTextInputData {#cleartextinputdata_135829219134896}
```jai
ClearTextInputData :: (data: *TextInputData)
```

### Delete {#delete_135829219132192}
```jai
Delete :: (input: *TextInputData, push_edit := true) -> bool
```

### DeleteWord {#deleteword_135829219131984}
```jai
DeleteWord :: (input: *TextInputData) -> bool
```

### DrawTextInputText {#drawtextinputtext_135829219130320}
```jai
DrawTextInputText :: (draw_list: *DrawList, node: *Node) -> bool
```

Draw the text for a text input with selection and cursor.

### FloatInput {#floatinput_135829220275216}
```jai
FloatInput :: (
    parent: *Node,
    value: *$T/.[float32, float64],
    min: T, max: T, step: T,
    trailing_digits := 3,
    flags: NumberInputFlags = 0,
    style: *TextInputStyle = null,
    location := #caller_location
) -> submitted: bool, *Node
```

Float text input widget.

### GetEditText {#getedittext_135829219133856}
```jai
GetEditText :: (input: *TextInputData, edit: TextInputEdit) -> []u32
```

### GetTextInputResult {#gettextinputresult_135829219134272}
```jai
GetTextInputResult :: (node: *Node) -> string
```

### GetTextInputResultUtf32 {#gettextinputresultutf32_135829219134480}
```jai
GetTextInputResultUtf32 :: (node: *Node) -> []u32
```

### Insert {#insert_135829219132816}
```jai
Insert :: (input: *TextInputData, str: $T, push_edit := true)
```

### IntInput {#intinput_135829220275008}
```jai
IntInput :: (
    parent: *Node,
    value: *$T/.[u8,s8,u16,s16,u32,s32,u64,s64],
    min: T, max: T, step: T = 1,
    base := 10,
    min_digits := 1,
    flags: NumberInputFlags = 0,
    style: *TextInputStyle = null,
    location := #caller_location
) -> submitted: bool, *Node
```

Integer text input widget.

### MoveCursorLeft {#movecursorleft_135829219131360}
```jai
MoveCursorLeft :: (input: *TextInputData, select := false) -> bool
```

### MoveCursorLeftByWord {#movecursorleftbyword_135829219131776}
```jai
MoveCursorLeftByWord :: (input: *TextInputData, select := false) -> bool
```

### MoveCursorRight {#movecursorright_135829219131152}
```jai
MoveCursorRight :: (input: *TextInputData, select := false) -> bool
```

### MoveCursorRightByWord {#movecursorrightbyword_135829219131568}
```jai
MoveCursorRightByWord :: (input: *TextInputData, select := false) -> bool
```

### NumberInput {#numberinput_135829220274800}
```jai
NumberInput :: (
    parent: *Node,
    value: *$T/.[u8,s8,u16,s16,u32,s32,u64,s64,float32,float64],
    min: T, max: T, step: T,
    flags: NumberInputFlags = 0,
    user_data := null,
    from_string: (str: string, node: *Node, user_data: *void) -> (bool, T) = null,
    to_string: (value: T, node: *Node, user_data: *void) -> string = null,
    style: *TextInputStyle = null,
    location := #caller_location
) -> modified: bool, *Node
```

Number text input widget.

### ParseIntInput {#parseintinput_135829221086416}
```jai
ParseIntInput :: (str: string, $T: Type) -> bool, T
```

### PopEdit {#popedit_135829219134064}
```jai
PopEdit :: (input: *TextInputData)
```

### PushEdit {#pushedit_135829220287696}
```jai
PushEdit :: (input: *TextInputData, kind: TextInputEdit.Kind, cursor: s32, text: $T) -> *TextInputEdit
```

### PushEdit {#pushedit_135829220287904}
```jai
PushEdit :: (input: *TextInputData, kind: TextInputEdit.Kind) -> *TextInputEdit
```

### PushEdit {#pushedit_135829220288112}
```jai
PushEdit :: (input: *TextInputData, kind: TextInputEdit.Kind, cursor: s32, length: s32) -> *TextInputEdit
```

### Redo {#redo_135829219133440}
```jai
Redo :: (input: *TextInputData) -> bool
```

### SelectAll {#selectall_135829219133024}
```jai
SelectAll :: (input: *TextInputData)
```

### SetColors {#setcolors_135829219130528}
```jai
SetColors :: (using style: *TextInputStyle, base_background_color: RGBA8, accent_color: RGBA8)
```

### SetCursor {#setcursor_135829219130944}
```jai
SetCursor :: (input: *TextInputData, cursor: s32, select := false)
```

### SetTextInputResult {#settextinputresult_135829219134688}
```jai
SetTextInputResult :: (node: *Node, str: string)
```

### TextInput {#textinput_135829220275424}
```jai
TextInput :: (parent: *Node, flags: TextInputFlags = 0, style: *TextInputStyle = null, location := #caller_location) -> submitted: bool, *Node, input_button: ButtonResult
```

Single line text input widget.

### TextInputBehavior {#textinputbehavior_135829220275632}
```jai
TextInputBehavior :: (node: *Node, activate_on: enum { Press; Release; } = .Press, no_submit_on_click_away := false) -> *TextInputData, submitted: bool, ButtonResult
```

Perform text input interaction logic for a Node. Mouse selection is not handled.

See also:
* TextInputMouseSelectionBehavior

### TextInputMouseSelectionBehavior {#textinputmouseselectionbehavior_135829219130736}
```jai
TextInputMouseSelectionBehavior :: (node: *Node, text_node: *Node, input: *TextInputData, allow_select: bool)
```

Perform text input mouse selection interaction logic for a Node and TextInputData.

See also:
* TextInputBehavior

### Undo {#undo_135829219133648}
```jai
Undo :: (input: *TextInputData) -> bool
```

