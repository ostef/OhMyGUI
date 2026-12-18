# OhMyGUI

Tree based immediate mode GUI library in Jai inspired by Clay.

Currently only Windows and Linux are supported by default, because only an OpenGL 4.3 backend is implemented. Implementing a Metal backend should not be a hard task however, contributions are appreciated.

![Node Graph](Docs/Images/node_graph.gif)

## Main features
* Immediate mode API: declare the UI by code each frame, nodes are added/removed/persisted accordingly.
* Tree-based UI: OhMyGUI keeps track of the element tree, which allows extending and modifying nodes after they've been declared.
* Easy to use and understand layout system.
* Easy to extend: user data can be attached to UI nodes or globally and can contain state that stays live across frames.
* SDF fonts that scale well.
* Background blur effect.
* Triangle based drawing with anti-aliasing, comprehensive library of drawing functions.
* Style aware: all the widgets can be called with an optional style parameter.
* Serialization: user data can be serialized so the state of the UI can be saved and loaded to disk.

## How it works
Each frame, the user calls `GetNode` with an ID to declare a UI element or get a node that has been declared prior, or any of the widget functions. This builds a tree which is traversed at the end of the frame to lay UI elements out according to properties specified by the user, then draw UI elements that are visible.

UI widgets are simply a function or set of functions that encapsulate declaring the appropriate UI nodes, settings their properties as well as performing UI logic. For example, this the `Button` widget's function:

```jai
Button :: (parent: *Node, width: Size1D, height: Size1D, style: *ButtonStyle = null, location := #caller_location) -> clicked: bool, *Node {
    EnsureStyle(*style, "button"); // Make sure style is not null by retrieving the default style named 'button'

    node := GetNode(parent, location);
    {
        SetSize(node, width, height);
        SetChildAlign(node, 0.5, 0.5);

        button := ButtonBehavior(node);

        state := GetState(node);
        Apply(node, style.states[state].background); // Apply style

        return button.released, node;
    }
}

Button :: (parent: *Node, text: string, style: *ButtonStyle = null, location := #caller_location) -> clicked: bool, *Node {
    EnsureStyle(*style, "button");

    clicked, node := Button(parent, SizeFit(), SizeFit(), style, location);

    text_node := GetNode(node, "text");
    SetText(text_node, text);

    state := GetState(node);

    Apply(text_node, style.states[state].text);

    return clicked, node;
}

ButtonResult :: struct {
    pressed: bool;
    down: bool;
    released: bool;
}

ButtonBehavior :: (node: *Node) -> ButtonResult {
    node.flags |= .Focusable;

    if (IsMouseButtonReleased(.Left) || IsMouseButtonDown(.Left)) && context.omg.mouse_capturing_node == node {
        SetMouseCapture(node);
        SetMouseFocus(node);
    } else if node.state_flags & .Focused && IsMouseButtonPressed(.Left) {
        SetMouseCapture(node);
    }

    if context.omg.mouse_capturing_node == node {
        node.state_flags |= .Hot;
    }

    result: ButtonResult;
    if node.state_flags & .Hot {
        result.down = true;
        result.pressed = MouseHitsNode(node) && IsMouseButtonPressed(.Left);
        result.released = MouseHitsNode(node) && IsMouseButtonReleased(.Left);
    }

    return result;
}
```

Adding a button to your UI is then simply a matter of calling the `Button` function:
```jai
root := OMG.GetRoot(window);

if OMG.Button(root, "Hello") {
    print("Hello!\n");
}
```

Additionally, user data can be attached to a Node for more complex widgets such as text inputs:
```jai
TextInputData :: struct {
    buffer: [..]u32;
    cursor: s32;

    Destroy :: (node: *Node, data: *void) {
        using _ := cast(*TextInputData, data);
        array_reset(*buffer);
    }

    Serialize :: (serializer: *Serializer, node: *Node, data: *void) {
        using _ := cast(*TextInputData, data);
        // ...
    }

    Deserialize :: (deserializer: *Deserializer, node: *Node, data: *void) {
        using _ := cast(*TextInputData, data);
        // ...
    }
}

TextInputBehavior :: (node: *Node) -> *TextInputData, submitted: bool {
    input, is_new := AddUserData(node, TextInputData);
    if ButtonBehavior(node).pressed || node.state_flags & .ActiveLastFrame {
        node.state_flags |= .Active;
    }

    submitted := false;
    if node.state_flags & .Active {
        if context.omg.input.text.count > 0 {
            Insert(input, context.omg.input.text);
        }
        if IsKeyPressed(.Backspace) {
            Backspace(input);
        }
        if IsKeyPressed(.Return) {
            node.state_flags &= ~.Active;
            submitted = true;
        }
    }

    return input, submitted;
}
```

## Layout
Layout in OhMyGUI is done at the end of the frame based on different properties that the user can set. There are 5 layout modes currently available, which define how children are positioned:
* None
* LeftToRight
* RightToLeft
* TopToBottom
* BottomToTop

The None layout mode means child nodes are not positioned. The offset property of the node is used in that case as the position of the node relative to its parent.

Sizing can be parameterized in three ways, on both the X and Y axis:
* Pixels (`SizePx(value)` function): set the pixel size of the node to the specified value.
* ParentPercent (`SizePercent(value)` function): set the pixel size of the node to value multiplied by the parent's size.
* FitChildren (`SizeFit()` function): set the size of the node to the sum of its children, plus the padding and the child gap.
* FillParent (`SizeFill(weight)` function): fill the available space in the parent after nodes with fit and fixed sizing have been calculated. A weight value is used to determine the repartition of the space between the children.
