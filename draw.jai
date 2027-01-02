/**
 * @brief Opaque handle to a GPU texture.
 */
TextureHandle :: u64;

/**
 * @brief Rounded clip box.
 *
 * Rounded clip box. Clipping is done on the GPU in the fragment shader.
 */
ClipBox :: struct {
    bounds: Vec4f;
    corner_radiuses: Vec4f;
}

/**
 * @brief Texture information for a draw command.
 *
 * Texture information for a draw command. Contains a handle and a flag that specifies whether the texture has a 1x1 white pixel at (0, 0).
 */
DrawCommandTexture :: struct {
    handle: TextureHandle;
    has_white_px: bool;
}

/**
 * @brief Type of draw command.
 */
DrawCommandKind :: enum u8 {
    DrawTriangles;    ///> Draw indexed triangles. @see DrawTrianglesCommand
    BlurRenderTarget; ///> Blur the contents of the render target in a rounded rectangle area. @see BlurRenderTargetCommand
}

/**
 * @brief Draw indexed triangles.
 */
DrawTrianglesCommand :: struct {
    texture: DrawCommandTexture;
    index_offset: u32;
    num_indices: u32;
}

/**
 * @brief Blur the contents of the render target in a rounded rectangle area.
 */
BlurRenderTargetCommand :: struct {
    blur_size: float;
    bounds: Vec4f;
    corner_radiuses: Vec4f;
    clip_box_index: s32;
}

/**
 * @brief Command for the renderer.
 */
DrawCommand :: union kind: DrawCommandKind {
    .DrawTriangles ,, draw_triangles: DrawTrianglesCommand;
    .BlurRenderTarget ,, blur_render_target: BlurRenderTargetCommand;
}

/**
 * @brief 2D vertex.
 */
Vertex :: struct {
    position: Vec2f;
    tex_coords: Vec2f;
    color: RGBA8;
    sdf_texture_blur: float;
    sdf_texture_range: float;
    clip_box_index: s32;
}

/**
 * @brief List of vertices, indices, clip boxes and draw commands.
 */
DrawList :: struct {
    draw_commands: [..]DrawCommand;
    clip_boxes: [..]ClipBox;
    clip_box_stack: [..]s32; ///> Indices into the clip_boxes array. The top of the stack is the current clip box.
    vertices: [..]Vertex;
    indices: [..]u32;        ///> List of indices into the vertices array.
    path: [..]PathPoint;     ///> Local PathPoint array provided for convenience and performance, recycled for each drawing.
}

InitDrawList :: (draw_list: *DrawList) {
    draw_list.draw_commands.allocator = context.allocator;
    draw_list.clip_boxes.allocator = context.allocator;
    draw_list.clip_box_stack.allocator = context.allocator;
    draw_list.vertices.allocator = context.allocator;
    draw_list.indices.allocator = context.allocator;
    draw_list.path.allocator = context.allocator;
}

DestroyDrawList :: (draw_list: *DrawList) {
    array_reset(*draw_list.draw_commands);
    array_reset(*draw_list.clip_boxes);
    array_reset(*draw_list.clip_box_stack);
    array_reset(*draw_list.vertices);
    array_reset(*draw_list.indices);
    array_reset(*draw_list.path);
    draw_list.* = .{};
}

ClearDrawList :: (draw_list: *DrawList) {
    array_reset_keeping_memory(*draw_list.draw_commands);
    array_reset_keeping_memory(*draw_list.clip_boxes);
    array_reset_keeping_memory(*draw_list.clip_box_stack);
    array_reset_keeping_memory(*draw_list.vertices);
    array_reset_keeping_memory(*draw_list.indices);
    array_reset_keeping_memory(*draw_list.path);
}

GetCurrentDrawCall :: (draw_list: *DrawList) -> *DrawTrianglesCommand {
    if draw_list.draw_commands.count <= 0 {
        return null;
    }

    current := *draw_list.draw_commands[draw_list.draw_commands.count - 1];
    if current.kind != .DrawTriangles {
        return null;
    }

    return *current.draw_triangles;
}

GetCurrentClipBoxIndex :: (draw_list: *DrawList) -> s32 #no_abc {
    if draw_list.clip_box_stack.count <= 0 {
        return -1;
    }
    return draw_list.clip_box_stack[draw_list.clip_box_stack.count - 1];
}

/**
 * @brief Clip a rounded box against another rounded box.
 *
 * Clip a rounded box against another rounded box. Tries to keep corners rounded or cut-off where it makes sense.
 * Because all clip boxes are represented with a simple rounded box, certain clipping situations cannot be represented
 * accurately, we can provide good results most of the time.
 *
 * This is not perfect and can be worked on some more.
 */
ClipBoxAgainstBox :: (a: ClipBox, b: ClipBox) -> ClipBox {
    a_corners := Vec2f.[
        .{a.bounds.x, a.bounds.y},
        .{a.bounds.z, a.bounds.y},
        .{a.bounds.x, a.bounds.w},
        .{a.bounds.z, a.bounds.w},
    ];
    a_inner_corners := Vec2f.[
        .{a.bounds.x + a.corner_radiuses.x, a.bounds.y + a.corner_radiuses.x},
        .{a.bounds.z - a.corner_radiuses.y, a.bounds.y + a.corner_radiuses.y},
        .{a.bounds.x + a.corner_radiuses.z, a.bounds.w - a.corner_radiuses.z},
        .{a.bounds.z - a.corner_radiuses.w, a.bounds.w - a.corner_radiuses.w},
    ];
    b_corners := Vec2f.[
        .{b.bounds.x, b.bounds.y},
        .{b.bounds.z, b.bounds.y},
        .{b.bounds.x, b.bounds.w},
        .{b.bounds.z, b.bounds.w},
    ];
    b_inner_corners := Vec2f.[
        .{b.bounds.x + b.corner_radiuses.x, b.bounds.y + b.corner_radiuses.x},
        .{b.bounds.z - b.corner_radiuses.y, b.bounds.y + b.corner_radiuses.y},
        .{b.bounds.x + b.corner_radiuses.z, b.bounds.w - b.corner_radiuses.z},
        .{b.bounds.z - b.corner_radiuses.w, b.bounds.w - b.corner_radiuses.w},
    ];
    new_corner_radiuses := a.corner_radiuses;

    clipped_bounds := ClipRect(a.bounds, b.bounds);

    for i: 0..3 {
        b_corner_rect := Vec4f.{
            xy=min(b_corners[i], b_inner_corners[i]),
            zw=max(b_corners[i], b_inner_corners[i])
        };

        if RectIntersectsRect(b_corner_rect, a.bounds) {
            new_corner_radiuses[i] = max(new_corner_radiuses[i], b.corner_radiuses[i]);
        }
    }

    return .{bounds=clipped_bounds, corner_radiuses=new_corner_radiuses};
} @Profile

/**
 * @brief Preallocate a number of vertices.
 */
ReserveVertices :: (draw_list: *DrawList, count: int) {
    if draw_list.vertices.count + count <= draw_list.vertices.allocated {
        return;
    }

    array_reserve(*draw_list.vertices, draw_list.vertices.count + count);
}

/**
 * @brief Push a new vertex into the DrawList.
 *
 * Push a new vertex into the DrawList. Warning: this can invalidate pointers returned by previous calls to
 * PushVertex. Make sure to reserve enough vertices using ReserveVertices when you need to manipulate multiple consecutive vertices.
 */
PushVertex :: inline (draw_list: *DrawList) -> *Vertex {
    vertex := array_add(*draw_list.vertices);
    vertex.clip_box_index = GetCurrentClipBoxIndex(draw_list);
    return vertex;
}

/**
 * @brief Get the index of the last pushed vertex.
 */
GetCurrentIndex :: inline (draw_list: *DrawList) -> u32 {
    return xx draw_list.vertices.count;
}

/**
 * @brief Push a new index.
 *
 * Push a new index. Contains additional code that manipulates draw calls, when pushing a lot of indices consider using PushIndices.
 *
 * @see PushIndices
 */
PushIndex :: inline (draw_list: *DrawList, value: u32) {
    draw_call := GetCurrentDrawCall(draw_list);
    if !draw_call {
        draw_call = PushDrawCall(draw_list);
    }

    draw_call.num_indices += 1;

    array_add(*draw_list.indices, value);
}

/**
 * @brief Push one or more indices.
 *
 * @returns An array of indices to be modified. Can be invalidated by later calls to PushIndex and PushIndices.
 */
PushIndices :: (draw_list: *DrawList, count: u32) -> []u32 {
    draw_call := GetCurrentDrawCall(draw_list);
    if !draw_call {
        draw_call = PushDrawCall(draw_list);
    }

    draw_call.num_indices += count;

    if draw_list.indices.count + count > draw_list.indices.allocated {
        array_reserve(*draw_list.indices, draw_list.indices.allocated + count);
    }

    data := draw_list.indices.data + draw_list.indices.count;
    draw_list.indices.count += count;

    return .{data=data, count=count};
}

/**
 * @brief Disable clipping.
 *
 * Push a new clip box index that disables clipping.
 */
PushDisableClipBox :: inline (draw_list: *DrawList) {
    array_add(*draw_list.clip_box_stack, -1);
}

/**
 * @brief Push a new clip box.
 *
 * @param global If true the new clip box is not clipped against the current clip box and is pushed as-is.
 */
PushClipBox :: (draw_list: *DrawList, bounds: Vec4f, corner_radiuses: Vec4f = .{}, global := false) {
    box := array_add(*draw_list.clip_boxes);
    box.bounds = bounds;
    box.corner_radiuses = corner_radiuses;

    if !global {
        current_index := GetCurrentClipBoxIndex(draw_list);
        if current_index >= 0 {
            current := draw_list.clip_boxes[current_index];
            box.* = ClipBoxAgainstBox(box, current);
        }
    }

    array_add(*draw_list.clip_box_stack, xx (draw_list.clip_boxes.count - 1));
}

/**
 * @brief Pop the current clip box.
 */
PopClipBox :: (draw_list: *DrawList) {
    pop(*draw_list.clip_box_stack);
}

/**
 * @brief Test if the rectangle is clipped by the current clip box.
 */
IsClipped :: (draw_list: *DrawList, bounds: Vec4f) -> bool {
    index := GetCurrentClipBoxIndex(draw_list);
    if index < 0 {
        return false;
    }

    clipped := ClipRect(bounds, draw_list.clip_boxes[index].bounds);
    return clipped.x > clipped.z || clipped.y > clipped.w;
}

/**
 * @brief Push a new DrawTriangles command.
 *
 * Push a new DrawTriangles command. Copies the texture of the previous DrawTriangles command.
 *
 * @returns The new DrawTriangles command
 */
PushDrawCall :: (draw_list: *DrawList) -> *DrawTrianglesCommand {
    new: *DrawCommand;

    current := GetCurrentDrawCall(draw_list);
    if current {
        new = array_add(*draw_list.draw_commands);
        new.* = .{kind=.DrawTriangles, draw_triangles=current.*};
    } else {
        new = array_add(*draw_list.draw_commands);
        new.kind = .DrawTriangles;
    }

    new.draw_triangles.index_offset = xx draw_list.indices.count;
    new.draw_triangles.num_indices = 0;

    return *new.draw_triangles;
}

/**
 * @brief Push a new BlurRenderTarget command.
 */
BlurRenderTarget :: (draw_list: *DrawList, blur_size: float, bounds: Vec4f, corner_radiuses: Vec4f) {
    array_add(*draw_list.draw_commands, .{
        kind=.BlurRenderTarget,
        blur_render_target=.{
            blur_size,
            bounds,
            corner_radiuses,
            GetCurrentClipBoxIndex(draw_list),
        }
    });
}

/**
 * @brief Set the current texture of the DrawList.
 *
 * Set the current texture of the DrawList. Pushes a new command if the previous texture is different, unless it is null
 * and the new texture embeds a white pixel at (0,0), or the previous texture embeds a white pixel and the new texture is null.
 *
 * @param has_white_px Does the texture have a white pixel at (0,0) ?
 */
