TreeNodeData :: struct {
    opened: bool;

    Serialize :: (serializer: *Serializer, node: *Node, data: *void) {
        using _ := cast(*TreeNodeData, data);
        WriteBool(serializer, "opened", opened);
    }

    Deserialize :: (deserializer: *Deserializer, node: *Node, data: *void) -> bool {
        using _ := cast(*TreeNodeData, data);

        if !ReadBool(deserializer, "opened", *opened) {
            return false;
        }

        return true;
    }
}

TreeNodeStyle :: struct {
    tree_item: ButtonStyle;
    arrow_size: float;
    arrow_style: enum {
        Arrow;
        Chevron;
    };
    indent: s8;
    animate: enum_flags {
        ContentWidth;
        ContentHeight;
    } = .ContentHeight;
}

TreeNodeFlags :: enum_flags {
    Leaf;
    OpenByDefault;
    NoIndent;
    Selected;
    OpenOnArrowClick;
    OpenOnDoubleClick;
    ForceOpen;
}

/**
 * @brief Collapsible tree node widget.
 */
TreeNode :: (parent: *Node, text: string, flags: TreeNodeFlags = 0, style: *TreeNodeStyle = null, location := #caller_location) -> contents: *Node, tree_item: *Node, tree_node: *Node {
    EnsureStyle(*style, "tree_node");

    node, is_new := GetNode(parent, location);
    {
        SetSize(node, SizeFill(), SizeFit());
        SetLayout(node, .TopToBottom);
        SetChildGap(node, parent.child_gap);

        data, is_new_data := AddUserData(node, TreeNodeData, recycle=true);
        using data;

        if !(flags & .Leaf) {
            if (flags & .ForceOpen) {
                opened = true;
            } else if is_new_data && (flags & .OpenByDefault) {
                opened = true;
            }
        }

        if opened {
            node.state_flags |= .Active;
        }

        tree_item := GetNode(node);
        {
            SetSize(tree_item, SizeFill(), SizeFit());
            SetLayout(tree_item, .LeftToRight);
            SetChildAlign(tree_item, 0, 0.5);

            if !(flags & .OpenOnArrowClick) && !(flags & .Leaf) {
                button := ButtonBehavior(tree_item);
                interact := ifx (flags & .OpenOnDoubleClick) != 0 then button.double_clicked else button.released;
                if interact {
                    opened = !opened;

                    if opened {
                        node.state_flags |= .Active;
                    } else {
                        node.state_flags &= ~.Active;
                    }
                }
            }

            if flags & .Selected {
                tree_item.state_flags |= .Active;
            }

            icon := GetNode(tree_item, "icon");
            SetSize(icon, SizePx(style.arrow_size), SizePx(style.arrow_size));

            if (flags & .OpenOnArrowClick) && !(flags & .Leaf) {
                button := ButtonBehavior(icon);
                interact := ifx (flags & .OpenOnDoubleClick) != 0 then button.double_clicked else button.released;
                if interact {
                    opened = !opened;

                    if opened {
                        node.state_flags |= .Active;
                    } else {
                        node.state_flags &= ~.Active;
                    }
                }

                tree_item.state_flags |= icon.state_flags;
            }

            state := GetState(tree_item);

            SetTextColor(icon, style.tree_item.states[state].text.text_color);

            if flags & .Leaf {
                SetDraw(icon, null);
            } else if #complete style.arrow_style == {
            case .Arrow;
                SetDraw(icon, (draw_list: *DrawList, node: *Node) -> bool {
                    if IsClipped(draw_list, node.rect) {
                        return false;
                    }

                    rotation := ifx !(node.parent.parent.state_flags & .Active) then -PI * 0.5 else 0.0;
                    DrawArrow(draw_list, node, rotation);

                    return true;
                });

            case .Chevron;
                SetDraw(icon, (draw_list: *DrawList, node: *Node) -> bool {
                    if IsClipped(draw_list, node.rect) {
                        return false;
                    }

                    rotation := ifx !(node.parent.parent.state_flags & .Active) then -PI * 0.5 else 0.0;
                    DrawChevron(draw_list, node, rotation);

                    return true;
                });
            }

            Apply(tree_item, style.tree_item.states[state].background);

            text_node := GetNode(tree_item, "text");
            SetText(text_node, text);
            SetSize(text_node, SizeFill(), SizeFit());

            Apply(text_node, style.tree_item.states[state].text);
        }

        contents: *Node;
        if opened {
            contents = GetNode(node);
            SetSize(contents, SizeFill(), SizeFit());
            SetLayout(contents, .TopToBottom);

            SetChildGap(contents, parent.child_gap);

            if !is_new {
                if style.animate & .ContentWidth {
                    contents.layout_anim_flags |= .AnimateWidth;
                }
                if style.animate & .ContentHeight {
                    contents.layout_anim_flags |= .AnimateHeight;
                }
            }

            if !(flags & .NoIndent) {
                contents.padding.x = style.indent;
            }
        }

        return contents, tree_item, node;
    }
}

/**
 * @brief Collapsible header widget.
 */
CollapsingHeader :: (parent: *Node, text: string, flags: TreeNodeFlags = 0, style: *TreeNodeStyle = null, location := #caller_location) -> contents: *Node, tree_item: *Node, tree_node: *Node {
    EnsureStyle(*style, "collapsing_header");

    contents, tree_item, tree_node := TreeNode(parent, text, flags, style, location);
    return contents, tree_item, tree_node;
}
