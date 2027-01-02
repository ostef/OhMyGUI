Axis :: enum u8 {
    X;
    Y;
}

AxisFlags :: enum_flags u8 {
    X;
    Y;
}

GetCrossAxis :: inline (axis: Axis) -> Axis {
    return ifx axis == .X then .Y else .X;
}

/**
 * @brief Layout size description for one axis.
 *
 * @see SizePx
 * @see SizePercent
 * @see SizeFill
 * @see SizeFit
 */
Size1D :: struct {
    Kind :: enum u8 {
        Pixels;        ///> Size is a fixed pixel value.
        ParentPercent; ///> Size is a multiple of the parent's size.
        FillParent;    ///> Size fills the remainder after all siblings have been sized. `value` is normalized between siblings (two siblings at fill{2} is the same as fill{1}).
        FitChildren;   ///> Size is the sum of the children's size, plus padding and child gap.
    }

    kind: Kind;
    value: float;
}

SizePx :: inline (value: float) -> Size1D {
    return .{kind=.Pixels, value=value};
}

SizePercent :: inline (value: float) -> Size1D {
    return .{kind=.ParentPercent, value=value};
}

/**
 * @brief Fill the remainder after all siblings have been sized. `value` is normalized between siblings (two siblings at fill{2} is the same then fill{1}).
 *
 * Fill the remainder after all siblings have been sized. `value` is normalized between siblings (two siblings at fill{2} is the same then fill{1}).
 * On the cross layout axis, value is ignored and the node always fills all the available space.
 */
SizeFill :: inline (ratio := 1.0) -> Size1D {
    return .{kind=.FillParent, value=ratio};
}

SizeFit :: inline () -> Size1D {
    return .{kind=.FitChildren};
}

/**
 * @brief Layout size description on the X and Y axes.
 */
Size2D :: struct {
    x: Size1D;
    y: Size1D;

    #overlay(x)
    axes: [2]Size1D;
}

operator*[] :: inline (size: Size2D, index: int) -> *Size1D #no_abc {
    return *size.axes[index];
}

operator*[] :: inline (size: Size2D, axis: Axis) -> *Size1D #no_abc {
    return *size.axes[axis];
}

/**
 * @brief Layout mode of a node's children.
 *
 * The layout mode only affects the children's position.
 */
LayoutMode :: enum u8 {
    None;        ///> Do not position children.
    LeftToRight; ///> Position children from left-to-right. Children declared first appear leftmost. Child alignment goes from left to right.
    RightToLeft; ///> Position children from right-to-left. Children declared first appear rightmost. Child alignment goes from right to left.
    TopToBottom; ///> Position children from top-to-bottom. Children declared first appear topmost. Child alignment goes from top to bottom.
    BottomToTop; ///> Position children from bottom-to-top. Children declared first appear bottommost. Child alignment goes from bottom to top.
}

GetLayoutAxis :: inline (node: *Node) -> Axis {
    return GetLayoutAxis(node.child_layout_mode);
}

GetLayoutAxis :: inline (mode: LayoutMode) -> Axis {
    if mode == .TopToBottom || mode == .BottomToTop {
        return .Y;
    } else {
        return .X;
    }
}

IsLayoutReverseDirection :: inline (node: *Node) -> bool, float {
    reverse, sign := IsLayoutReverseDirection(node.child_layout_mode);
    return reverse, sign;
}

IsLayoutReverseDirection :: inline (mode: LayoutMode) -> bool, float {
    return mode == .RightToLeft || mode == .BottomToTop, cast(float, mode == .RightToLeft || mode == .BottomToTop) * 2 - 1;
}

MergeSort :: (first: *Node) -> *Node {
    Split :: (first: *Node) -> *Node {
        fast := first;
        slow := first;

        // Fast moves twice as fast as slow, so when fast reaches the end
        // slow is at the middle
        while fast && fast.next_sibling && fast.next_sibling.next_sibling {
            fast = fast.next_sibling.next_sibling;
            slow = slow.next_sibling;
        }

        next := slow.next_sibling;
        slow.next_sibling = null;

        return next;
    }

    Merge :: (first: *Node, second: *Node) -> *Node {
        if !first {
            return second;
        }
        if !second {
            return first;
        }

        if first.z_index < second.z_index {
            first.next_sibling = Merge(first.next_sibling, second);

            return first;
        } else {
            second.next_sibling = Merge(first, second.next_sibling);

            return second;
        }
    }

    if !first || !first.next_sibling {
        return first;
    }

    second := Split(first);

    first = MergeSort(first);
    second = MergeSort(second);

    return Merge(first, second);
}