SetTexture :: (draw_list: *DrawList, texture: TextureHandle, has_white_px: bool = false) -> previous: DrawCommandTexture {
    return SetTexture(draw_list, .{texture, has_white_px});
}

/**
 * @brief Set the current texture of the DrawList.
 *
 * Set the current texture of the DrawList. Pushes a new command if the previous texture is different, unless it is null
 * and the new texture embeds a white pixel at (0,0), or the previous texture embeds a white pixel and the new texture is null.
 *
 * @param has_white_px Does the texture have a white pixel at (0,0) ?
 */
SetTexture :: (draw_list: *DrawList, texture: DrawCommandTexture) -> previous: DrawCommandTexture {
    draw_call := GetCurrentDrawCall(draw_list);
    previous := ifx draw_call then draw_call.texture;

    if draw_call && texture.handle == 0 && previous.has_white_px {
        return previous;
    }

    if !draw_call
    || (draw_call.num_indices > 0 && (draw_call.texture.handle != texture.handle || draw_call.texture.has_white_px != texture.has_white_px)) {
        draw_call = PushDrawCall(draw_list);
    }

    draw_call.texture = texture;
    if draw_call.texture.handle == 0 {
        draw_call.texture.has_white_px = true;
    }

    return previous;
}

/**
 * @brief Calculate the number of segments to draw an arc.
 */
GetNumSegmentsForCircle :: inline (radius: float, circle_ratio: float) -> int {
    return xx max(radius * context.omg.global_polygon_resolution * 4 * circle_ratio, 4 * circle_ratio * 3, 3);
}

/**
 * @brief Draw a filled rounded rectangle with optional blurring.
 */
DrawRect :: inline (
    draw_list: *DrawList,
    bounds: Vec4f,
    color: RGBA8,
    corner_radiuses: Vec4f = .{0,0,0,0},
    uv_bounds: Vec4f = .{0,0,0,0},
    blur_size := 0.0
) {
    DrawRect(draw_list, bounds, color, color, color, color, corner_radiuses, uv_bounds, blur_size);
}

/**
 * @brief Draw a filled rounded rectangle with optional blurring and colors for each corner.
 */
DrawRect :: inline (
    draw_list: *DrawList,
    bounds: Vec4f,
    colors: BoxColors,
    corner_radiuses: Vec4f = .{0,0,0,0},
    uv_bounds: Vec4f = .{0,0,0,0},
    blur_size := 0.0
) {
    DrawRect(draw_list, bounds, colors.top_left, colors.top_right, colors.bottom_left, colors.bottom_right, corner_radiuses, uv_bounds, blur_size);
}

/**
 * @brief Draw a filled rounded rectangle with optional blurring and colors for each corner.
 */
DrawRect :: (
    draw_list: *DrawList,
    bounds: Vec4f,
    color_top_left: RGBA8,
    color_top_right: RGBA8,
    color_bottom_left: RGBA8,
    color_bottom_right: RGBA8,
    corner_radiuses: Vec4f = .{0,0,0,0},
    uv_bounds: Vec4f = .{0,0,0,0},
    blur_size := 0.0
) #no_abc {
    // We don't use path + DrawConvexPolygon here because this produces geometry
    // that does not work well with gradients
    // What we do instead is create stacked horizontal strips from top to bottom that follow the rect's outline

    PushVertex :: (draw_list: *DrawList, position: Vec2f, scope := #scope_caller) -> *Vertex #expand {
        tx := InverseLerp(scope.bounds.x, scope.bounds.z, position.x);
        ty := InverseLerp(scope.bounds.y, scope.bounds.w, position.y);
        tx = clamp(tx, 0, 1);
        ty = clamp(ty, 0, 1);

        v := PushVertex(draw_list);
        v.position = position;

        a := MixColors(scope.color_top_left, scope.color_top_right, tx);
        b := MixColors(scope.color_bottom_left, scope.color_bottom_right, tx);

        v.color = MixColors(a, b, ty);
        v.tex_coords = .{lerp(uv_bounds.x, uv_bounds.z, tx), lerp(uv_bounds.y, uv_bounds.w, ty)};

        return v;
    }

    if bounds.z <= bounds.x || bounds.w <= bounds.y {
        return;
    }

    if IsClipped(draw_list, bounds) {
        return;
    }

    if (color_top_left & 0xff) == 0
    && (color_top_right & 0xff) == 0
    && (color_bottom_left & 0xff) == 0
    && (color_bottom_right & 0xff) == 0 {
        return;
    }

    blur_size = max(blur_size, context.omg.anti_alias_margin, 0.0);
    half_blur := blur_size * 0.5;

    half_size := (bounds.zw - bounds.xy) * 0.5;
    max_radius := min(half_size.x, half_size.y);

    radiuses := Vec4f.{
        max(min(corner_radiuses.x, max_radius), 0),
        max(min(corner_radiuses.y, max_radius), 0),
        max(min(corner_radiuses.z, max_radius), 0),
        max(min(corner_radiuses.w, max_radius), 0),
    };

    inner_radiuses := Vec4f.{
        max(radiuses.x - half_blur, 0),
        max(radiuses.y - half_blur, 0),
        max(radiuses.z - half_blur, 0),
        max(radiuses.w - half_blur, 0),
    };

    top_left := bounds.xy;
    top_left.x += min(max(radiuses.x, half_blur), max_radius);
    top_left.y += min(max(radiuses.x, half_blur), max_radius);

    top_right := Vec2f.{bounds.z, bounds.y};
    top_right.x -= min(max(radiuses.y, half_blur), max_radius);
    top_right.y += min(max(radiuses.y, half_blur), max_radius);

    bottom_left := Vec2f.{bounds.x, bounds.w};
    bottom_left.x += min(max(radiuses.z, half_blur), max_radius);
    bottom_left.y -= min(max(radiuses.z, half_blur), max_radius);

    bottom_right := bounds.zw;
    bottom_right.x -= min(max(radiuses.w, half_blur), max_radius);
    bottom_right.y -= min(max(radiuses.w, half_blur), max_radius);

    PushCornerVertices :: (draw_list: *DrawList, left: Vec2f, right: Vec2f, left_radius: float, right_radius: float, bottom: bool, scope := #scope_caller) -> num_segments: int #expand {
        #if #exists(context._Tracy) {
            context._Tracy.ZoneScoped("PushCornerVertices");
        }

        if left_radius <= 0 && right_radius <= 0 {
            n := Vec2f.{-1, -1};
            if bottom {
                n.y = -n.y;
            }

            v := PushVertex(draw_list, left + n * scope.blur_size);
            v.color &= 0xffffff00;

            PushVertex(draw_list, left);
            PushVertex(draw_list, right);

            n.x = -n.x;

            v = PushVertex(draw_list, right + n * scope.blur_size);
            v.color &= 0xffffff00;

            return 0;
        }

        left_dominant := left_radius > right_radius;
        start_angle: float = ---;
        dominant_angle_sign: float = ---;
        dominant_radius, non_dominant_radius: float = ---;
        dominant_center, non_dominant_center: Vec2f = ---;
        if left_dominant {
            start_angle = ifx bottom then PI else PI * 0.5;
            dominant_angle_sign = 1;
            dominant_radius = left_radius;
            non_dominant_radius = right_radius;
            dominant_center = left;
            non_dominant_center = right;
        } else {
            start_angle = ifx bottom then 0.0 else PI * 0.5;
            dominant_angle_sign = -1;
            dominant_radius = right_radius;
            non_dominant_radius = left_radius;
            dominant_center = right;
            non_dominant_center = left;
        }

        num_segments := GetNumSegmentsForCircle(dominant_radius + blur_size, 0.25);

        for i: 0..num_segments {
            #if #exists(context._Tracy) {
                context._Tracy.ZoneScoped("Iterate");
            }

            t := i / cast(float, num_segments);
            angle := start_angle + t * dominant_angle_sign * PI * 0.5;
            dominant_p := SampleCosSinTable(-angle);

            dominant_position := dominant_center + dominant_p * dominant_radius;
            non_dominant_p: Vec2f = ---;
            non_dominant_position: Vec2f = ---;

            if non_dominant_radius <= 0 {
                non_dominant_position = .{
                    non_dominant_center.x,
                    dominant_position.y,
                };

                if bottom && i == num_segments {
                    non_dominant_p = .{dominant_angle_sign, 1};
                } else if !bottom && i == 0 {
                    non_dominant_p = .{dominant_angle_sign, -1};
                } else {
                    non_dominant_p = .{dominant_angle_sign, 0};
                }
            } else if left_radius == right_radius {
                non_dominant_p = dominant_p;
                non_dominant_p.x = -non_dominant_p.x;
                non_dominant_position = .{
                    non_dominant_center.x + non_dominant_p.x * non_dominant_radius,
                    dominant_position.y,
                };
            } else {
                sin_y := ifx bottom
                    then InverseLerp(non_dominant_center.y, non_dominant_center.y + non_dominant_radius, dominant_position.y)
                    else InverseLerp(non_dominant_center.y, non_dominant_center.y - non_dominant_radius, dominant_position.y);
                sin_y = clamp(sin_y, 0, 1);
                angle := asin(sin_y);
                non_dominant_p = SampleCosSinTable(angle);
                non_dominant_p.x *= dominant_angle_sign;
                if !bottom {
                    non_dominant_p.y = -non_dominant_p.y;
                }

                non_dominant_position = .{
                    non_dominant_center.x + non_dominant_p.x * non_dominant_radius,
                    dominant_position.y,
                };
            }

            #if #exists(context._Tracy) {
                context._Tracy.ZoneScoped("Push vertices");
            }

            if left_dominant {
                // Outer
                v := PushVertex(draw_list, dominant_position + dominant_p * blur_size);
                v.color &= 0xffffff00;

                // Inner
                PushVertex(draw_list, dominant_position);
                PushVertex(draw_list, non_dominant_position);

                // Outer
                v = PushVertex(draw_list, non_dominant_position + non_dominant_p * blur_size);
                v.color &= 0xffffff00;
            } else {
                // Outer
                v := PushVertex(draw_list, non_dominant_position + non_dominant_p * blur_size);
                v.color &= 0xffffff00;

                // Inner
                PushVertex(draw_list, non_dominant_position);
                PushVertex(draw_list, dominant_position);

                // Outer
                v = PushVertex(draw_list, dominant_position + dominant_p * blur_size);
                v.color &= 0xffffff00;
            }
        }

        // Top/bottom blur margins
        {
            n := Vec2f.{0, ifx bottom then blur_size + left_radius else -blur_size - left_radius};
            if left_radius <= 0 {
                n.x = -blur_size - left_radius;
            }
            v := PushVertex(draw_list, left + n);
            v.color &= 0xffffff00;

            n = Vec2f.{0, ifx bottom then blur_size + right_radius else -blur_size - right_radius};
            if right_radius <= 0 {
                n.x = blur_size + right_radius;
            }
            v = PushVertex(draw_list, right + n);
            v.color &= 0xffffff00;
        }

        return num_segments;
    }

    first_top_vertex := GetCurrentIndex(draw_list);
    num_top_segments := PushCornerVertices(draw_list, top_left, top_right, inner_radiuses.x, inner_radiuses.y, bottom=false);

    last_top_left_outer_vertex := cast(u32, first_top_vertex + num_top_segments * 4);
    last_top_left_inner_vertex := last_top_left_outer_vertex + 1;
    last_top_right_inner_vertex := last_top_left_inner_vertex + 1;
    last_top_right_outer_vertex := last_top_right_inner_vertex + 1;
    top_margin_left := last_top_right_outer_vertex + 1;
    top_margin_right := top_margin_left + 1;

    if num_top_segments > 0 {
        indices := PushIndices(draw_list, cast(u32, num_top_segments) * 18 + 6);
        for i: 0..cast(u32, num_top_segments - 1) {
            outer_left := first_top_vertex + i * 4;
            inner_left := outer_left + 1;
            inner_right := inner_left + 1;
            outer_right := inner_right + 1;

            indices[0] = outer_left;
            indices[1] = outer_left + 4;
            indices[2] = inner_left;

            indices[3] = inner_left;
            indices[4] = outer_left + 4;
            indices[5] = inner_left + 4;

            indices[6] = inner_left;
            indices[7] = inner_left + 4;
            indices[8] = inner_right;

            indices[9] = inner_right;
            indices[10] = inner_left + 4;
            indices[11] = inner_right + 4;

            indices[12] = inner_right;
            indices[13] = inner_right + 4;
            indices[14] = outer_right;

            indices[15] = outer_right;
            indices[16] = inner_right + 4;
            indices[17] = outer_right + 4;

            indices.data += 18;
            indices.count -= 18;
        }

        // Top margin
        indices[0] = top_margin_left;
        indices[1] = first_top_vertex + 1;
        indices[2] = top_margin_right;

        indices[3] = top_margin_right;
        indices[4] = first_top_vertex + 1;
        indices[5] = first_top_vertex + 2;
    } else {
        // Top margin
        PushIndex(draw_list, first_top_vertex);
        PushIndex(draw_list, first_top_vertex + 3);
        PushIndex(draw_list, first_top_vertex + 1);

        PushIndex(draw_list, first_top_vertex + 1);
        PushIndex(draw_list, first_top_vertex + 3);
        PushIndex(draw_list, first_top_vertex + 2);
    }

    first_bottom_vertex := GetCurrentIndex(draw_list);
    num_bottom_segments := PushCornerVertices(draw_list, bottom_left, bottom_right, inner_radiuses.z, inner_radiuses.w, bottom=true);

    first_bottom_left_outer_vertex := cast(u32, first_bottom_vertex);
    first_bottom_left_inner_vertex := first_bottom_left_outer_vertex + 1;
    first_bottom_right_inner_vertex := first_bottom_left_inner_vertex + 1;
    first_bottom_right_outer_vertex := first_bottom_right_inner_vertex + 1;
    last_bottom_left_inner_vertex := cast(u32, first_bottom_vertex + num_bottom_segments * 4) + 1;
    last_bottom_right_inner_vertex := cast(u32, first_bottom_vertex + num_bottom_segments * 4) + 2;
    bottom_margin_left := last_bottom_right_inner_vertex + 2;
    bottom_margin_right := bottom_margin_left + 1;

    indices := PushIndices(draw_list, 18);

    indices[0] = last_top_left_outer_vertex;
    indices[1] = first_bottom_left_outer_vertex;
    indices[2] = last_top_left_inner_vertex;

    indices[3] = last_top_left_inner_vertex;
    indices[4] = first_bottom_left_outer_vertex;
    indices[5] = first_bottom_left_inner_vertex;

    indices[6] = last_top_left_inner_vertex;
    indices[7] = first_bottom_left_inner_vertex;
    indices[8] = last_top_right_inner_vertex;

    indices[9] = last_top_right_inner_vertex;
    indices[10] = first_bottom_left_inner_vertex;
    indices[11] = first_bottom_right_inner_vertex;

    indices[12] = last_top_right_inner_vertex;
    indices[13] = first_bottom_right_inner_vertex;
    indices[14] = last_top_right_outer_vertex;

    indices[15] = last_top_right_outer_vertex;
    indices[16] = first_bottom_right_inner_vertex;
    indices[17] = first_bottom_right_outer_vertex;

    if num_bottom_segments > 0 {
        indices := PushIndices(draw_list, cast(u32, num_bottom_segments) * 18 + 6);
        for i: 0..cast(u32, num_bottom_segments - 1) {
            outer_left := first_bottom_vertex + i * 4;
            inner_left := outer_left + 1;
            inner_right := inner_left + 1;
            outer_right := inner_right + 1;

            indices[0] = outer_left;
            indices[1] = outer_left + 4;
            indices[2] = inner_left;

            indices[3] = inner_left;
            indices[4] = outer_left + 4;
            indices[5] = inner_left + 4;

            indices[6] = inner_left;
            indices[7] = inner_left + 4;
            indices[8] = inner_right;

            indices[9] = inner_right;
            indices[10] = inner_left + 4;
            indices[11] = inner_right + 4;

            indices[12] = inner_right;
            indices[13] = inner_right + 4;
            indices[14] = outer_right;

            indices[15] = outer_right;
            indices[16] = inner_right + 4;
            indices[17] = outer_right + 4;

            indices.data += 18;
            indices.count -= 18;
        }

        // Bottom margin
        indices[0] = last_bottom_left_inner_vertex;
        indices[1] = bottom_margin_left;
        indices[2] = last_bottom_right_inner_vertex;

        indices[3] = last_bottom_right_inner_vertex;
        indices[4] = bottom_margin_left;
        indices[5] = bottom_margin_right;
    } else {
        // Bottom margin
        PushIndex(draw_list, first_bottom_vertex);
        PushIndex(draw_list, first_bottom_vertex + 3);
        PushIndex(draw_list, first_bottom_vertex + 1);

        PushIndex(draw_list, first_bottom_vertex + 1);
        PushIndex(draw_list, first_bottom_vertex + 3);
        PushIndex(draw_list, first_bottom_vertex + 2);
    }
} @Profile

