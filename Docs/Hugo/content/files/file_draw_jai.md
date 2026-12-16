+++
title = 'draw.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [BlurRenderTargetCommand](/files/file_draw_jai#blurrendertargetcommand_135829218479376) | Blur the contents of the render target in a rounded rectangle area. |
| [BoxDrawing](/files/file_draw_jai#boxdrawing_135829218478176) | Properties of a box drawing (i.e. rounded rectangle with drop shadow, border and inner shadow). |
| [ClipBox](/files/file_draw_jai#clipbox_135829218479776) | Rounded clip box. |
| [DrawCommand](/files/file_draw_jai#drawcommand_135829218478976) | Command for the renderer. |
| [DrawCommandTexture](/files/file_draw_jai#drawcommandtexture_135829218463376) | Texture information for a draw command. |
| [DrawList](/files/file_draw_jai#drawlist_135829218462576) | List of vertices, indices, clip boxes and draw commands. |
| [DrawTrianglesCommand](/files/file_draw_jai#drawtrianglescommand_135829218462976) | Draw indexed triangles. |
| [PathPoint](/files/file_draw_jai#pathpoint_135829218477776) | Point used for generating triangle convex shapes and lines. Contains a position and normal vector. |
| [Vertex](/files/file_draw_jai#vertex_135829218478576) | 2D vertex. |

Enums:

| Name | Brief Description |
| - | - |
| [DrawCommandKind](/files/file_draw_jai#drawcommandkind_135829219248800) | Type of draw command. |
| [LineSides](/files/file_draw_jai#linesides_135829219246784) |  |
| [RectEdges](/files/file_draw_jai#rectedges_135829219248512) |  |
| [TextEffects](/files/file_draw_jai#texteffects_135829219247648) |  |
| [TriangleSides](/files/file_draw_jai#trianglesides_135829219247072) |  |

Functions:

| Name | Brief Description |
| - | - |
| [BlurRenderTarget](/files/file_draw_jai#blurrendertarget_135829219121584) | Push a new BlurRenderTarget command. |
| [ClearDrawList](/files/file_draw_jai#cleardrawlist_135829219124496) |  |
| [ClipBoxAgainstBox](/files/file_draw_jai#clipboxagainstbox_135829219123872) | Clip a rounded box against another rounded box. |
| [DestroyDrawList](/files/file_draw_jai#destroydrawlist_135829219124704) |  |
| [DrawBox](/files/file_draw_jai#drawbox_135829219120752) | Convenient function to draw a box (i.e. rounded rectangle with drop shadow, border and inner shadow). |
| [DrawCheckerboard](/files/file_draw_jai#drawcheckerboard_135829219119088) | Draw a checkerboard pattern in a rectangle area. |
| [DrawCircle](/files/file_draw_jai#drawcircle_135829219120544) | Draw a filled circle with optional blurring. |
| [DrawCircleOutline](/files/file_draw_jai#drawcircleoutline_135829220272096) | Draw a circle outline with optional blurring. |
| [DrawConvexPolygon](/files/file_draw_jai#drawconvexpolygon_135829219118672) | Draw a list of points as a filled convex polygon, with a callback function for the color and texture coordinates. |
| [DrawConvexPolygon](/files/file_draw_jai#drawconvexpolygon_135829219118880) | Draw a list of points as a filled convex polygon. |
| [DrawLine](/files/file_draw_jai#drawline_135829219120336) | Draw a line with optional blurring. |
| [DrawLine](/files/file_draw_jai#drawline_135829219120128) | Draw a line with optional blurring. |
| [DrawNodeDefault](/files/file_draw_jai#drawnodedefault_135829219119504) | Default Node draw function. |
| [DrawNodes](/files/file_draw_jai#drawnodes_135829219119296) | Draw a node hierarchy. |
| [DrawPolygonLine](/files/file_draw_jai#drawpolygonline_135829220271680) | Draw a list of points as a line. |
| [DrawPolygonLine](/files/file_draw_jai#drawpolygonline_135829220271888) | Draw a list of points as a line. |
| [DrawPolygonLine](/files/file_draw_jai#drawpolygonline_135829220271472) | Draw a list of points as a line, with a callback function for the color. |
| [DrawRect](/files/file_draw_jai#drawrect_135829220290816) | Draw a filled rounded rectangle with optional blurring and colors for each corner. |
| [DrawRect](/files/file_draw_jai#drawrect_135829220290608) | Draw a filled rounded rectangle with optional blurring and colors for each corner. |
| [DrawRect](/files/file_draw_jai#drawrect_135829220291024) | Draw a filled rounded rectangle with optional blurring. |
| [DrawRectOutline](/files/file_draw_jai#drawrectoutline_135829220290192) | Draw a rounded rectangle outline with optional blurring and colors for each corner. |
| [DrawRectOutline](/files/file_draw_jai#drawrectoutline_135829220289984) | Draw a rounded rectangle outline with optional blurring and colors for each corner. |
| [DrawRectOutline](/files/file_draw_jai#drawrectoutline_135829220290400) | Draw a rounded rectangle outline with optional blurring. |
| [DrawSDFGlyph](/files/file_draw_jai#drawsdfglyph_135829219119920) | Draw a rectangle textured via signed distance fields using the active texture. |
| [DrawSDFGlyph](/files/file_draw_jai#drawsdfglyph_135829219119712) | Draw a rectangle textured via signed distance fields using the active texture. |
| [DrawText](/files/file_draw_jai#drawtext_135829220272512) | Draw unbounded text with certain effects. |
| [DrawTriangle](/files/file_draw_jai#drawtriangle_135829220271264) | Draw a triangle, with blurring on specified sides. |
| [DrawTriangle](/files/file_draw_jai#drawtriangle_135829220271056) | Draw a triangle, with blurring on specified sides. |
| [DrawWrappedText](/files/file_draw_jai#drawwrappedtext_135829220272304) | Draw wrapped text with certain effects. |
| [GenerateGaussianBlurKernel](/files/file_draw_jai#generategaussianblurkernel_135829219117216) | Generate a gaussian blur kernel tailored for shader bilinear sampling. |
| [GetCurrentClipBoxIndex](/files/file_draw_jai#getcurrentclipboxindex_135829219124080) |  |
| [GetCurrentDrawCall](/files/file_draw_jai#getcurrentdrawcall_135829219124288) |  |
| [GetCurrentIndex](/files/file_draw_jai#getcurrentindex_135829219123248) | Get the index of the last pushed vertex. |
| [GetNumSegmentsForCircle](/files/file_draw_jai#getnumsegmentsforcircle_135829219120960) | Calculate the number of segments to draw an arc. |
| [InitDrawList](/files/file_draw_jai#initdrawlist_135829219124912) |  |
| [IsClipped](/files/file_draw_jai#isclipped_135829219122000) | Test if the rectangle is clipped by the current clip box. |
| [PathCalcNormals](/files/file_draw_jai#pathcalcnormals_135829219118464) | Calculate the normals of each PathPoint. |
| [PathPushArc](/files/file_draw_jai#pathpusharc_135829219117840) | Populate an array of PathPoints with an arc. |
| [PathPushBezierCubic](/files/file_draw_jai#pathpushbeziercubic_135829219117424) | Populate an array of PathPoints with a cubic bezier curve. |
| [PathPushBezierQuadratic](/files/file_draw_jai#pathpushbezierquadratic_135829219117632) | Populate an array of PathPoints with a quadratic bezier curve. |
| [PathPushRoundedRect](/files/file_draw_jai#pathpushroundedrect_135829219118256) | Populate an array of PathPoints with a rounded rectangle. |
| [PopClipBox](/files/file_draw_jai#popclipbox_135829219122208) | Pop the current clip box. |
| [PushClipBox](/files/file_draw_jai#pushclipbox_135829219122416) | Push a new clip box. |
| [PushDisableClipBox](/files/file_draw_jai#pushdisableclipbox_135829219122624) | Disable clipping. |
| [PushDrawCall](/files/file_draw_jai#pushdrawcall_135829219121792) | Push a new DrawTriangles command. |
| [PushIndex](/files/file_draw_jai#pushindex_135829219123040) | Push a new index. |
| [PushIndices](/files/file_draw_jai#pushindices_135829219122832) | Push one or more indices. |
| [PushVertex](/files/file_draw_jai#pushvertex_135829219123456) | Push a new vertex into the DrawList. |
| [ReserveVertices](/files/file_draw_jai#reservevertices_135829219123664) | Preallocate a number of vertices. |
| [SampleCosSinTable](/files/file_draw_jai#samplecossintable_135829219118048) | Sample a pre-filled table of (cos(angle), sin(angle)) values. |
| [SetTexture](/files/file_draw_jai#settexture_135829219121376) | Set the current texture of the DrawList. |
| [SetTexture](/files/file_draw_jai#settexture_135829219121168) | Set the current texture of the DrawList. |


## Structs
### BlurRenderTargetCommand {#blurrendertargetcommand_135829218479376}
Blur the contents of the render target in a rounded rectangle area.

Members:
| Name | Type | Description |
| - | -: | - |
| blur_size | float32 |  |
| bounds | Vector4 |  |
| corner_radiuses | Vector4 |  |
| clip_box_index | s32 |  |

### BoxDrawing {#boxdrawing_135829218478176}
Properties of a box drawing (i.e. rounded rectangle with drop shadow, border and inner shadow).

Members:
| Name | Type | Description |
| - | -: | - |
| bounds | Vector4 |  |
| uv_bounds | Vector4 |  |
| corner_radiuses | Vector4 |  |
| fill_colors | BoxColors |  |
| border_colors | BoxColors |  |
| border_size | float32 |  |
| border_inset | float32 |  |
| border_edges | RectEdges |  |
| outer_shadow_color | RGBA8 |  |
| outer_shadow_offset | Vector2 |  |
| outer_shadow_size | float32 |  |
| inner_shadow_color | RGBA8 |  |
| inner_shadow_size | float32 |  |
| background_blur_size | float32 |  |
| clip_box_index | s32 |  |

### ClipBox {#clipbox_135829218479776}
Rounded clip box. Clipping is done on the GPU in the fragment shader.

Members:
| Name | Type | Description |
| - | -: | - |
| bounds | Vector4 |  |
| corner_radiuses | Vector4 |  |

### DrawCommand {#drawcommand_135829218478976}
Command for the renderer.

Members:
| Name | Type | Description |
| - | -: | - |
| kind | DrawCommandKind | Command for the renderer. |

### DrawCommandTexture {#drawcommandtexture_135829218463376}
Texture information for a draw command. Contains a handle and a flag that specifies whether the texture has a 1x1 white pixel at (0, 0).

Members:
| Name | Type | Description |
| - | -: | - |
| handle | u64 |  |
| has_white_px | bool |  |

### DrawList {#drawlist_135829218462576}
List of vertices, indices, clip boxes and draw commands.

Members:
| Name | Type | Description |
| - | -: | - |
| draw_commands | [..] DrawCommand |  |
| clip_boxes | [..] ClipBox |  |
| clip_box_stack | [..] s32 | Indices into the clip_boxes array. The top of the stack is the current clip box. |
| vertices | [..] Vertex |  |
| indices | [..] u32 | List of indices into the vertices array. |
| path | [..] PathPoint | Local PathPoint array provided for convenience and performance, recycled for each drawing. |

### DrawTrianglesCommand {#drawtrianglescommand_135829218462976}
Draw indexed triangles.

Members:
| Name | Type | Description |
| - | -: | - |
| texture | DrawCommandTexture |  |
| index_offset | u32 |  |
| num_indices | u32 |  |

### PathPoint {#pathpoint_135829218477776}
Point used for generating triangle convex shapes and lines. Contains a position and normal vector.

Members:
| Name | Type | Description |
| - | -: | - |
| position | Vector2 |  |
| normal | Vector2 |  |

### Vertex {#vertex_135829218478576}
2D vertex.

Members:
| Name | Type | Description |
| - | -: | - |
| position | Vector2 |  |
| tex_coords | Vector2 |  |
| color | RGBA8 |  |
| sdf_texture_blur | float32 |  |
| sdf_texture_range | float32 |  |
| clip_box_index | s32 |  |

## Enums
### DrawCommandKind {#drawcommandkind_135829219248800}
Type of draw command.

Values:
| Name | Description |
| - | - |
| DrawTriangles | Draw indexed triangles. @see DrawTrianglesCommand |
| BlurRenderTarget | Blur the contents of the render target in a rounded rectangle area. @see BlurRenderTargetCommand |

### LineSides {#linesides_135829219246784}

Values:
| Name | Description |
| - | - |
| All |  |
| Interior |  |
| Exterior |  |

### RectEdges {#rectedges_135829219248512}

Values:
| Name | Description |
| - | - |
| All |  |
| Left |  |
| Right |  |
| Top |  |
| Bottom |  |

### TextEffects {#texteffects_135829219247648}

Values:
| Name | Description |
| - | - |
| Underline |  |
| Strikethrough |  |

### TriangleSides {#trianglesides_135829219247072}

Values:
| Name | Description |
| - | - |
| All |  |
| P0P1 |  |
| P1P2 |  |
| P2P0 |  |

## Functions
### BlurRenderTarget {#blurrendertarget_135829219121584}
```jai
BlurRenderTarget :: (draw_list: *DrawList, blur_size: float, bounds: Vec4f, corner_radiuses: Vec4f)
```

Push a new BlurRenderTarget command.

### ClearDrawList {#cleardrawlist_135829219124496}
```jai
ClearDrawList :: (draw_list: *DrawList)
```

### ClipBoxAgainstBox {#clipboxagainstbox_135829219123872}
```jai
ClipBoxAgainstBox :: (a: ClipBox, b: ClipBox) -> ClipBox
```

Clip a rounded box against another rounded box. Tries to keep corners rounded or cut-off where it makes sense. Because all clip boxes are represented with a simple rounded box, certain clipping situations cannot be represented accurately, we can provide good results most of the time. This is not perfect and can be worked on some more.

### DestroyDrawList {#destroydrawlist_135829219124704}
```jai
DestroyDrawList :: (draw_list: *DrawList)
```

### DrawBox {#drawbox_135829219120752}
```jai
DrawBox :: inline (draw_list: *DrawList, box: BoxDrawing, texture: TextureHandle = 0)
```

Convenient function to draw a box (i.e. rounded rectangle with drop shadow, border and inner shadow).

### DrawCheckerboard {#drawcheckerboard_135829219119088}
```jai
DrawCheckerboard :: (draw_list: *DrawList, rect: Vec4f, checker_size: float, white: RGBA8, black: RGBA8)
```

Draw a checkerboard pattern in a rectangle area.

### DrawCircle {#drawcircle_135829219120544}
```jai
DrawCircle :: (
    draw_list: *DrawList,
    center: Vec2f,
    radius: float,
    color: RGBA8,
    blur_size := 0.0,
)
```

Draw a filled circle with optional blurring.

### DrawCircleOutline {#drawcircleoutline_135829220272096}
```jai
DrawCircleOutline :: (
    draw_list: *DrawList,
    center: Vec2f,
    radius: float,
    color: RGBA8,
    thickness: float,
    blur_size := 0.0,
    blur_sides := LineSides.All
)
```

Draw a circle outline with optional blurring.

### DrawConvexPolygon {#drawconvexpolygon_135829219118672}
```jai
DrawConvexPolygon :: (
    draw_list: *DrawList,
    points: []PathPoint,
    $get_color: (index: int, data: *void) -> RGBA8,
    get_color_data: *void,
    $get_tex_coords: (index: int, data: *void) -> Vec2f,
    get_tex_coords_data: *void,
    blur_size := 0.0
)
```

Draw a list of points as a filled convex polygon, with a callback function for the color and texture coordinates.

### DrawConvexPolygon {#drawconvexpolygon_135829219118880}
```jai
DrawConvexPolygon :: inline (
    draw_list: *DrawList,
    points: []PathPoint,
    color: RGBA8,
    blur_size := 0.0
)
```

Draw a list of points as a filled convex polygon.

### DrawLine {#drawline_135829219120336}
```jai
DrawLine :: inline (
    draw_list: *DrawList,
    start: Vec2f,
    end: Vec2f,
    thickness: float,
    color: RGBA8,
    blur_size := 0.0
)
```

Draw a line with optional blurring.

### DrawLine {#drawline_135829219120128}
```jai
DrawLine :: (
    draw_list: *DrawList,
    start: Vec2f,
    end: Vec2f,
    thickness: float,
    start_color: RGBA8,
    end_color: RGBA8,
    blur_size := 0.0
)
```

Draw a line with optional blurring.

### DrawNodeDefault {#drawnodedefault_135829219119504}
```jai
DrawNodeDefault :: (draw_list: *DrawList, node: *Node) -> bool
```

Default Node draw function.

**Returns:** True if the node has been drawn and children should be drawn, false otherwise (e.g. it's clipped).

### DrawNodes {#drawnodes_135829219119296}
```jai
DrawNodes :: (draw_list: *DrawList, node: *Node)
```

Draw a node hierarchy.

### DrawPolygonLine {#drawpolygonline_135829220271680}
```jai
DrawPolygonLine :: (
    draw_list: *DrawList,
    points: []PathPoint,
    closed: bool,
    thickness: float,
    color_start: RGBA8,
    color_end: RGBA8,
    blur_size := 0.0,
    blur_sides := LineSides.All
)
```

Draw a list of points as a line.

### DrawPolygonLine {#drawpolygonline_135829220271888}
```jai
DrawPolygonLine :: inline (
    draw_list: *DrawList,
    points: []PathPoint,
    closed: bool,
    thickness: float,
    color: RGBA8,
    blur_size := 0.0,
    blur_sides := LineSides.All
)
```

Draw a list of points as a line.

### DrawPolygonLine {#drawpolygonline_135829220271472}
```jai
DrawPolygonLine :: (
    draw_list: *DrawList,
    points: []PathPoint,
    closed: bool,
    thickness: float,
    $get_color: #type (index: int, data: *void) -> RGBA8,
    get_color_data: *void,
    blur_size := 0.0,
    blur_sides := LineSides.All
)
```

Draw a list of points as a line, with a callback function for the color.

### DrawRect {#drawrect_135829220290816}
```jai
DrawRect :: inline (
    draw_list: *DrawList,
    bounds: Vec4f,
    colors: BoxColors,
    corner_radiuses: Vec4f = .{0,0,0,0},
    uv_bounds: Vec4f = .{0,0,0,0},
    blur_size := 0.0
)
```

Draw a filled rounded rectangle with optional blurring and colors for each corner.

### DrawRect {#drawrect_135829220290608}
```jai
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
)
```

Draw a filled rounded rectangle with optional blurring and colors for each corner.

### DrawRect {#drawrect_135829220291024}
```jai
DrawRect :: inline (
    draw_list: *DrawList,
    bounds: Vec4f,
    color: RGBA8,
    corner_radiuses: Vec4f = .{0,0,0,0},
    uv_bounds: Vec4f = .{0,0,0,0},
    blur_size := 0.0
)
```

Draw a filled rounded rectangle with optional blurring.

### DrawRectOutline {#drawrectoutline_135829220290192}
```jai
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
)
```

Draw a rounded rectangle outline with optional blurring and colors for each corner.

### DrawRectOutline {#drawrectoutline_135829220289984}
```jai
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
)
```

Draw a rounded rectangle outline with optional blurring and colors for each corner.

### DrawRectOutline {#drawrectoutline_135829220290400}
```jai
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
)
```

Draw a rounded rectangle outline with optional blurring.

### DrawSDFGlyph {#drawsdfglyph_135829219119920}
```jai
DrawSDFGlyph :: (
    draw_list: *DrawList,
    bounds: Vec4f,
    color: RGBA8,
    uv_bounds: Vec4f,
    sdf_range: float,
    blur_amount := 0.0
)
```

Draw a rectangle textured via signed distance fields using the active texture.

### DrawSDFGlyph {#drawsdfglyph_135829219119712}
```jai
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
)
```

Draw a rectangle textured via signed distance fields using the active texture.

### DrawText {#drawtext_135829220272512}
```jai
DrawText :: inline (
    draw_list: *DrawList,
    font: *Font,
    position: Vec2f,
    size: float,
    text: string,
    color: RGBA8,
    effects: TextEffects = 0,
    blur_amount := 0.0
)
```

Draw unbounded text with certain effects.

### DrawTriangle {#drawtriangle_135829220271264}
```jai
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
)
```

Draw a triangle, with blurring on specified sides. Blurring specific edges is useful if you want to draw a polygon shape that is blurred/anti-aliased without visible seams between triangles.

### DrawTriangle {#drawtriangle_135829220271056}
```jai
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
)
```

Draw a triangle, with blurring on specified sides. Blurring specific edges is useful if you want to draw a polygon shape that is blurred/anti-aliased without visible seams between triangles.

### DrawWrappedText {#drawwrappedtext_135829220272304}
```jai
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
)
```

Draw wrapped text with certain effects.

### GenerateGaussianBlurKernel {#generategaussianblurkernel_135829219117216}
```jai
GenerateGaussianBlurKernel :: (kernel: []Vec2f, blur_size: float) -> int
```

Generate a gaussian blur kernel tailored for shader bilinear sampling.

**Returns:** Number of elements in the final kernel.

### GetCurrentClipBoxIndex {#getcurrentclipboxindex_135829219124080}
```jai
GetCurrentClipBoxIndex :: (draw_list: *DrawList) -> s32
```

### GetCurrentDrawCall {#getcurrentdrawcall_135829219124288}
```jai
GetCurrentDrawCall :: (draw_list: *DrawList) -> *DrawTrianglesCommand
```

### GetCurrentIndex {#getcurrentindex_135829219123248}
```jai
GetCurrentIndex :: inline (draw_list: *DrawList) -> u32
```

Get the index of the last pushed vertex.

### GetNumSegmentsForCircle {#getnumsegmentsforcircle_135829219120960}
```jai
GetNumSegmentsForCircle :: inline (radius: float, circle_ratio: float) -> int
```

Calculate the number of segments to draw an arc.

### InitDrawList {#initdrawlist_135829219124912}
```jai
InitDrawList :: (draw_list: *DrawList)
```

### IsClipped {#isclipped_135829219122000}
```jai
IsClipped :: (draw_list: *DrawList, bounds: Vec4f) -> bool
```

Test if the rectangle is clipped by the current clip box.

### PathCalcNormals {#pathcalcnormals_135829219118464}
```jai
PathCalcNormals :: (points: []PathPoint, closed: bool)
```

Calculate the normals of each PathPoint.

### PathPushArc {#pathpusharc_135829219117840}
```jai
PathPushArc :: (points: *[..]PathPoint, center: Vec2f, radius: float, start_angle: float, angle: float, num_segments := 0, use_table := true)
```

Populate an array of PathPoints with an arc.

### PathPushBezierCubic {#pathpushbeziercubic_135829219117424}
```jai
PathPushBezierCubic :: (path: *[..]PathPoint, p0: Vec2f, p1: Vec2f, p2: Vec2f, p3: Vec2f, num_segments := 0)
```

Populate an array of PathPoints with a cubic bezier curve.

### PathPushBezierQuadratic {#pathpushbezierquadratic_135829219117632}
```jai
PathPushBezierQuadratic :: (path: *[..]PathPoint, p0: Vec2f, p1: Vec2f, p2: Vec2f, num_segments := 0)
```

Populate an array of PathPoints with a quadratic bezier curve.

### PathPushRoundedRect {#pathpushroundedrect_135829219118256}
```jai
PathPushRoundedRect :: (points: *[..]PathPoint, bounds: Vec4f, corner_radiuses: Vec4f)
```

Populate an array of PathPoints with a rounded rectangle.

### PopClipBox {#popclipbox_135829219122208}
```jai
PopClipBox :: (draw_list: *DrawList)
```

Pop the current clip box.

### PushClipBox {#pushclipbox_135829219122416}
```jai
PushClipBox :: (draw_list: *DrawList, bounds: Vec4f, corner_radiuses: Vec4f = .{}, global := false)
```

Push a new clip box.

### PushDisableClipBox {#pushdisableclipbox_135829219122624}
```jai
PushDisableClipBox :: inline (draw_list: *DrawList)
```

Push a new clip box index that disables clipping.

### PushDrawCall {#pushdrawcall_135829219121792}
```jai
PushDrawCall :: (draw_list: *DrawList) -> *DrawTrianglesCommand
```

Push a new DrawTriangles command. Copies the texture of the previous DrawTriangles command.

**Returns:** The new DrawTriangles command

### PushIndex {#pushindex_135829219123040}
```jai
PushIndex :: inline (draw_list: *DrawList, value: u32)
```

Push a new index. Contains additional code that manipulates draw calls, when pushing a lot of indices consider using PushIndices.

See also:
* PushIndices

### PushIndices {#pushindices_135829219122832}
```jai
PushIndices :: (draw_list: *DrawList, count: u32) -> []u32
```

Push one or more indices.

**Returns:** An array of indices to be modified. Can be invalidated by later calls to PushIndex and PushIndices.

### PushVertex {#pushvertex_135829219123456}
```jai
PushVertex :: inline (draw_list: *DrawList) -> *Vertex
```

Push a new vertex into the DrawList. Warning: this can invalidate pointers returned by previous calls to PushVertex. Make sure to reserve enough vertices using ReserveVertices when you need to manipulate multiple consecutive vertices.

### ReserveVertices {#reservevertices_135829219123664}
```jai
ReserveVertices :: (draw_list: *DrawList, count: int)
```

Preallocate a number of vertices.

### SampleCosSinTable {#samplecossintable_135829219118048}
```jai
SampleCosSinTable :: (angle: float) -> Vec2f
```

Sample a pre-filled table of (cos(angle), sin(angle)) values.

### SetTexture {#settexture_135829219121376}
```jai
SetTexture :: (draw_list: *DrawList, texture: TextureHandle, has_white_px: bool = false) -> previous: DrawCommandTexture
```

Set the current texture of the DrawList. Pushes a new command if the previous texture is different, unless it is null and the new texture embeds a white pixel at (0,0), or the previous texture embeds a white pixel and the new texture is null.

### SetTexture {#settexture_135829219121168}
```jai
SetTexture :: (draw_list: *DrawList, texture: DrawCommandTexture) -> previous: DrawCommandTexture
```

Set the current texture of the DrawList. Pushes a new command if the previous texture is different, unless it is null and the new texture embeds a white pixel at (0,0), or the previous texture embeds a white pixel and the new texture is null.