SortChildren :: (node: *Node) {
    if node.flags & .SortChildren {
        node.first_child = MergeSort(node.first_child);

        index: s32 = 0;
        node.last_child = node.first_child;
        while node.last_child && node.last_child.next_sibling {
            node.last_child.z_index = index;
            index += 1;

            node.last_child = node.last_child.next_sibling;
        }

        if node.last_child {
            node.last_child.z_index = index;
        }
    }

    for :Children node {
        SortChildren(it);
    }
} @Profile

LayoutNodes :: (root: *Node) #no_abc {
    assert(root.parent == null);
    assert(root.desired_size.x.kind == .Pixels);
    assert(root.desired_size.y.kind == .Pixels);

    SortChildren(root);

    LayoutFixedAndFitSizing(root, .X);
    LayoutFillAndPercentSizing(root, .X);

    LayoutWrapText(root);

    LayoutFixedAndFitSizing(root, .Y);
    LayoutFillAndPercentSizing(root, .Y);

    root.relative_position = .{0,0};
    root.rect.xy = .{0,0};
    root.rect.zw = root.size;
    root.clipped_rect = root.rect;

    LayoutPosition(root);
} @Profile

LayoutFixedAndFitSizing :: (node: *Node, axis: Axis) #no_abc {
    layout_axis := GetLayoutAxis(node);

    for :Children node {
        LayoutFixedAndFitSizing(it, axis);

        if node.child_layout_mode != .None && layout_axis == axis {
            node.children_size[axis] += it.size[axis];
        } else {
            node.children_size[axis] = max(node.children_size[axis], it.size[axis]);
        }
    }

    min_should_fit := node.min_max_size_fit & xx (node.min_max_size_fit.MinFitWidth << axis) != 0;
    max_should_fit := node.min_max_size_fit & xx (node.min_max_size_fit.MaxFitWidth << axis) != 0;

    text_size: Vec2f;
    if (node.flags & .TextNode) && (axis == .X || !(node.flags & .WrapText)) && (node.desired_size[axis].kind == .FitChildren || min_should_fit || max_should_fit) {
        text_size = CalculateTextSize(GetFont(node.font_id), xx node.text_size, node.text);
    }

    if min_should_fit {
        if !(node.flags & .TextNode) {
            node.min_size[axis] = ceil(node.children_size[axis] + node.padding.xy[axis] + node.padding.zw[axis]);
        } else if axis == .X || !(node.flags & .WrapText) {
            node.min_size[axis] = ceil(text_size[axis]);
        }
    }
    if max_should_fit {
        if !(node.flags & .TextNode) {
            node.max_size[axis] = ceil(node.children_size[axis] + node.padding.xy[axis] + node.padding.zw[axis]);
        } else if axis == .X || !(node.flags & .WrapText) {
            node.max_size[axis] = ceil(text_size[axis]);
        }
    }

    // We should set the size to fit also if min size is set to fit and we want to fill the parent
    // We need this because otherwise a we can't have a parent that wants to fit with children that wants to fill with a min size of fit
    should_fit := node.desired_size[axis].kind == .FitChildren || (node.desired_size[axis].kind == .FillParent && min_should_fit);

    if should_fit {
        if node.flags & .TextNode {
            if axis == .X || !(node.flags & .WrapText) {
                node.size[axis] = ceil(text_size[axis]);
            }
        } else {
            node.size[axis] = ceil(node.children_size[axis] + node.padding.xy[axis] + node.padding.zw[axis]);
        }
        node.size[axis] = clamp(node.size[axis], node.min_size[axis], node.max_size[axis]);
    } else if node.desired_size[axis].kind == .Pixels {
        node.size[axis] = Round(node.desired_size[axis].value);
        node.size[axis] = clamp(node.size[axis], node.min_size[axis], node.max_size[axis]);
    }

    // Add child gap
    if node.child_layout_mode != .None && layout_axis == axis && should_fit && !(node.flags & .TextNode) {
        node.size[axis] += ceil((node.num_children - 1) * cast(float, node.child_gap[axis]));
        node.size[axis] = clamp(node.size[axis], node.min_size[axis], node.max_size[axis]);
    }
} @Profile