RectEdges :: enum_flags u8 {
    Left;
    Right;
    Top;
    Bottom;

    All :: Left | Right | Top | Bottom;
}

/**
 * @brief Draw a rounded rectangle outline with optional blurring.
 */
DrawRectOutline :: inline (
    draw_list: *DrawList,
    bounds: Vec4f,
    color: RGBA8,
    thickness: float,
    corner_radiuses: Vec4f = .{0,0,0,0},
    uv_bounds: Vec4f = .{0,0,0,0},
    blur_size := 0.0,
    blur_sides := LineSides.All,
    edges := RectEdges.All
) {
    DrawRectOutline(draw_list, bounds, color, color, color, color, thickness, corner_radiuses, uv_bounds, blur_size, blur_sides, edges);
}

/**
 * @brief Draw a rounded rectangle outline with optional blurring and colors for each corner.
 */
DrawRectOutline :: inline (
    draw_list: *DrawList,
    bounds: Vec4f,
    colors: BoxColors,
    thickness: float,
    corner_radiuses: Vec4f = .{0,0,0,0},
    uv_bounds: Vec4f = .{0,0,0,0},
    blur_size := 0.0,
    blur_sides := LineSides.All,
    edges := RectEdges.All
) {
    DrawRectOutline(draw_list, bounds, colors.top_left, colors.top_right, colors.bottom_left, colors.bottom_right, thickness, corner_radiuses, uv_bounds, blur_size, blur_sides, edges);
}

/**
 * @brief Draw a rounded rectangle outline with optional blurring and colors for each corner.
 */
