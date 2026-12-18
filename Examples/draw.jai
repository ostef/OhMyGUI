g_rect_size := OMG.Vec2f.{100, 100};
g_rect_color: OMG.RGBA8 = 0xffffffff;
g_rect_corner_radiuses: OMG.Vec4f;
g_rect_blur := 0.0;
g_rect_outline_blur_sides := OMG.LineSides.All;
g_rect_outline_thickness := 10.0;
g_rect_outline_edges := OMG.RectEdges.All;
g_drawing_examples_opened := true;

DrawingExamplesSubwindow :: (window: *OMG.Window) {
    subwindow := OMG.Subwindow(window, "Drawing", "drawing", initial_size=.{500,600}, opened=*g_drawing_examples_opened);
    if !subwindow {
        return;
    }

    aa_margin := OMG.LabelAndContent(subwindow, "Anti-Aliasing Margin");
    OMG.FloatInput(aa_margin, *context.omg.anti_alias_margin, 0, 5, 0.1);

    global_resolution := OMG.LabelAndContent(subwindow, "Polygon Resolution");
    OMG.FloatInput(global_resolution, *context.omg.global_polygon_resolution, 0.1, 2, 0.1);

    rect_example := OMG.CollapsingHeader(subwindow, "Rect");
    if rect_example {
        corner_radiuses := OMG.LabelAndContent(rect_example, "Corner Radiuses");
        OMG.FloatInput(corner_radiuses, *g_rect_corner_radiuses.x, 0, 1000, 1);
        OMG.FloatInput(corner_radiuses, *g_rect_corner_radiuses.y, 0, 1000, 1);
        OMG.FloatInput(corner_radiuses, *g_rect_corner_radiuses.z, 0, 1000, 1);
        OMG.FloatInput(corner_radiuses, *g_rect_corner_radiuses.w, 0, 1000, 1);

        blur := OMG.LabelAndContent(rect_example, "Blur");
        OMG.FloatInput(blur, *g_rect_blur, 0, 1000, 1);

        color := OMG.LabelAndContent(rect_example, "Color");
        OMG.ColorInput(color, *g_rect_color);

        container := OMG.GetNode(rect_example);
        OMG.SetSize(container, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetChildAlign(container, 0.5, 0.5);

        rect := OMG.GetNode(container);
        OMG.SetSize(rect, OMG.SizePx(g_rect_size.x + 2 * g_rect_blur), OMG.SizePx(g_rect_size.y + 2 * g_rect_blur));
        OMG.SetDraw(rect, (draw_list: *OMG.DrawList, node: *OMG.Node) -> bool {
            if OMG.IsClipped(draw_list, node.rect) {
                return false;
            }

            center := (node.rect.zw + node.rect.xy) * 0.5;
            bounds := OMG.Vec4f.{xy=center - g_rect_size * 0.5, zw=center + g_rect_size * 0.5};

            OMG.DrawRect(draw_list, bounds, g_rect_color, g_rect_corner_radiuses, blur_size=g_rect_blur);

            return true;
        });
    }

    rect_outline := OMG.CollapsingHeader(subwindow, "Rect Outline");
    if rect_outline {
        corner_radiuses := OMG.LabelAndContent(rect_outline, "Corner Radiuses");
        OMG.FloatInput(corner_radiuses, *g_rect_corner_radiuses.x, 0, 1000, 1);
        OMG.FloatInput(corner_radiuses, *g_rect_corner_radiuses.y, 0, 1000, 1);
        OMG.FloatInput(corner_radiuses, *g_rect_corner_radiuses.z, 0, 1000, 1);
        OMG.FloatInput(corner_radiuses, *g_rect_corner_radiuses.w, 0, 1000, 1);

        thickness := OMG.LabelAndContent(rect_outline, "Thickness");
        OMG.FloatInput(thickness, *g_rect_outline_thickness, 0, 1000, 1);

        blur_sides := OMG.LabelAndContent(rect_outline, "Blur Sides");
        OMG.EnumCombo(blur_sides, *g_rect_outline_blur_sides);

        blur := OMG.LabelAndContent(rect_outline, "Blur");
        OMG.FloatInput(blur, *g_rect_blur, 0, 1000, 1);

        edges := OMG.LabelAndContent(rect_outline, "Edges");
        OMG.EnumCombo(edges, *g_rect_outline_edges);

        color := OMG.LabelAndContent(rect_outline, "Color");
        OMG.ColorInput(color, *g_rect_color);

        container := OMG.GetNode(rect_outline);
        OMG.SetSize(container, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetChildAlign(container, 0.5, 0.5);

        rect := OMG.GetNode(container);
        outer_blur := ifx g_rect_outline_blur_sides & .Exterior then g_rect_blur else 0.0;
        OMG.SetSize(rect, OMG.SizePx(g_rect_size.x + 2 * outer_blur), OMG.SizePx(g_rect_size.y + 2 * outer_blur));
        OMG.SetDraw(rect, (draw_list: *OMG.DrawList, node: *OMG.Node) -> bool {
            if OMG.IsClipped(draw_list, node.rect) {
                return false;
            }

            center := (node.rect.zw + node.rect.xy) * 0.5;
            bounds := OMG.Vec4f.{xy=center - g_rect_size * 0.5, zw=center + g_rect_size * 0.5};

            OMG.DrawRectOutline(draw_list, bounds, g_rect_color, g_rect_outline_thickness, g_rect_corner_radiuses, blur_size=g_rect_blur, blur_sides=g_rect_outline_blur_sides, edges=g_rect_outline_edges);

            return true;
        });
    }
}