LayoutFillAndPercentSizing :: (node: *Node, axis: Axis) #no_abc {
    layout_axis := GetLayoutAxis(node);

    for :Children node {
        if it.desired_size[axis].kind != .ParentPercent {
            continue;
        }

        prev_size := it.size[axis];

        it.size[axis] = max(it.desired_size[axis].value * (node.size[axis] - node.padding.xy[axis] - node.padding.zw[axis]), prev_size);
        it.size[axis] = clamp(it.size[axis], it.min_size[axis], it.max_size[axis]);

        if axis == layout_axis {
            added_size := it.size[axis] - prev_size;
            node.children_size[axis] += added_size;
        } else {
            node.children_size[axis] = max(node.children_size[axis], it.size[axis]);
        }
    }

    // @Todo: should we remove this? I think None layout mode should work the same as the other modes
    // This branch was useful because we often wanted to fill a percentage of the parent without taking
    // siblings into account but we now have ParentPercent sizing
    if node.child_layout_mode == .None {
        // Warning: the weight does not take into account siblings in None layout mode!
        remaining_size := node.size[axis] - node.padding.xy[axis] - node.padding.zw[axis]
            - node.children_size[axis]
            - (node.num_children - 1) * node.child_gap[axis];
        remaining_size = floor(remaining_size);
        for :Children node {
            if it.desired_size[axis].kind != .FillParent {
                continue;
            }

            prev_size := it.size[axis];

            it.size[axis] = floor(remaining_size * it.desired_size[axis].value);
            it.size[axis] = clamp(it.size[axis], it.min_size[axis], it.max_size[axis]);

            added_size := it.size[axis] - prev_size;
            node.children_size[axis] += added_size;
        }
    } else if layout_axis == axis {
        remaining_size := node.size[axis] - node.padding.xy[axis] - node.padding.zw[axis]
            - node.children_size[axis]
            - (node.num_children - 1) * node.child_gap[axis];
        remaining_size = floor(remaining_size);

        total_weights := 0.0;
        num_fill_children := 0;

        for :Children node {
            if it.desired_size[axis].kind != .FillParent {
                continue;
            }

            total_weights += it.desired_size[axis].value;

            if (remaining_size < 0 && abs(it.min_size[axis] - it.size[axis]) < 0.00001)
            || (remaining_size > 0 && abs(it.max_size[axis] - it.size[axis]) < 0.00001) {
                continue;
            }

            num_fill_children += 1;
        }

        iter := 0;
        while iter < 10 && num_fill_children > 0 && abs(remaining_size) > 0.00001 {
            defer iter += 1;

            for :Children node {
                if it.desired_size[axis].kind != .FillParent  {
                    continue;
                }

                if (remaining_size < 0 && abs(it.min_size[axis] - it.size[axis]) < 0.00001)
                || (remaining_size > 0 && abs(it.max_size[axis] - it.size[axis]) < 0.00001) {
                    continue;
                }

                prev_size := it.size[axis];
                if total_weights > 0 {
                    it.size[axis] += floor(remaining_size * it.desired_size[axis].value / total_weights);
                }
                it.size[axis] = clamp(it.size[axis], it.min_size[axis], it.max_size[axis]);

                if (remaining_size < 0 && abs(it.min_size[axis] - it.size[axis]) < 0.00001)
                || (remaining_size > 0 && abs(it.max_size[axis] - it.size[axis]) < 0.00001) {
                    num_fill_children -= 1;
                }

                added_size := it.size[axis] - prev_size;
                node.children_size[axis] += added_size;
            }

            if total_weights <= 0 {
                break;
            }

            remaining_size = node.size[axis] - node.padding.xy[axis] - node.padding.zw[axis]
                - node.children_size[axis]
                - (node.num_children - 1) * node.child_gap[axis];
            remaining_size = floor(remaining_size);
        }
    }

    for :Children node {
        if (node.child_layout_mode == .None || layout_axis != axis) && it.desired_size[axis].kind == .FillParent {
            // Weight is always 1 because on the cross axis there is only one element laid out
            // SizeFill with a non 1 weight does not make much sense, use SizePercent instead
            it.size[axis] = floor(node.size[axis] - node.padding.xy[axis] - node.padding.zw[axis]);
            it.size[axis] = clamp(it.size[axis], it.min_size[axis], it.max_size[axis]);
            node.children_size[axis] = max(node.children_size[axis], it.size[axis]);
        }

        LayoutFillAndPercentSizing(it, axis);
    }
} @Profile