DrawRectOutline :: (
    draw_list: *DrawList,
    bounds: Vec4f,
    color_top_left: RGBA8,
    color_top_right: RGBA8,
    color_bottom_left: RGBA8,
    color_bottom_right: RGBA8,
    thickness: float,
    corner_radiuses: Vec4f = .{0,0,0,0},
    uv_bounds: Vec4f = .{0,0,0,0},
    blur_size := 0.0,
    blur_sides := LineSides.All,
    edges := RectEdges.All
) {
    // We don't use path + DrawPolygonLine here because this produces geometry
    // that can overlap when a corner radius is smaller than the thickness

    PushVertex :: (draw_list: *DrawList, position: Vec2f, scope := #scope_caller) -> *Vertex #expand {
        tx := InverseLerp(scope.bounds.x, scope.bounds.z, position.x);
        ty := InverseLerp(scope.bounds.y, scope.bounds.w, position.y);
        tx = clamp(tx, 0, 1);
        ty = clamp(ty, 0, 1);

        v := PushVertex(draw_list);
        v.position = position;

        a := MixColors(scope.color_top_left, scope.color_top_right, tx);
        b := MixColors(scope.color_bottom_left, scope.color_bottom_right, tx);

        v.color = MixColors(a, b, ty);
        v.tex_coords = .{lerp(uv_bounds.x, uv_bounds.z, tx), lerp(uv_bounds.y, uv_bounds.w, ty)};

        return v;
    }

    if IsClipped(draw_list, bounds) {
        return;
    }

    if edges == 0 {
        return;
    }

    if blur_size <= 0 {
        blur_sides = 0;
        blur_size = 0;
    }

    if (thickness <= 0 && blur_sides == 0) {
        return;
    }

    if (color_top_left & 0xff) == 0
    && (color_top_right & 0xff) == 0
    && (color_bottom_left & 0xff) == 0
    && (color_bottom_right & 0xff) == 0 {
        return;
    }

    has_left   := (edges & .Left)   != 0;
    has_right  := (edges & .Right)  != 0;
    has_top    := (edges & .Top)    != 0;
    has_bottom := (edges & .Bottom) != 0;

    aa := context.omg.anti_alias_margin;

    outer_blur := ifx blur_sides & .Exterior then max(blur_size, aa) else aa;
    inner_blur := ifx blur_sides & .Interior then max(blur_size, aa) else aa;

    // Length of the fade-out that is added where an edge is cut
    cut_blur := max(outer_blur, inner_blur);

    // @Todo: do not emit triangles for the middle part when the thickness is smaller than the anti-alias margins
    thickness = max(thickness - (aa + aa) * 0.5 , 0);

    half_size := (bounds.zw - bounds.xy) * 0.5;

    max_radius := min(half_size.x, half_size.y);
    outer_radiuses := Vec4f.{
        max(min(corner_radiuses.x, max_radius), 0),
        max(min(corner_radiuses.y, max_radius), 0),
        max(min(corner_radiuses.z, max_radius), 0),
        max(min(corner_radiuses.w, max_radius), 0),
    };

    top_left := bounds.xy + Vec2f.{aa * 0.5, aa * 0.5};
    top_right := Vec2f.{bounds.z, bounds.y} + Vec2f.{-aa * 0.5, aa * 0.5};
    bottom_left := Vec2f.{bounds.x, bounds.w} + Vec2f.{aa * 0.5, -aa * 0.5};
    bottom_right := bounds.zw + Vec2f.{-aa * 0.5, -aa * 0.5};

    PushCornerVertices :: (
        draw_list: *DrawList,
        position: Vec2f, outer_radius: float,
        $start_angle: float,
        cut_first: bool, cut_last: bool,
        scope := #scope_caller
    ) -> num_outer_segments: u32, num_inner_segments: u32, num_inner_blur_segments: u32, cap_start_index: u32 #expand {
        if cut_first && cut_last {
            return 0, 0, 0, 0;
        }

        has_cut := cut_first || cut_last;

        diagonal :: #run SampleCosSinTable(-(start_angle + PI * 0.25));
        first_direction :: #run SampleCosSinTable(-start_angle);

        // Is the edge that touches the first sample horizontal or vertical?
        first_is_horizontal := abs(first_direction.y) > 0.5;

        if outer_radius <= 0 {
            if has_cut {
                // No rounding: end the remaining edge with a straight cut instead of a diagonal.
                // The remaining edge is the one on the side that is not cut.
                remaining_is_horizontal := ifx cut_first then !first_is_horizontal else first_is_horizontal;

                s := sign(diagonal);

                normal := ifx remaining_is_horizontal then Vec2f.{0, s.y} else Vec2f.{s.x, 0};
                cut_direction := ifx remaining_is_horizontal then Vec2f.{s.x, 0} else Vec2f.{0, s.y};
                cap_offset := cut_direction * scope.cut_blur;

                if scope.outer_blur > 0 {
                    v := PushVertex(draw_list, position + scope.outer_blur * normal);
                    v.color &= 0xffffff00;
                }

                PushVertex(draw_list, position);
                PushVertex(draw_list, position - scope.thickness * normal);

                if scope.inner_blur > 0 {
                    v := PushVertex(draw_list, position - (scope.thickness + scope.inner_blur) * normal);
                    v.color &= 0xffffff00;
                }

                zero_cap_start := GetCurrentIndex(draw_list);

                if scope.outer_blur > 0 {
                    v := PushVertex(draw_list, position + scope.outer_blur * normal + cap_offset);
                    v.color &= 0xffffff00;
                }

                {
                    v := PushVertex(draw_list, position + cap_offset);
                    v.color &= 0xffffff00;
                }

                {
                    v := PushVertex(draw_list, position - scope.thickness * normal + cap_offset);
                    v.color &= 0xffffff00;
                }

                if scope.inner_blur > 0 {
                    v := PushVertex(draw_list, position - (scope.thickness + scope.inner_blur) * normal + cap_offset);
                    v.color &= 0xffffff00;
                }

                return 0, 0, 0, zero_cap_start;
            }

            if scope.outer_blur > 0 {
                v := PushVertex(draw_list, position + scope.outer_blur * sign(diagonal));
                v.color &= 0xffffff00;
            }

            PushVertex(draw_list, position);
            PushVertex(draw_list, position - scope.thickness * sign(diagonal));

            if scope.inner_blur > 0 {
                v := PushVertex(draw_list, position - (scope.thickness + scope.inner_blur) * sign(diagonal));
                v.color &= 0xffffff00;
            }

            return 0, 0, 0, 0;
        }

        center := position - .{sign(diagonal.x) * outer_radius, sign(diagonal.y) * outer_radius};
        inner_radius := outer_radius - scope.thickness;

        // A cut corner only draws half of the arc
        num_full_segments: u32 = xx GetNumSegmentsForCircle(outer_radius + scope.outer_blur, 0.25);
        num_segments := ifx has_cut then max((num_full_segments + 1) / 2, 1) else num_full_segments;

        t_begin := ifx cut_first then 0.5 else 0.0;
        t_end   := ifx cut_last  then 0.5 else 1.0;

        num_inner_segments: u32 = xx ifx inner_radius > 0 then num_segments else 0;
        num_inner_blur_segments: u32 = xx ifx scope.thickness + scope.inner_blur < outer_radius then num_segments else 0;

        // Index of the sample that lies on the cut
        cut_sample: u32 = ifx cut_first then cast(u32, 0) else num_segments;
        cut_p := Vec2f.{0, 0};

        for i: 0..num_segments {
            t := t_begin + (t_end - t_begin) * (i / cast(float, num_segments));
            angle := start_angle + t * PI * 0.5;
            p := SampleCosSinTable(-angle);

            if has_cut && i == cut_sample {
                cut_p = p;
            }

            if scope.outer_blur > 0 {
                v := PushVertex(draw_list, center + (outer_radius + scope.outer_blur) * p);
                v.color &= 0xffffff00;
            }

            PushVertex(draw_list, center + outer_radius * p);

            if num_inner_segments > 0 {
                PushVertex(draw_list, center + inner_radius * p);
            }

            if num_inner_blur_segments > 0 {
                v := PushVertex(draw_list, center + (inner_radius - scope.inner_blur) * p);
                v.color &= 0xffffff00;
            }
        }

        if num_inner_segments == 0 {
            PushVertex(draw_list, position - scope.thickness * sign(diagonal));
        }

        if scope.inner_blur > 0 && num_inner_blur_segments == 0 {
            v := PushVertex(draw_list, position - (scope.thickness + scope.inner_blur) * sign(diagonal));
            v.color &= 0xffffff00;
        }

        arc_cap_start: u32 = 0;

        if has_cut {
            arc_cap_start = GetCurrentIndex(draw_list);

            tangent := Vec2f.{cut_p.y, -cut_p.x};
            cap_offset := ifx cut_first then -scope.cut_blur * tangent else scope.cut_blur * tangent;

            if scope.outer_blur > 0 {
                v := PushVertex(draw_list, center + (outer_radius + scope.outer_blur) * cut_p + cap_offset);
                v.color &= 0xffffff00;
            }

            {
                v := PushVertex(draw_list, center + outer_radius * cut_p + cap_offset);
                v.color &= 0xffffff00;
            }

            {
                inner_position := ifx num_inner_segments > 0
                    then center + inner_radius * cut_p
                    else position - scope.thickness * sign(diagonal);

                v := PushVertex(draw_list, inner_position + cap_offset);
                v.color &= 0xffffff00;
            }

            if scope.inner_blur > 0 {
                inner_blur_position := ifx num_inner_blur_segments > 0
                    then center + (inner_radius - scope.inner_blur) * cut_p
                    else position - (scope.thickness + scope.inner_blur) * sign(diagonal);

                v := PushVertex(draw_list, inner_blur_position + cap_offset);
                v.color &= 0xffffff00;
            }
        }

        return num_segments, num_inner_segments, num_inner_blur_segments, arc_cap_start;
    }

    tl_cut_first := !has_top;
    tl_cut_last  := !has_left;
    tl_start_index := GetCurrentIndex(draw_list);
    tl_outer_segments, tl_inner_segments, tl_inner_blur_segments, tl_cap_start
        := PushCornerVertices(draw_list, top_left, outer_radiuses.x, PI * 0.5, tl_cut_first, tl_cut_last);

    tr_cut_first := !has_right;
    tr_cut_last  := !has_top;
    tr_start_index := GetCurrentIndex(draw_list);
    tr_outer_segments, tr_inner_segments, tr_inner_blur_segments, tr_cap_start
        := PushCornerVertices(draw_list, top_right, outer_radiuses.y, 0, tr_cut_first, tr_cut_last);

    bl_cut_first := !has_left;
    bl_cut_last  := !has_bottom;
    bl_start_index := GetCurrentIndex(draw_list);
    bl_outer_segments, bl_inner_segments, bl_inner_blur_segments, bl_cap_start
        := PushCornerVertices(draw_list, bottom_left, outer_radiuses.z, PI, bl_cut_first, bl_cut_last);

    br_cut_first := !has_bottom;
    br_cut_last  := !has_right;
    br_start_index := GetCurrentIndex(draw_list);
    br_outer_segments, br_inner_segments, br_inner_blur_segments, br_cap_start
        := PushCornerVertices(draw_list, bottom_right, outer_radiuses.w, PI * 1.5, br_cut_first, br_cut_last);

    CornerIndices :: struct {
        first_outer: u32;
        first_inner: u32;
        last_outer: u32;
        last_inner: u32;

        first_outer_blur: u32;
        first_inner_blur: u32;
        last_outer_blur: u32;
        last_inner_blur: u32;
    }

    PushCornerIndices :: (
        draw_list: *DrawList,
        start_index: u32,
        num_outer_segments: u32, num_inner_segments: u32, num_inner_blur_segments: u32,
        cut_first: bool, cut_last: bool,
        scope := #scope_caller
    ) -> CornerIndices #expand {
        // Corner is not drawn
        if cut_first && cut_last {
            return .{};
        }

        using result: CornerIndices = ---;

        if num_outer_segments == 0 {
            first_outer_blur = start_index;
            first_outer = ifx scope.outer_blur > 0 then first_outer_blur + 1 else first_outer_blur;
            first_inner = first_outer + 1;
            first_inner_blur = ifx scope.inner_blur > 0 then first_inner + 1 else first_inner;

            last_outer_blur = first_outer_blur;
            last_outer = first_outer;
            last_inner = first_inner;
            last_inner_blur = first_inner_blur;

            return result;
        }

        num_vertices_per_segment: u32 = xx ifx scope.outer_blur > 0 then 2 else 1;
        if num_inner_segments > 0 {
            num_vertices_per_segment += 1;
        }
        if num_inner_blur_segments > 0 {
            num_vertices_per_segment += 1;
        }

        first_outer_blur = start_index;
        first_outer = ifx scope.outer_blur > 0 then first_outer_blur + 1 else first_outer_blur;
        last_outer_blur = first_outer_blur + num_outer_segments * num_vertices_per_segment;
        last_outer = ifx scope.outer_blur > 0 then last_outer_blur + 1 else last_outer_blur;

        first_inner = ifx num_inner_segments > 0 then first_outer + 1 else last_outer + 1;
        first_inner_blur = ifx num_inner_blur_segments > 0 then first_outer + 2 else ifx scope.inner_blur > 0 then last_outer + 2 else last_outer + 1;
        last_inner = last_outer + 1;
        last_inner_blur = ifx scope.inner_blur > 0 then last_inner + 1 else last_inner;

        for i: 0..num_outer_segments - 1 {
            offset := i * num_vertices_per_segment;

            if scope.outer_blur > 0 {
                PushIndex(draw_list, first_outer_blur + offset);
                PushIndex(draw_list, first_outer + offset);
                PushIndex(draw_list, first_outer_blur + offset + num_vertices_per_segment);

                PushIndex(draw_list, first_outer_blur + offset + num_vertices_per_segment);
                PushIndex(draw_list, first_outer + offset);
                PushIndex(draw_list, first_outer + offset + num_vertices_per_segment);
            }

            if num_inner_segments > 0 {
                PushIndex(draw_list, first_outer + offset);
                PushIndex(draw_list, first_inner + offset);
                PushIndex(draw_list, first_outer + offset + num_vertices_per_segment);

                PushIndex(draw_list, first_outer + offset + num_vertices_per_segment);
                PushIndex(draw_list, first_inner + offset);
                PushIndex(draw_list, first_inner + offset + num_vertices_per_segment);

                if scope.inner_blur > 0 {
                    if num_inner_blur_segments > 0 {
                        PushIndex(draw_list, first_inner + offset);
                        PushIndex(draw_list, first_inner_blur + offset);
                        PushIndex(draw_list, first_inner + offset + num_vertices_per_segment);

                        PushIndex(draw_list, first_inner + offset + num_vertices_per_segment);
                        PushIndex(draw_list, first_inner_blur + offset);
                        PushIndex(draw_list, first_inner_blur + offset + num_vertices_per_segment);
                    } else {
                        PushIndex(draw_list, first_inner + offset);
                        PushIndex(draw_list, first_inner_blur);
                        PushIndex(draw_list, first_inner + offset + num_vertices_per_segment);
                    }
                }
            } else {
                PushIndex(draw_list, first_outer + offset);
                PushIndex(draw_list, first_inner);
                PushIndex(draw_list, first_outer + offset + num_vertices_per_segment);
            }
        }

        return result;
    }

    PushCutCapIndices :: (
        draw_list: *DrawList,
        indices: CornerIndices,
        cap_start_index: u32,
        cut_first: bool, cut_last: bool,
        scope := #scope_caller
    ) #expand {
        if cut_first == cut_last {
            return;
        }

        profile: [4]u32;
        count := 0;

        if cut_first {
            if scope.outer_blur > 0 {
                profile[count] = indices.first_outer_blur;
                count += 1;
            }

            profile[count] = indices.first_outer;
            count += 1;

            profile[count] = indices.first_inner;
            count += 1;

            if scope.inner_blur > 0 {
                profile[count] = indices.first_inner_blur;
                count += 1;
            }
        } else {
            if scope.outer_blur > 0 {
                profile[count] = indices.last_outer_blur;
                count += 1;
            }

            profile[count] = indices.last_outer;
            count += 1;

            profile[count] = indices.last_inner;
            count += 1;

            if scope.inner_blur > 0 {
                profile[count] = indices.last_inner_blur;
                count += 1;
            }
        }

        for k: 0..count - 2 {
            p0 := profile[k];
            p1 := profile[k + 1];
            c0 := cap_start_index + cast(u32, k);
            c1 := c0 + 1;

            // p0 is transparent in the first strip of the exterior blur, p1 in the last strip of the
            // interior blur. The diagonal must start at the opaque one. For strips where both
            // are opaque, either diagonal works.
            p1_is_blur := scope.inner_blur > 0 && k == count - 2;

            if cut_first {
                // The cap lies in front of the cross section
                if p1_is_blur {
                    // Diagonal p0 - c1
                    PushIndex(draw_list, p0);
                    PushIndex(draw_list, c0);
                    PushIndex(draw_list, c1);

                    PushIndex(draw_list, p0);
                    PushIndex(draw_list, c1);
                    PushIndex(draw_list, p1);
                } else {
                    // Diagonal c0 - p1
                    PushIndex(draw_list, p0);
                    PushIndex(draw_list, c0);
                    PushIndex(draw_list, p1);

                    PushIndex(draw_list, p1);
                    PushIndex(draw_list, c0);
                    PushIndex(draw_list, c1);
                }
            } else {
                // The cap lies behind the cross section
                if p1_is_blur {
                    // Diagonal p0 - c1
                    PushIndex(draw_list, c0);
                    PushIndex(draw_list, p0);
                    PushIndex(draw_list, c1);

                    PushIndex(draw_list, c1);
                    PushIndex(draw_list, p0);
                    PushIndex(draw_list, p1);
                } else {
                    // Diagonal c0 - p1
                    PushIndex(draw_list, c0);
                    PushIndex(draw_list, p0);
                    PushIndex(draw_list, p1);

                    PushIndex(draw_list, c0);
                    PushIndex(draw_list, p1);
                    PushIndex(draw_list, c1);
                }
            }
        }
    }

    PushEdgeIndices :: (draw_list: *DrawList, a: CornerIndices, b: CornerIndices, scope := #scope_caller) #expand {
        if scope.outer_blur > 0 {
            PushIndex(draw_list, a.first_outer_blur);
            PushIndex(draw_list, b.last_outer_blur);
            PushIndex(draw_list, a.first_outer);

            PushIndex(draw_list, a.first_outer);
            PushIndex(draw_list, b.last_outer_blur);
            PushIndex(draw_list, b.last_outer);
        }

        PushIndex(draw_list, a.first_outer);
        PushIndex(draw_list, b.last_outer);
        PushIndex(draw_list, a.first_inner);

        PushIndex(draw_list, a.first_inner);
        PushIndex(draw_list, b.last_outer);
        PushIndex(draw_list, b.last_inner);

        if scope.inner_blur > 0 {
            PushIndex(draw_list, a.first_inner);
            PushIndex(draw_list, b.last_inner);
            PushIndex(draw_list, a.first_inner_blur);

            PushIndex(draw_list, a.first_inner_blur);
            PushIndex(draw_list, b.last_inner);
            PushIndex(draw_list, b.last_inner_blur);
        }
    }

    tl_indices := PushCornerIndices(draw_list, tl_start_index, tl_outer_segments, tl_inner_segments, tl_inner_blur_segments, tl_cut_first, tl_cut_last);
    PushCutCapIndices(draw_list, tl_indices, tl_cap_start, tl_cut_first, tl_cut_last);

    tr_indices := PushCornerIndices(draw_list, tr_start_index, tr_outer_segments, tr_inner_segments, tr_inner_blur_segments, tr_cut_first, tr_cut_last);
    PushCutCapIndices(draw_list, tr_indices, tr_cap_start, tr_cut_first, tr_cut_last);

    bl_indices := PushCornerIndices(draw_list, bl_start_index, bl_outer_segments, bl_inner_segments, bl_inner_blur_segments, bl_cut_first, bl_cut_last);
    PushCutCapIndices(draw_list, bl_indices, bl_cap_start, bl_cut_first, bl_cut_last);

    br_indices := PushCornerIndices(draw_list, br_start_index, br_outer_segments, br_inner_segments, br_inner_blur_segments, br_cut_first, br_cut_last);
    PushCutCapIndices(draw_list, br_indices, br_cap_start, br_cut_first, br_cut_last);

    // Top edge
    if has_top && bounds.z - bounds.x > outer_radiuses.x + outer_radiuses.y {
        PushEdgeIndices(draw_list, tl_indices, tr_indices);
    }

    // Right edge
    if has_right && bounds.w - bounds.y > outer_radiuses.y + outer_radiuses.w {
        PushEdgeIndices(draw_list, tr_indices, br_indices);
    }

    // Bottom edge
    if has_bottom && bounds.z - bounds.x > outer_radiuses.z + outer_radiuses.w {
        PushEdgeIndices(draw_list, br_indices, bl_indices);
    }

    // Left edge
    if has_left && bounds.w - bounds.y > outer_radiuses.x + outer_radiuses.z {
        PushEdgeIndices(draw_list, bl_indices, tl_indices);
    }
} @Profile

