+++
title = 'input.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [InputContext](/files/file_input_jai#inputcontext_135829218497376) |  |

Enums:

| Name | Brief Description |
| - | - |
| [KeyCode](/files/file_input_jai#keycode_135829219255712) |  |
| [KeyState](/files/file_input_jai#keystate_135829219256000) |  |
| [ModState](/files/file_input_jai#modstate_135829219254848) |  |
| [MouseButton](/files/file_input_jai#mousebutton_135829219256288) |  |
| [MouseButtonFlags](/files/file_input_jai#mousebuttonflags_135829219256576) |  |

Functions:

| Name | Brief Description |
| - | - |
| [DestroyInput](/files/file_input_jai#destroyinput_135829220251296) |  |
| [GetModState](/files/file_input_jai#getmodstate_135829220284576) |  |
| [GetMouseDelta](/files/file_input_jai#getmousedelta_135829220262528) |  |
| [GetMousePosition](/files/file_input_jai#getmouseposition_135829220262944) |  |
| [GetMousePosition](/files/file_input_jai#getmouseposition_135829220262736) |  |
| [GetMouseWheel](/files/file_input_jai#getmousewheel_135829220262320) |  |
| [InitInput](/files/file_input_jai#initinput_135829220251504) |  |
| [InputNewFrame](/files/file_input_jai#inputnewframe_135829220250880) |  |
| [IsAnyMouseButtonDown](/files/file_input_jai#isanymousebuttondown_135829220250672) |  |
| [IsAnyMouseButtonPressed](/files/file_input_jai#isanymousebuttonpressed_135829220250464) |  |
| [IsAnyMouseButtonReleased](/files/file_input_jai#isanymousebuttonreleased_135829220250256) |  |
| [IsKeyDown](/files/file_input_jai#iskeydown_135829220285408) |  |
| [IsKeyPressed](/files/file_input_jai#iskeypressed_135829220285200) |  |
| [IsKeyReleased](/files/file_input_jai#iskeyreleased_135829220284784) |  |
| [IsKeyRepeated](/files/file_input_jai#iskeyrepeated_135829220284992) |  |
| [IsMouseButtonDoubleClicked](/files/file_input_jai#ismousebuttondoubleclicked_135829220286032) |  |
| [IsMouseButtonDown](/files/file_input_jai#ismousebuttondown_135829220286448) |  |
| [IsMouseButtonPressed](/files/file_input_jai#ismousebuttonpressed_135829220286240) |  |
| [IsMouseButtonReleased](/files/file_input_jai#ismousebuttonreleased_135829220285824) |  |
| [ResetInput](/files/file_input_jai#resetinput_135829220251088) |  |


## Structs
### InputContext {#inputcontext_135829218497376}

Members:
| Name | Type | Description |
| - | -: | - |
| mouse_position | Vector2 |  |
| mouse_delta | Vector2 |  |
| mouse_wheel | Vector2 |  |
| mouse_button_states | [5] KeyState |  |
| key_states | [] KeyState |  |
| text | [..] u32 |  |

## Enums
### KeyCode {#keycode_135829219255712}

Values:
| Name | Description |
| - | - |
| Invalid |  |
| Backspace |  |
| Tab |  |
| Return |  |
| Shift |  |
| Ctrl |  |
| Alt |  |
| Cmd |  |
| LeftShift |  |
| RightShift |  |
| LeftCtrl |  |
| RightCtrl |  |
| LeftAlt |  |
| RightAlt |  |
| LeftSuper |  |
| RightSuper |  |
| LeftCmd |  |
| RightCmd |  |
| CapsLock |  |
| Escape |  |
| Space |  |
| Left |  |
| Up |  |
| Right |  |
| Down |  |
| Insert |  |
| Delete |  |
| PageUp |  |
| PageDown |  |
| Home |  |
| End |  |
| Help |  |
| PrintScreen |  |
| ScrollLock |  |
| Pause |  |
| Number0 |  |
| Number1 |  |
| Number2 |  |
| Number3 |  |
| Number4 |  |
| Number5 |  |
| Number6 |  |
| Number7 |  |
| Number8 |  |
| Number9 |  |
| A |  |
| B |  |
| C |  |
| D |  |
| E |  |
| F |  |
| G |  |
| H |  |
| I |  |
| J |  |
| K |  |
| L |  |
| M |  |
| N |  |
| O |  |
| P |  |
| Q |  |
| R |  |
| S |  |
| T |  |
| U |  |
| V |  |
| W |  |
| X |  |
| Y |  |
| Z |  |
| F1 |  |
| F2 |  |
| F3 |  |
| F4 |  |
| F5 |  |
| F6 |  |
| F7 |  |
| F8 |  |
| F9 |  |
| F10 |  |
| F11 |  |
| F12 |  |
| Semicolon |  |
| Minus |  |
| Equals |  |
| Comma |  |
| Period |  |
| Slash |  |
| Backtick |  |
| OpenBracket |  |
| CloseBracket |  |
| Backslash |  |
| Quote |  |
| OEM8 |  |
| OEM102 |  |
| Count |  |

### KeyState {#keystate_135829219256000}

Values:
| Name | Description |
| - | - |
| Pressed |  |
| Repeated |  |
| Down |  |
| Released |  |

### ModState {#modstate_135829219254848}

Values:
| Name | Description |
| - | - |
| Shift |  |
| Ctrl |  |
| Alt |  |

### MouseButton {#mousebutton_135829219256288}

Values:
| Name | Description |
| - | - |
| Left |  |
| Middle |  |
| Right |  |
| Extra1 |  |
| Extra2 |  |

### MouseButtonFlags {#mousebuttonflags_135829219256576}

Values:
| Name | Description |
| - | - |
| Left |  |
| Middle |  |
| Right |  |
| Extra1 |  |
| Extra2 |  |

## Functions
### DestroyInput {#destroyinput_135829220251296}
```jai
DestroyInput :: (using input: *InputContext)
```

### GetModState {#getmodstate_135829220284576}
```jai
GetModState :: inline () -> ModState
```

### GetMouseDelta {#getmousedelta_135829220262528}
```jai
GetMouseDelta :: inline () -> Vec2f
```

### GetMousePosition {#getmouseposition_135829220262944}
```jai
GetMousePosition :: inline () -> Vec2f
```

### GetMousePosition {#getmouseposition_135829220262736}
```jai
GetMousePosition :: inline (window: *Window) -> Vec2f
```

### GetMouseWheel {#getmousewheel_135829220262320}
```jai
GetMouseWheel :: inline () -> Vec2f
```

### InitInput {#initinput_135829220251504}
```jai
InitInput :: (using input: *InputContext)
```

### InputNewFrame {#inputnewframe_135829220250880}
```jai
InputNewFrame :: (using input: *InputContext)
```

### IsAnyMouseButtonDown {#isanymousebuttondown_135829220250672}
```jai
IsAnyMouseButtonDown :: inline () -> bool
```

### IsAnyMouseButtonPressed {#isanymousebuttonpressed_135829220250464}
```jai
IsAnyMouseButtonPressed :: inline (repeated := true) -> bool
```

### IsAnyMouseButtonReleased {#isanymousebuttonreleased_135829220250256}
```jai
IsAnyMouseButtonReleased :: inline () -> bool
```

### IsKeyDown {#iskeydown_135829220285408}
```jai
IsKeyDown :: inline (key: KeyCode) -> bool
```

### IsKeyPressed {#iskeypressed_135829220285200}
```jai
IsKeyPressed :: inline (key: KeyCode, repeated := true) -> bool
```

### IsKeyReleased {#iskeyreleased_135829220284784}
```jai
IsKeyReleased :: inline (key: KeyCode) -> bool
```

### IsKeyRepeated {#iskeyrepeated_135829220284992}
```jai
IsKeyRepeated :: inline (key: KeyCode) -> bool
```

### IsMouseButtonDoubleClicked {#ismousebuttondoubleclicked_135829220286032}
```jai
IsMouseButtonDoubleClicked :: inline (button: MouseButton) -> bool
```

### IsMouseButtonDown {#ismousebuttondown_135829220286448}
```jai
IsMouseButtonDown :: inline (button: MouseButton) -> bool
```

### IsMouseButtonPressed {#ismousebuttonpressed_135829220286240}
```jai
IsMouseButtonPressed :: inline (button: MouseButton, repeated := true) -> bool
```

### IsMouseButtonReleased {#ismousebuttonreleased_135829220285824}
```jai
IsMouseButtonReleased :: inline (button: MouseButton) -> bool
```

### ResetInput {#resetinput_135829220251088}
```jai
ResetInput :: (using input: *InputContext)
```