LayoutPosition :: (node: *Node) #no_abc {
    anim_delta_time_factor := context.omg.delta_time / Reference_Delta_Time;

    if node.child_layout_mode == .None {
        remaining_size := node.size - ToVec2f(node.padding.xy) - ToVec2f(node.padding.zw) - node.children_size;

        for :Children node {
            if it.layout_anim_flags & .AnimateSizeX {
                it.size.x = Animate(it.prev_frame_layout.size.x, it.size.x, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
            }

            if it.layout_anim_flags & .AnimateSizeY {
                it.size.y = Animate(it.prev_frame_layout.size.y, it.size.y, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
            }

            it.relative_position = ceil(ToVec2f(node.padding.xy) + Scale(node.size - it.size, node.child_align));
            it.relative_position += Round(it.offset);
            it.relative_position += Round(node.scroll);

            if it.layout_anim_flags & .AnimateRelativeX && !(it.layout_anim_flags & .AnimateAbsoluteX) {
                it.relative_position.x = Animate(it.prev_frame_layout.relative_position.x, it.relative_position.x, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
            }
            if it.layout_anim_flags & .AnimateRelativeY && !(it.layout_anim_flags & .AnimateAbsoluteY){
                it.relative_position.y = Animate(it.prev_frame_layout.relative_position.y, it.relative_position.y, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
            }

            it.rect.xy = node.rect.xy + it.relative_position;

            if it.layout_anim_flags & .AnimateAbsoluteX {
                it.rect.x = Animate(it.prev_frame_layout.absolute_position.x, it.rect.x, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
            }
            if it.layout_anim_flags & .AnimateAbsoluteY {
                it.rect.y = Animate(it.prev_frame_layout.absolute_position.y, it.rect.y, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
            }

            it.rect.zw = node.rect.xy + it.relative_position + it.size;
            it.clipped_rect = ClipRect(it.rect, node.clipped_rect);

            LayoutPosition(it);
        }

        return;
    }

    axis := GetLayoutAxis(node);
    cross := GetCrossAxis(axis);
    reverse := IsLayoutReverseDirection(node);

    node.children_size[axis] += (node.num_children - 1) * node.child_gap[axis];

    remaining_size := node.size[axis] - node.padding.xy[axis] - node.padding.zw[axis]
            - node.children_size[axis];
    axis_align_offset := remaining_size * node.child_align[axis];
    cross_size := node.size[cross] - node.padding.xy[cross] - node.padding.zw[cross];

    cursor := ifx reverse
        then floor(node.size[axis] - node.padding.zw[axis] - axis_align_offset)
        else ceil(node.padding.xy[axis] + axis_align_offset);

    first := true;
    for :Children node {
        defer first = false;

        if reverse {
            cursor -= it.size[axis] + node.child_gap[axis] * cast(float, !first);
            cursor = floor(cursor);
        }

        if it.layout_anim_flags & .AnimateSizeX {
            it.size.x = Animate(it.prev_frame_layout.size.x, it.size.x, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
        }

        if it.layout_anim_flags & .AnimateSizeY {
            it.size.y = Animate(it.prev_frame_layout.size.y, it.size.y, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
        }

        it.relative_position[axis] = cursor;
        it.relative_position[cross] = ceil(node.padding.xy[cross] + (cross_size - it.size[cross]) * node.child_align[cross]);

        if !reverse {
            cursor += it.size[axis] + node.child_gap[axis];
            cursor = ceil(cursor);
        }

        it.relative_position += Round(it.offset);
        it.relative_position += Round(node.scroll);

        if it.layout_anim_flags & .AnimateRelativeX && !(it.layout_anim_flags & .AnimateAbsoluteX) {
            it.relative_position.x = Animate(it.prev_frame_layout.relative_position.x, it.relative_position.x, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
        }
        if it.layout_anim_flags & .AnimateRelativeY && !(it.layout_anim_flags & .AnimateAbsoluteY){
            it.relative_position.y = Animate(it.prev_frame_layout.relative_position.y, it.relative_position.y, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
        }

        it.rect.xy = node.rect.xy + it.relative_position;

        if it.layout_anim_flags & .AnimateAbsoluteX {
            it.rect.x = Animate(it.prev_frame_layout.absolute_position.x, it.rect.x, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
        }
        if it.layout_anim_flags & .AnimateAbsoluteY {
            it.rect.y = Animate(it.prev_frame_layout.absolute_position.y, it.rect.y, it.layout_anim_lerp_factor * context.omg.global_animation_speed * anim_delta_time_factor);
        }

        it.rect.zw = node.rect.xy + it.relative_position + it.size;

        it.clipped_rect = ClipRect(it.rect, node.clipped_rect);

        LayoutPosition(it);
    }
} @Profile

LayoutWrapText :: (node: *Node) #no_abc {
    if (node.flags & .TextNode) && (node.flags & .WrapText) && node.desired_size.y.kind == .FitChildren {
        iter: TextGlyphIterator;
        iter.font = GetFont(node.font_id);
        iter.font_size = xx node.text_size;
        iter.text = node.text;
        iter.bounds = node.size;
        for :WordWrap iter {
        }

        node.size.y = iter.computed_size.y;
    }

    for :Children node {
        LayoutWrapText(it);
    }
} @Profile

Animate :: inline (current: float, target: float, lerp_factor: float) -> float {
    if lerp_factor <= 0 || lerp_factor >= 1 {
        return target;
    }

    if abs(current - target) < 0.00001 {
        return target;
    }

    current = lerp(current, target, lerp_factor);
    if abs(current - target) < 0.00001 {
        current = target;
    }

    return current;
}