/**
 * @brief Properties of a box drawing (i.e. rounded rectangle with drop shadow, border and inner shadow).
 */
BoxDrawing :: struct {
    bounds: Vec4f;
    uv_bounds: Vec4f;
    corner_radiuses: Vec4f;
    fill_colors: BoxColors;
    border_colors: BoxColors;
    border_size: float;
    border_inset: float;
    border_edges := RectEdges.All;
    outer_shadow_color: RGBA8;
    outer_shadow_offset: Vec2f;
    outer_shadow_size: float;
    inner_shadow_color: RGBA8;
    inner_shadow_size: float;
    background_blur_size: float;
    clip_box_index: s32;
}

/**
 * @brief Convenient function to draw a box (i.e. rounded rectangle with drop shadow, border and inner shadow).
 */
DrawBox :: inline (draw_list: *DrawList, box: BoxDrawing, texture: TextureHandle = 0) {
    // Outer shadow
    DrawRect(
        draw_list,
        MoveRect(box.bounds, box.outer_shadow_offset),
        box.outer_shadow_color,
        box.corner_radiuses,
        box.uv_bounds,
        box.outer_shadow_size,
    );

    // Background blur
    if box.background_blur_size > 0 {
        BlurRenderTarget(draw_list, box.background_blur_size, box.bounds, box.corner_radiuses);
    }

    // Fill
    prev_texture := SetTexture(draw_list, texture);

    DrawRect(
        draw_list,
        box.bounds,
        box.fill_colors,
        box.corner_radiuses,
        box.uv_bounds
    );

    SetTexture(draw_list, prev_texture);

    // Inner shadow
    DrawRectOutline(
        draw_list,
        box.bounds,
        box.inner_shadow_color,
        0,
        box.corner_radiuses,
        box.uv_bounds,
        box.inner_shadow_size,
        .Interior,
    );

    // Border
    border_radiuses: Vec4f = .{
        box.corner_radiuses.x - box.border_inset,
        box.corner_radiuses.y - box.border_inset,
        box.corner_radiuses.z - box.border_inset,
        box.corner_radiuses.w - box.border_inset,
    };
    DrawRectOutline(
        draw_list,
        InflateRect(box.bounds, -box.border_inset),
        box.border_colors,
        box.border_size,
        border_radiuses,
        box.uv_bounds,
        edges=box.border_edges
    );
} @Profile

/**
 * @brief Draw a filled circle with optional blurring.
 */
DrawCircle :: (
    draw_list: *DrawList,
    center: Vec2f,
    radius: float,
    color: RGBA8,
    blur_size := 0.0,
) {
    if IsClipped(draw_list, Vec4f.{center.x - radius, center.y - radius, center.x + radius, center.y + radius}) {
        return;
    }

    if (color & 0xff) == 0 {
        return;
    }

    PathPushArc(*draw_list.path, center, radius, 0, 2 * PI);
    DrawConvexPolygon(draw_list, draw_list.path, color, blur_size);
    array_reset_keeping_memory(*draw_list.path);
} @Profile

/**
 * @brief Draw a circle outline with optional blurring.
 */
DrawCircleOutline :: (
    draw_list: *DrawList,
    center: Vec2f,
    radius: float,
    color: RGBA8,
    thickness: float,
    blur_size := 0.0,
    blur_sides := LineSides.All
) {
    if IsClipped(draw_list, Vec4f.{center.x - radius, center.y - radius, center.x + radius, center.y + radius}) {
        return;
    }

    if (color & 0xff) == 0 {
        return;
    }

    PathPushArc(*draw_list.path, center, radius, 0, 2 * PI);
    DrawPolygonLine(draw_list, draw_list.path, true, thickness, color, blur_size, blur_sides);
    array_reset_keeping_memory(*draw_list.path);
} @Profile

/**
 * @brief Draw a line with optional blurring.
 */
DrawLine :: inline (
    draw_list: *DrawList,
    start: Vec2f,
    end: Vec2f,
    thickness: float,
    color: RGBA8,
    blur_size := 0.0
) {
    DrawLine(draw_list, start, end, thickness, color, color, blur_size);
}

/**
 * @brief Draw a line with optional blurring.
 */
DrawLine :: (
    draw_list: *DrawList,
    start: Vec2f,
    end: Vec2f,
    thickness: float,
    start_color: RGBA8,
    end_color: RGBA8,
    blur_size := 0.0
) {
    if (start_color & 0xff) == 0 && (end_color & 0xff) == 0 {
        return;
    }

    dir := end - start;
    length := normalize(*dir);
    normal := Vec2f.{dir.y, -dir.x};

    array_add(*draw_list.path, .{start, normal});
    array_add(*draw_list.path, .{end, normal});

    get_color_data: struct {
        start: RGBA8;
        end: RGBA8;
    } = .{start_color, end_color};

    GetColor :: (index: int, data: *void) -> RGBA8 {
        using _ := cast(*type_of(get_color_data), data);
        return ifx index == 0 then start else end;
    }

    DrawPolygonLine(draw_list, draw_list.path, false, thickness, GetColor, *get_color_data, blur_size);
    array_reset_keeping_memory(*draw_list.path);
} @Profile

/**
 * @brief Draw a rectangle textured via signed distance fields using the active texture.
 */
DrawSDFGlyph :: (
    draw_list: *DrawList,
    bounds: Vec4f,
    color: RGBA8,
    uv_bounds: Vec4f,
    sdf_range: float,
    blur_amount := 0.0
) {
    DrawSDFGlyph(draw_list, bounds, color, color, color, color, uv_bounds, sdf_range, blur_amount);
}

/**
 * @brief Draw a rectangle textured via signed distance fields using the active texture.
 */
DrawSDFGlyph :: (
    draw_list: *DrawList,
    bounds: Vec4f,
    color_top_left: RGBA8,
    color_top_right: RGBA8,
    color_bottom_left: RGBA8,
    color_bottom_right: RGBA8,
    uv_bounds: Vec4f,
    sdf_range: float,
    blur_amount := 0.0
) {
    if IsClipped(draw_list, bounds) {
        return;
    }

    if (color_top_left & 0xff) == 0
    && (color_top_right & 0xff) == 0
    && (color_bottom_left & 0xff) == 0
    && (color_bottom_right & 0xff) == 0 {
        return;
    }

    first := GetCurrentIndex(draw_list);

    ReserveVertices(draw_list, 4);
    p0 := PushVertex(draw_list);
    p1 := PushVertex(draw_list);
    p2 := PushVertex(draw_list);
    p3 := PushVertex(draw_list);

    p0.position = bounds.xy;
    p0.tex_coords = uv_bounds.xy;
    p0.color = color_top_left;
    p0.sdf_texture_blur = 1 + blur_amount;
    p0.sdf_texture_range = sdf_range;

    p1.position = .{bounds.z, bounds.y};
    p1.tex_coords = .{uv_bounds.z, uv_bounds.y};
    p1.color = color_top_right;
    p1.sdf_texture_blur = 1 + blur_amount;
    p1.sdf_texture_range = sdf_range;

    p2.position = .{bounds.x, bounds.w};
    p2.tex_coords = .{uv_bounds.x, uv_bounds.w};
    p2.color = color_bottom_left;
    p2.sdf_texture_blur = 1 + blur_amount;
    p2.sdf_texture_range = sdf_range;

    p3.position = bounds.zw;
    p3.tex_coords = uv_bounds.zw;
    p3.color = color_bottom_right;
    p3.sdf_texture_blur = 1 + blur_amount;
    p3.sdf_texture_range = sdf_range;

    PushIndex(draw_list, first);
    PushIndex(draw_list, first + 1);
    PushIndex(draw_list, first + 2);

    PushIndex(draw_list, first + 2);
    PushIndex(draw_list, first + 1);
    PushIndex(draw_list, first + 3);
}

TextEffects :: enum_flags u8 {
    Underline;
    Strikethrough;
}

/**
 * @brief Draw unbounded text with certain effects.
 */
DrawText :: inline (
    draw_list: *DrawList,
    font: *Font,
    position: Vec2f,
    size: float,
    text: string,
    color: RGBA8,
    effects: TextEffects = 0,
    blur_amount := 0.0
) {
    DrawWrappedText(
        draw_list,
        font,
        position,
        size,
        text,
        .{FLOAT32_INFINITY, FLOAT32_INFINITY},
        color,
        effects,
        blur_amount
    );
}

/**
 * @brief Draw wrapped text with certain effects.
 */
DrawWrappedText :: (
    draw_list: *DrawList,
    font: *Font,
    position: Vec2f,
    size: float,
    text: string,
    bounds: Vec2f,
    color: RGBA8,
    effects: TextEffects = 0,
    blur_amount := 0.0,
    justify := false
) {
    if !font || (color & 0xff) == 0 {
        return;
    }

    SetTexture(draw_list, font.texture, has_white_px=true);

    sdf_range := font.sdf_range * size;

    iter: TextGlyphIterator;
    iter.font = font;
    iter.font_size = size;
    iter.text = text;
    iter.bounds = bounds;
    iter.justify = justify;
    for :WordWrap iter {
        glyph_position := position + iter.pen + it.hori_bearing * iter.font_size;
        glyph_position += it.size * iter.font_size * 0.5;

        bounds := Vec4f.{
            xy=glyph_position - it.texture_size * iter.font_size * 0.5,
            zw=glyph_position + it.texture_size * iter.font_size * 0.5,
        };

        DrawSDFGlyph(draw_list, bounds, color, color, color, color, it.uv_rect, sdf_range, blur_amount);
    }

    if effects {
        ResetPen(*iter);

        line_thickness := max(Round(font.desired_underline_thickness * size), 1);
        underline_position := font.desired_underline_position * size;
        strikethrough_position := font.ascent * 0.35 * size;

        for :WordWrappedLines iter {
            if effects & .Underline {
                start := it.line_pen_start + position;
                start.y += underline_position;
                start.y = Round(start.y) + line_thickness * 0.5;

                end := it.line_pen_end + position;
                end.y += underline_position;
                end.y = Round(end.y) + line_thickness * 0.5;

                DrawLine(draw_list, start, end, line_thickness, color, color);
            }

            if effects & .Strikethrough {
                start := it.line_pen_start + position;
                start.y -= strikethrough_position;
                start.y = Round(start.y) - line_thickness * 0.5;

                end := it.line_pen_end + position;
                end.y -= strikethrough_position;
                end.y = Round(end.y) - line_thickness * 0.5;

                DrawLine(draw_list, start, end, line_thickness, color, color);
            }
        }
    }
} @Profile

/**
 * @brief Default Node draw function.
 *
 * @returns True if the node has been drawn and children should be drawn, false otherwise (e.g. it's clipped).
 */
DrawNodeDefault :: (draw_list: *DrawList, node: *Node) -> bool {
    if IsClipped(draw_list, node.rect) {
        return false;
    }

    DrawBox(draw_list, .{
        bounds=node.rect,
        uv_bounds=node.image_uv_bounds,
        corner_radiuses=node.corner_radiuses,
        fill_colors=node.fill_colors,
        border_colors=node.border_colors,
        border_size=node.border_size,
        border_inset=node.border_inset,
        border_edges=GetBorderEdges(node.styling_flags),
        outer_shadow_color=node.outer_shadow_color,
        outer_shadow_offset=node.outer_shadow_offset,
        outer_shadow_size=node.outer_shadow_size,
        inner_shadow_color=node.inner_shadow_color,
        inner_shadow_size=node.inner_shadow_size,
        background_blur_size=GetBackgroundBlurSize(node),
    }, texture=node.image);

    if node.text {
        if !(node.flags & .NoClip) {
            PushClipBox(draw_list, node.rect, node.corner_radiuses);
        }

        defer if !(node.flags & .NoClip) {
            PopClipBox(draw_list);
        }

        if node.flags & .WrapText {
            DrawWrappedText(draw_list,
                GetFont(node.font_id),
                node.rect.xy,
                xx node.text_size,
                node.text,
                node.size,
                node.text_color,
                GetTextEffects(node.styling_flags),
                justify=(node.flags & .JustifyText) != 0
            );
        } else {
            DrawText(draw_list,
                GetFont(node.font_id),
                node.rect.xy,
                xx node.text_size,
                node.text,
                node.text_color,
                GetTextEffects(node.styling_flags)
            );
        }
    }

    return true;
} @Profile

/**
 * @brief Draw a node hierarchy.
 */
DrawNodes :: (draw_list: *DrawList, node: *Node) {
    draw_children := true;
    if node.draw {
        draw_children = node.draw(draw_list, node);
    }

    if !draw_children {
        return;
    }

    if node.num_children > 0 {
        if !(node.flags & .NoClip) {
            if node.flags & .PadClipBox {
                bounds := node.rect;
                bounds.xy += ToVec2f(node.padding.xy);
                bounds.zw -= ToVec2f(node.padding.zw);
                PushClipBox(*node.window.draw_list, bounds, node.corner_radiuses);
            } else {
                PushClipBox(*node.window.draw_list, node.rect, node.corner_radiuses);
            }
        }

        for :Children node {
            DrawNodes(draw_list, it);
        }

        if !(node.flags & .NoClip) {
            PopClipBox(*node.window.draw_list);
        }
    }
} @Profile

/**
 * @brief Draw a checkerboard pattern in a rectangle area.
 */
DrawCheckerboard :: (draw_list: *DrawList, rect: Vec4f, checker_size: float, white: RGBA8, black: RGBA8) {
    if (white & 0xff) == 0 && (black & 0xff) == 0 {
        return;
    }

    if rect.x >= rect.z || rect.y >= rect.w {
        return;
    }

    white_square_x := false;
    px := rect.x;
    while px < rect.z {
        py := rect.y;
        white_square := white_square_x;
        while py < rect.w {
            bounds := Vec4f.{px, py, px + checker_size, py + checker_size};
            DrawRect(draw_list, bounds, ifx white_square then white else black);

            white_square = !white_square;
            py += checker_size;
        }

        white_square_x = !white_square_x;
        px += checker_size;
    }
} @Profile

/**
 * @brief Draw a list of points as a line.
 */
DrawPolygonLine :: inline (
    draw_list: *DrawList,
    points: []PathPoint,
    closed: bool,
    thickness: float,
    color: RGBA8,
    blur_size := 0.0,
    blur_sides := LineSides.All
) {
    if (color & 0xff) == 0 {
        return;
    }

    DrawPolygonLine(
        draw_list,
        points,
        closed,
        thickness,
        (index, data) => cast(*RGBA8, data).*, *color,
        blur_size, blur_sides
    );
}

/**
 * @brief Draw a list of points as a line.
 */
DrawPolygonLine :: (
    draw_list: *DrawList,
    points: []PathPoint,
    closed: bool,
    thickness: float,
    color_start: RGBA8,
    color_end: RGBA8,
    blur_size := 0.0,
    blur_sides := LineSides.All
) {
    if (color_start & 0xff) == 0 && (color_end & 0xff) == 0 {
        return;
    }

    get_color_data: struct {
        points: []PathPoint;
        color_start: RGBA8;
        color_end: RGBA8;
    } = .{points, color_start, color_end};

    GetColor :: (index: int, data: *void) -> RGBA8 {
        using _ := cast(*type_of(get_color_data), data);

        t := index / cast(float, points.count - 1);
        return MixColors(color_start, color_end, t);
    }

    DrawPolygonLine(
        draw_list,
        points,
        closed,
        thickness,
        GetColor, *get_color_data,
        blur_size, blur_sides
    );
}

LineSides :: enum_flags {
    Interior;
    Exterior;

    All :: Interior | Exterior;
}

/**
 * @brief Draw a list of points as a line, with a callback function for the color.
 */
DrawPolygonLine :: (
    draw_list: *DrawList,
    points: []PathPoint,
    closed: bool,
    thickness: float,
    $get_color: #type (index: int, data: *void) -> RGBA8,
    get_color_data: *void,
    blur_size := 0.0,
    blur_sides := LineSides.All
) #no_abc {
    if blur_size <= 0 {
        blur_sides = 0;
    }

    if points.count < 2 || (thickness <= 0 && blur_sides == 0) {
        return;
    }

    aa := context.omg.anti_alias_margin;

    thickness = max(thickness, 1);
    blur_size = max(blur_size, 0);
    has_middle_part := thickness > max(blur_size, aa);

    first := GetCurrentIndex(draw_list);

    num_indices_per_point: u32;
    if has_middle_part {
        num_indices_per_point += 6;
    }
    if aa > 0 || blur_sides & .Exterior {
        num_indices_per_point += 6;
    }
    if aa > 0 || blur_sides & .Interior {
        num_indices_per_point += 6;
    }

    num_indices: u32;
    if closed {
        num_indices = xx points.count * num_indices_per_point;
    } else {
        num_indices = xx (points.count - 1) * num_indices_per_point;
    }

    indices := PushIndices(draw_list, xx num_indices);
    indices_index := 0;

    num_vertices_per_point: u32;
    if has_middle_part {
        num_vertices_per_point += 2;
    } else {
        num_vertices_per_point += 1;
    }
    if aa > 0 || blur_sides & .Exterior {
        num_vertices_per_point += 1;
    }
    if aa > 0 || blur_sides & .Interior {
        num_vertices_per_point += 1;
    }

    num_vertices := cast(u32, points.count) * num_vertices_per_point;
    ReserveVertices(draw_list, num_vertices);

    half_inner_thickness := (thickness - max(blur_size, aa)) * 0.5;

    i0: u32 = xx (points.count - 1);
    i1: u32 = 0;
    i2: u32 = 1;
    while i1 < xx points.count {
        defer {
            i0 = i1;
            i1 += 1;
            i2 = (i2 + 1) % cast(u32, points.count);
        }

        #if #exists(__Tracy) {
            __Tracy.ZoneScoped("Iteration");
        }

        color := inline get_color(i1, get_color_data);
        color_alpha0 := SetAlpha(color, 0);

        p1 := points[i1];

        n: Vec2f = ---;
        if p1.normal != .{0,0} {
            n = p1.normal;
        } else if !closed && (i1 == 0 || i1 == points.count - 1) {
            first := i1 == 0;
            p2 := ifx first then points[1] else points[points.count - 2];

            n = ifx first
                then PerpendicularCCW(p2.position - p1.position)
                else PerpendicularCW(p2.position - p1.position);
            normalize(*n);
        } else {
            #if #exists(__Tracy) {
                __Tracy.ZoneScoped("Calculate intersection");
            }

            p0 := points[i0];
            p2 := points[i2];

            n0 := PerpendicularCW(p1.position - p0.position);
            normalize(*n0);

            n1 := PerpendicularCW(p2.position - p1.position);
            normalize(*n1);

            inter, p := LineIntersection(p0.position + n0, p1.position + n0, p1.position + n1, p2.position + n1);
            if !inter {
                p = p1.position + (n0 + n1) * 0.5;
            }

            n = p1.position - p;
        }

        #if #exists(__Tracy) {
            __Tracy.ZoneScoped("Push vertices and indices");
        }

        if has_middle_part {
            v := PushVertex(draw_list);
            v.position = points[i1].position + n * half_inner_thickness;
            v.color = color;

            v = PushVertex(draw_list);
            v.position = points[i1].position - n * half_inner_thickness;
            v.color = color;

            if aa > 0 || blur_sides & .Exterior {
                v = PushVertex(draw_list);
                v.position = points[i1].position + n * (half_inner_thickness + ifx blur_sides & .Exterior then blur_size else aa);
                v.color = color_alpha0;
            }

            if aa > 0 || blur_sides & .Interior {
                v = PushVertex(draw_list);
                v.position = points[i1].position - n * (half_inner_thickness + ifx blur_sides & .Interior then blur_size else aa);
                v.color = color_alpha0;
            }

            // Indices
            if i1 < points.count - 1 || closed {
                i1_middle0  := i1 * num_vertices_per_point;
                i1_middle1  := i1 * num_vertices_per_point + 1;
                i1_exterior := i1 * num_vertices_per_point + 2;
                i1_interior := i1 * num_vertices_per_point + 3;

                i2_middle0  := ifx i1 == points.count - 1 then 0 else i1_middle0  + num_vertices_per_point;
                i2_middle1  := ifx i1 == points.count - 1 then 1 else i1_middle1  + num_vertices_per_point;
                i2_exterior := ifx i1 == points.count - 1 then 2 else i1_exterior + num_vertices_per_point;
                i2_interior := ifx i1 == points.count - 1 then 3 else i1_interior + num_vertices_per_point;

                if aa <= 0 && !(blur_sides & .Exterior) {
                    i1_interior = i1_exterior;
                    i2_interior = i2_exterior;
                }

                // Middle
                indices[indices_index] = first + i1_middle0;
                indices_index += 1;

                indices[indices_index] = first + i2_middle0;
                indices_index += 1;

                indices[indices_index] = first + i1_middle1;
                indices_index += 1;

                indices[indices_index] = first + i1_middle1;
                indices_index += 1;

                indices[indices_index] = first + i2_middle0;
                indices_index += 1;

                indices[indices_index] = first + i2_middle1;
                indices_index += 1;

                if aa > 0 || blur_sides & .Exterior {
                    indices[indices_index] = first + i1_exterior;
                    indices_index += 1;

                    indices[indices_index] = first + i2_exterior;
                    indices_index += 1;

                    indices[indices_index] = first + i1_middle0;
                    indices_index += 1;

                    indices[indices_index] = first + i1_middle0;
                    indices_index += 1;

                    indices[indices_index] = first + i2_exterior;
                    indices_index += 1;

                    indices[indices_index] = first + i2_middle0;
                    indices_index += 1;
                }

                if aa > 0 || blur_sides & .Interior {
                    indices[indices_index] = first + i1_interior;
                    indices_index += 1;

                    indices[indices_index] = first + i2_interior;
                    indices_index += 1;

                    indices[indices_index] = first + i1_middle1;
                    indices_index += 1;

                    indices[indices_index] = first + i1_middle1;
                    indices_index += 1;

                    indices[indices_index] = first + i2_interior;
                    indices_index += 1;

                    indices[indices_index] = first + i2_middle1;
                    indices_index += 1;
                }
            }
        } else {
            v := PushVertex(draw_list);
            v.position = points[i1].position;
            v.color = color;

            if aa > 0 || blur_sides & .Exterior {
                v = PushVertex(draw_list);
                v.position = points[i1].position + n * ifx blur_sides & .Exterior then blur_size else aa;
                v.color = color_alpha0;
            }

            if aa > 0 || blur_sides & .Interior {
                v = PushVertex(draw_list);
                v.position = points[i1].position - n * ifx blur_sides & .Interior then blur_size else aa;
                v.color = color_alpha0;
            }

            // Indices
            if i1 < points.count - 1 || closed {
                i1_middle   := i1 * num_vertices_per_point;
                i1_exterior := i1 * num_vertices_per_point + 1;
                i1_interior := i1 * num_vertices_per_point + 2;

                i2_middle   := ifx i1 == points.count - 1 then 0 else i1_middle   + num_vertices_per_point;
                i2_exterior := ifx i1 == points.count - 1 then 1 else i1_exterior + num_vertices_per_point;
                i2_interior := ifx i1 == points.count - 1 then 2 else i1_interior + num_vertices_per_point;

                if aa <= 0 && !(blur_sides & .Exterior) {
                    i1_interior = i1_exterior;
                    i2_interior = i2_exterior;
                }

                if aa > 0 || blur_sides & .Exterior {
                    indices[indices_index] = first + i1_exterior;
                    indices_index += 1;

                    indices[indices_index] = first + i2_exterior;
                    indices_index += 1;

                    indices[indices_index] = first + i1_middle;
                    indices_index += 1;

                    indices[indices_index] = first + i1_middle;
                    indices_index += 1;

                    indices[indices_index] = first + i2_exterior;
                    indices_index += 1;

                    indices[indices_index] = first + i2_middle;
                    indices_index += 1;
                }

                if aa > 0 || blur_sides & .Interior {
                    indices[indices_index] = first + i1_interior;
                    indices_index += 1;

                    indices[indices_index] = first + i2_interior;
                    indices_index += 1;

                    indices[indices_index] = first + i1_middle;
                    indices_index += 1;

                    indices[indices_index] = first + i1_middle;
                    indices_index += 1;

                    indices[indices_index] = first + i2_interior;
                    indices_index += 1;

                    indices[indices_index] = first + i2_middle;
                    indices_index += 1;
                }
            }
        }
    }
} @Profile

/**
 * @brief Draw a list of points as a filled convex polygon.
 */
DrawConvexPolygon :: inline (
    draw_list: *DrawList,
    points: []PathPoint,
    color: RGBA8,
    blur_size := 0.0
) #no_abc {
    if (color & 0xff) == 0 {
        return;
    }

    DrawConvexPolygon(
        draw_list,
        points,
        (index, data) => cast(*RGBA8, data).*, *color,
        (index, data) => Vec2f.{}, null,
        blur_size
    );
}

/**
 * @brief Draw a list of points as a filled convex polygon, with a callback function for the color and texture coordinates.
 */
DrawConvexPolygon :: (
    draw_list: *DrawList,
    points: []PathPoint,
    $get_color: (index: int, data: *void) -> RGBA8,
    get_color_data: *void,
    $get_tex_coords: (index: int, data: *void) -> Vec2f,
    get_tex_coords_data: *void,
    blur_size := 0.0
) #no_abc {
    if points.count < 3 {
        return;
    }

    first_inner := GetCurrentIndex(draw_list);
    first_outer := first_inner + 1;

    blur_size = max(blur_size, context.omg.anti_alias_margin, 0.0);

    num_indices := cast(u32, (points.count - 2) * 3);
    if blur_size > 0 {
        num_indices += cast(u32, points.count * 6);
    }

    indices := PushIndices(draw_list, num_indices);
    indices_index := 0;
    for i: 2..cast(u32, points.count - 1) {
        indices[indices_index] = first_inner;
        indices_index += 1;

        indices[indices_index] = first_inner + ((i - 1) << 1);
        indices_index += 1;

        indices[indices_index] = first_inner + (i << 1);
        indices_index += 1;
    }

    num_vertices := points.count;
    if blur_size > 0 {
        num_vertices += points.count;
    }

    ReserveVertices(draw_list, num_vertices);

    i0: u32 = xx (points.count - 1);
    i1: u32 = 0;
    i2: u32 = 1;
    while i1 < points.count {
        defer {
            i0 = i1;
            i1 += 1;
            i2 = (i2 + 1) % cast(u32, points.count);
        }

        color := inline get_color(i1, get_color_data);
        color_alpha0 := SetAlpha(color, 0);

        tex_coords := inline get_tex_coords(i1, get_tex_coords_data);

        p1 := points[i1];

        n: Vec2f = ---;
        if p1.normal != .{0,0} {
            n = p1.normal;
        } else {
            p0 := points[i0];
            p2 := points[i2];

            n0 := PerpendicularCW(p1.position - p0.position);
            normalize(*n0);

            n1 := PerpendicularCW(p2.position - p1.position);
            normalize(*n1);

            inter, p := LineIntersection(p0.position + n0, p1.position + n0, p1.position + n1, p2.position + n1);
            if !inter {
                p = p1.position + (n0 + n1) * 0.5;
            }

            n = p1.position - p;
        }

        n *= blur_size * 0.5;

        // Inner
        v := PushVertex(draw_list);
        v.position = points[i1].position - n;
        v.color = color;
        v.tex_coords = tex_coords;

        if blur_size > 0 {
            // Outer
            v = PushVertex(draw_list);
            v.position = points[i1].position + n;
            v.color = color_alpha0;
            v.tex_coords = tex_coords;

            // Blur indices
            indices[indices_index] = first_inner + (i1 << 1);
            indices_index += 1;

            indices[indices_index] = first_inner + (i0 << 1);
            indices_index += 1;

            indices[indices_index] = first_outer + (i0 << 1);
            indices_index += 1;

            indices[indices_index] = first_outer + (i0 << 1);
            indices_index += 1;

            indices[indices_index] = first_outer + (i1 << 1);
            indices_index += 1;

            indices[indices_index] = first_inner + (i1 << 1);
            indices_index += 1;
        }
    }
} @Profile

TriangleSides :: enum_flags {
    P0P1;
    P1P2;
    P2P0;

    All :: P0P1 | P1P2 | P2P0;
}

/**
 * @brief Draw a triangle, with blurring on specified sides.
 *
 * Draw a triangle, with blurring on specified sides. Blurring specific edges is useful if you want to draw
 * a polygon shape that is blurred/anti-aliased without visible seams between triangles.
 */
DrawTriangle :: inline (
    draw_list: *DrawList,
    p0: Vec2f,
    p1: Vec2f,
    p2: Vec2f,
    color: RGBA8,
    // For blur to work the points need to be in counter clockwise order
    blur_size := 0.0,
    blur_sides := TriangleSides.All,
    anti_alias_sides := TriangleSides.All
) {
    DrawTriangle(draw_list, p0, p1, p2, color, color, color, blur_size, blur_sides);
}

/**
 * @brief Draw a triangle, with blurring on specified sides.
 *
 * Draw a triangle, with blurring on specified sides. Blurring specific edges is useful if you want to draw
 * a polygon shape that is blurred/anti-aliased without visible seams between triangles.
 */
DrawTriangle :: (
    draw_list: *DrawList,
    p0: Vec2f,
    p1: Vec2f,
    p2: Vec2f,
    c0: RGBA8,
    c1: RGBA8,
    c2: RGBA8,
    // For blur to work the points need to be in counter clockwise order
    blur_size := 0.0,
    blur_sides := TriangleSides.All
) {
    if (c0 & 0xff) == 0 && (c1 & 0xff) == 0 && (c2 & 0xff) == 0 {
        return;
    }

    blur_size = max(blur_size, context.omg.anti_alias_margin);

    color0_alpha0 := SetAlpha(c0, 0);
    color1_alpha0 := SetAlpha(c1, 0);
    color2_alpha0 := SetAlpha(c2, 0);

    num_indices: u32 = 3;
    if blur_sides & .P0P1 {
        num_indices += 6;
    }
    if blur_sides & .P1P2 {
        num_indices += 6;
    }
    if blur_sides & .P2P0 {
        num_indices += 6;
    }

    num_vertices: u32 = 3;
    has_p0_blur := (blur_sides & .P0P1) != 0 || (blur_sides & .P2P0) != 0;
    has_p1_blur := (blur_sides & .P0P1) != 0 || (blur_sides & .P1P2) != 0;
    has_p2_blur := (blur_sides & .P1P2) != 0 || (blur_sides & .P2P0) != 0;
    if has_p0_blur {
        num_vertices += 1;
    }
    if has_p1_blur {
        num_vertices += 1;
    }
    if has_p2_blur {
        num_vertices += 1;
    }

    first := GetCurrentIndex(draw_list);
    indices := PushIndices(draw_list, num_indices);
    indices_index := 0;

    ReserveVertices(draw_list, num_vertices);

    v := PushVertex(draw_list);
    v.position = p0;
    v.color = c0;

    v = PushVertex(draw_list);
    v.position = p1;
    v.color = c1;

    v = PushVertex(draw_list);
    v.position = p2;
    v.color = c2;

    if has_p0_blur {
        a := p1 - p0;
        a = .{-a.y, a.x};
        normalize(*a);

        b := p2 - p0;
        b = .{b.y, -b.x};
        normalize(*b);

        inter, p := LineIntersection(
            p0 + a * blur_size, p1 + a * blur_size,
            p0 + b * blur_size, p2 + b * blur_size
        );

        if !inter {
            p = p0 + a * blur_size;
        }

        v = PushVertex(draw_list);
        v.position = p;
        v.color = color0_alpha0;
    }

    if has_p1_blur {
        a := p0 - p1;
        a = .{-a.y, a.x};
        normalize(*a);

        b := p2 - p1;
        b = .{b.y, -b.x};
        normalize(*b);

        inter, p := LineIntersection(
            p1 - a * blur_size, p0 - a * blur_size,
            p1 - b * blur_size, p2 - b * blur_size
        );

        if !inter {
            p = p1 - a * blur_size;
        }

        v = PushVertex(draw_list);
        v.position = p;
        v.color = color1_alpha0;
    }

    if has_p2_blur {
        a := p1 - p2;
        a = .{-a.y, a.x};
        normalize(*a);

        b := p0 - p2;
        b = .{b.y, -b.x};
        normalize(*b);

        inter, p := LineIntersection(
            p2 - a * blur_size, p1 - a * blur_size,
            p2 - b * blur_size, p0 - b * blur_size
        );

        if !inter {
            p = p2 - a * blur_size;
        }

        v = PushVertex(draw_list);
        v.position = p;
        v.color = color2_alpha0;
    }

    indices[indices_index] = first;
    indices_index += 1;

    indices[indices_index] = first + 1;
    indices_index += 1;

    indices[indices_index] = first + 2;
    indices_index += 1;

    if blur_sides & .P0P1 {
        indices[indices_index] = first;
        indices_index += 1;

        indices[indices_index] = first + 3;
        indices_index += 1;

        indices[indices_index] = first + 4;
        indices_index += 1;

        indices[indices_index] = first;
        indices_index += 1;

        indices[indices_index] = first + 4;
        indices_index += 1;

        indices[indices_index] = first + 1;
        indices_index += 1;
    }

    if blur_sides & .P1P2 {
        indices[indices_index] = first + 1;
        indices_index += 1;

        indices[indices_index] = first + 4;
        indices_index += 1;

        indices[indices_index] = first + 5;
        indices_index += 1;

        indices[indices_index] = first + 1;
        indices_index += 1;

        indices[indices_index] = first + 5;
        indices_index += 1;

        indices[indices_index] = first + 2;
        indices_index += 1;
    }

    if blur_sides & .P2P0 {
        indices[indices_index] = first + 2;
        indices_index += 1;

        indices[indices_index] = first + 5;
        indices_index += 1;

        indices[indices_index] = first + 3;
        indices_index += 1;

        indices[indices_index] = first + 2;
        indices_index += 1;

        indices[indices_index] = first + 3;
        indices_index += 1;

        indices[indices_index] = first;
        indices_index += 1;
    }
} @Profile

/**
 * @brief Point used for generating triangle convex shapes and lines. Contains a position and normal vector.
 */
PathPoint :: struct {
    position: Vec2f;
    normal: Vec2f;
}

/**
 * @brief Calculate the normals of each PathPoint.
 */
PathCalcNormals :: (points: []PathPoint, closed: bool) {
    i0, i1: u32;
    if closed {
        i0 = 0;
        i1 = 1;
    } else {
        i0 = xx (points.count - 1);
    }

    while i1 < points.count {
        defer {
            i0 = i1;
            i1 += 1;
        }

        p0 := points[i0].position;
        p1 := points[i1].position;
        d := normalize(p1 - p0);
        d = PerpendicularCW(d);

        if !closed && i1 == points.count - 1 {
            points[i1].normal = d;
        }
    }
} @Profile

/**
 * @brief Populate an array of PathPoints with a rounded rectangle.
 */
PathPushRoundedRect :: (points: *[..]PathPoint, bounds: Vec4f, corner_radiuses: Vec4f) {
    half_size := (bounds.zw - bounds.xy) * 0.5;
    max_radius := min(half_size.x, half_size.y);
    radiuses := Vec4f.{
        max(min(corner_radiuses.x, max_radius), 0.0),
        max(min(corner_radiuses.y, max_radius), 0.0),
        max(min(corner_radiuses.z, max_radius), 0.0),
        max(min(corner_radiuses.w, max_radius), 0.0),
    };

    top_left := bounds.xy;
    top_left.x += radiuses.x;
    top_left.y += radiuses.x;

    top_right := Vec2f.{bounds.z, bounds.y};
    top_right.x -= radiuses.y;
    top_right.y += radiuses.y;

    bottom_left := Vec2f.{bounds.x, bounds.w};
    bottom_left.x += radiuses.z;
    bottom_left.y -= radiuses.z;

    bottom_right := bounds.zw;
    bottom_right.x -= radiuses.w;
    bottom_right.y -= radiuses.w;

    PathPushArc(points, bottom_left,  radiuses.z,        PI, PI * 0.5, use_table=radiuses.z < 200);
    PathPushArc(points, bottom_right, radiuses.w, -PI * 0.5, PI * 0.5, use_table=radiuses.w < 200);
    PathPushArc(points, top_right,    radiuses.y,         0, PI * 0.5, use_table=radiuses.y < 200);
    PathPushArc(points, top_left,     radiuses.x,  PI * 0.5, PI * 0.5, use_table=radiuses.x < 200);
} @Profile

/**
 * @brief Sample a pre-filled table of (cos(angle), sin(angle)) values.
 */
SampleCosSinTable :: (angle: float) -> Vec2f {
    Half_Circle_Points_Count :: 50;
    Half_Circle_Points :: #run () -> [Half_Circle_Points_Count + 1]Vec2f {
        result: [Half_Circle_Points_Count + 1]Vec2f = ---;

        for i: 0..Half_Circle_Points_Count {
            theta := i / cast(float, Half_Circle_Points_Count) * PI * 0.5;
            result[i] = Vec2f.{cos(theta), sin(theta)};
        }

        return result;
    }();

    while angle > 2 * PI {
        angle -= 2 * PI;
    }
    while angle < 0 {
        angle += 2 * PI;
    }

    theta := angle;
    if angle >= PI * 1.5 {
        theta -= PI * 1.5;
    } else if angle >= PI {
        theta -= PI;
    } else if angle >= PI * 0.5 {
        theta -= PI * 0.5;
    }

    f0 := Half_Circle_Points_Count * theta / (PI * 0.5);
    i0 := cast(int, f0);
    i1 := i0 + 1;
    p0 := Half_Circle_Points[i0];
    p1 := Half_Circle_Points[i1];
    t := f0 - i0;

    p := lerp(p0, p1, t);
    if angle >= PI * 0.5 {
        p = .{-p.y, p.x};
    }
    if angle >= PI {
        p = .{-p.y, p.x};
    }
    if angle >= PI * 1.5 {
        p = .{-p.y, p.x};
    }

    return normalize(p);
}

/**
 * @brief Populate an array of PathPoints with an arc.
 */
PathPushArc :: (points: *[..]PathPoint, center: Vec2f, radius: float, start_angle: float, angle: float, num_segments := 0, use_table := true) {
    if angle < 0 {
        start_angle -= angle;
        angle = -angle;
    }

    while start_angle > 2 * PI {
        start_angle -= 2 * PI;
    }
    while start_angle < 0 {
        start_angle += 2 * PI;
    }

    angle = min(angle, PI * 2);

    if radius < 0.5 {
        array_add(points, .{position=center});
        return;
    }

    if num_segments == 0 {
        num_quadrants := angle / (PI * 0.5);
        num_segments = xx GetNumSegmentsForCircle(radius, num_quadrants * 0.25);
    }

    connected := angle == PI * 2;
    iterations := ifx connected then num_segments - 1 else num_segments;

    if use_table {
        for i: 0..iterations {
            theta := i / cast(float, num_segments) * angle;
            p := SampleCosSinTable(-start_angle - theta);
            array_add(points, .{position=center + p * radius, normal=p});
        }
    } else {
        for i: 0..iterations {
            theta := i / cast(float, num_segments) * angle;
            p := Vec2f.{cos(-start_angle - theta), sin(-start_angle - theta)};
            array_add(points, .{position=center + p * radius, normal=p});
        }
    }
} @Profile

/**
 * @brief Populate an array of PathPoints with a quadratic bezier curve.
 */
PathPushBezierQuadratic :: (path: *[..]PathPoint, p0: Vec2f, p1: Vec2f, p2: Vec2f, num_segments := 0) {
    if num_segments <= 0 {
        a := Vec2f.{abs(p0.x - p1.x), abs(p0.y - p1.y)};
        b := Vec2f.{abs(p1.x - p2.x), abs(p1.y - p2.y)};
        max_dist := max(a.x, a.y, b.x, b.y);

        num_segments = xx max(max_dist / 5 * context.omg.global_polygon_resolution, 5);
    }

    for i: 0..num_segments {
        t := i / cast(float, num_segments);

        point := array_add(path);
        point.position = BezierQuadratic(p0, p1, p2, t);
        point.normal = BezierQuadraticNormal(p0, p1, p2, t);
    }
} @Profile

/**
 * @brief Populate an array of PathPoints with a cubic bezier curve.
 */
PathPushBezierCubic :: (path: *[..]PathPoint, p0: Vec2f, p1: Vec2f, p2: Vec2f, p3: Vec2f, num_segments := 0) {
    if num_segments <= 0 {
        a := Vec2f.{abs(p0.x - p1.x), abs(p0.y - p1.y)};
        b := Vec2f.{abs(p1.x - p2.x), abs(p1.y - p2.y)};
        c := Vec2f.{abs(p2.x - p3.x), abs(p2.y - p3.y)};
        max_dist := max(a.x, a.y, b.x, b.y, c.x, c.y);

        num_segments = xx max(max_dist / 5 * context.omg.global_polygon_resolution, 5);
    }

    for i: 0..num_segments {
        t := i / cast(float, num_segments);

        point := array_add(path);
        point.position = BezierCubic(p0, p1, p2, p3, t);
        point.normal = BezierCubicNormal(p0, p1, p2, p3, t);
    }
} @Profile

/**
 * @brief Generate a gaussian blur kernel tailored for shader bilinear sampling.
 *
 * @param kernel Pre-allocated array of (weight, offset) values
 * @param blur_size Size of the blur kernel, must be in [2; kernel.count]
 *
 * @returns Number of elements in the final kernel.
 */
GenerateGaussianBlurKernel :: (kernel: []Vec2f, blur_size: float) -> int {
    assert(blur_size >= 2 && blur_size <= xx kernel.count, "Incorrect blur size");

    count := cast(int, blur_size);

    weights := NewArray(count * 2, float, initialize=true ,, temp);
    std_dev := (blur_size - 1) / 2;
    sq_std_dev := std_dev * std_dev;
    constant_factor := 1 / (sqrt(2 * PI) * std_dev);
    Euler: float : 2.7182818;

    if std_dev > 0 {
        for i: 0..count - 1 {
            x := cast(float, i);
            weights[i] = constant_factor * pow(Euler, -(x * x) / (2 * sq_std_dev));
        }
    } else {
        weights[0] = 1;
    }

    kernel[0] = .{weights[0], 0};

    i := 1;
    while i < count {
        defer i += 2;

        w0 := weights[i];
        w1 := weights[i + 1];
        w := w0 + w1;
        t := w1 / w;

        kernel[(i + 1) / 2] = .{w, cast(float, i) + t};
    }

    return count;
}
