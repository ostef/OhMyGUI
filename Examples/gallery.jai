g_widgets_gallery_opened := true;

g_disabled: bool;

g_toggle_value: bool;

ButtonsGallery :: (parent: *OMG.Node) {
    buttons := OMG.GetNode(parent);
    OMG.SetSize(buttons, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(buttons, .LeftToRight);
    OMG.SetChildGap(buttons, 6);

    OMG.Button(buttons, "Press Me!");
    OMG.Button(buttons, "Accent Button", style=OMG.GetStyle("button_accent", OMG.ButtonStyle));
    OMG.Button(buttons, "Positive Button", style=OMG.GetStyle("button_positive", OMG.ButtonStyle));
    OMG.Button(buttons, "Negative Button", style=OMG.GetStyle("button_negative", OMG.ButtonStyle));

    OMG.Toggle(parent, "Toggle Me!", *g_toggle_value);
}

g_sliders_data_type: enum {
    Float32;
    Float64;
    Int8;
    Int16;
    Int32;
    Int64;
    UInt8;
    UInt16;
    UInt32;
    UInt64;
} = .Int8;
g_sliders_axis := OMG.Axis.X;

SliderValues :: struct(T: Type) {
    min := #run OMG.MinValue(T);
    max := #run OMG.MaxValue(T);
    step := #run OMG.DefaultStep(T);
    value: T;
}

g_slider_float32: SliderValues(float32);
g_slider_float64: SliderValues(float64);
g_slider_s8: SliderValues(s8);
g_slider_s16: SliderValues(s16);
g_slider_s32: SliderValues(s32);
g_slider_s64: SliderValues(s64);
g_slider_u8: SliderValues(u8);
g_slider_u16: SliderValues(u16);
g_slider_u32: SliderValues(u32);
g_slider_u64: SliderValues(u64);

g_roboto_extended_font: *OMG.Font;
g_lora_font: *OMG.Font;
g_text_font: *OMG.Font;
g_text_size: u8 = 14;
g_text_effects: OMG.TextEffects;
g_text_flags := OMG.TextFlags.Wrap | .Justify;
g_text_language: enum {
    English;
    French;
    Spanish;
    Italian;
    German;
    Russian;
    Arabic;
    Greek;
}

g_color_value := OMG.Vec4f.{1,1,1,1};

Entity :: struct {
    id: int;
    name: string;
    type: string;
    visible: bool;
}

g_entity_table: [..]Entity;
g_table_flags: OMG.TableFlags;

SortEntities :: (params: *OMG.TableSortParams) {
    #import "Sort";
    #import "String";

    for params.column_params {
        if it.str_id == {
        case "id";
            if it.direction == .Ascending {
                quick_sort(g_entity_table, (a, b) => a.id - b.id);
            } else {
                quick_sort(g_entity_table, (a, b) => b.id - a.id);
            }
        case "name";
            if it.direction == .Ascending {
                quick_sort(g_entity_table, (a, b) => compare(a.name, b.name));
            } else {
                quick_sort(g_entity_table, (a, b) => -compare(a.name, b.name));
            }
        case "type";
            if it.direction == .Ascending {
                quick_sort(g_entity_table, (a, b) => compare(a.type, b.type));
            } else {
                quick_sort(g_entity_table, (a, b) => -compare(a.type, b.type));
            }
        }
    }

    if params.column_params.count == 0 {
        quick_sort(g_entity_table, (a, b) => a.id - b.id);
    }

    params.modified = false;
}

FillEntities :: () {
    Random :: #import "Random";

    RandomName :: () -> string {
        Names :: string.[
            "",
            "Enemy",
            "Wall",
            "Floor",
            "Tree",
            "Rock",
            "Foliage",
            "Light",
        ];

        index := Random.random_get() % Names.count;
        suffix := Random.random_get() % 100;

        return ifx suffix > 0 && index > 0 then sprint("%.%", Names[index], suffix) else Names[index];
    }

    RandomType :: () -> string {
        Types :: string.[
            "Static Mesh",
            "Skinned Mesh",
            "Point Light",
            "Directional Light",
            "Spot Light",
            "Particle Emitter",
        ];

        index := Random.random_get() % Types.count;

        return Types[index];
    }

    for i: 0..100 {
        e := array_add(*g_entity_table);
        e.id = i + 1;
        e.name = RandomName();
        e.type = RandomType();
        e.visible = Random.random_get_zero_to_one() > 0.5;
    }
}

Pangrams :: string.[
    // English
    "Pack my box with five dozen liquor jugs.",
    // French
    "Les naïfs ægithales hâtifs d'Aÿ pondant à Noël où il gèle sont sûrs d'être déçus en voyant leurs drôles d'œufs abîmés.",
    // Spanish
    "El veloz murciélago hindú comía feliz cardillo y kiwi. La cigüeña tocaba el saxofón detrás del palenque de paja.",
    // Italian
    "Quel vituperabile xenofobo zelante assaggia il whisky ed esclama: alleluja!",
    // German
    "Victor jagt zwölf Boxkämpfer quer über den großen Sylter Deich.",
    // Russian
    "Съешь ещё этих мягких французских булок, да выпей же чаю", // 0x400 - 0x4ff
    // Arabic
    "نص حكيم له سر قاطع وذو شأن عظيم مكتوب على ثوب أخضر ومغلف بجلد أزرق", // 0x600 - 0x6ff
    // Greek
    "Ξεσκεπάζω την ψυχοφθόρα σας βδελυγμία",
];

Lorem_Ipsum :: "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.";

Lorem_Ipsum1 :: "Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam, eaque ipsa quae ab illo inventore veritatis et quasi architecto beatae vitae dicta sunt explicabo. Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia consequuntur magni dolores eos qui ratione voluptatem sequi nesciunt. Neque porro quisquam est, qui dolorem ipsum quia dolor sit amet, consectetur, adipisci velit, sed quia non numquam eius modi tempora incidunt ut labore et dolore magnam aliquam quaerat voluptatem. Ut enim ad minima veniam, quis nostrum exercitationem ullam corporis suscipit laboriosam, nisi ut aliquid ex ea commodi consequatur? Quis autem vel eum iure reprehenderit qui in ea voluptate velit esse quam nihil molestiae consequatur, vel illum qui dolorem eum fugiat quo voluptas nulla pariatur?";

Lorem_Ipsum2 :: "At vero eos et accusamus et iusto odio dignissimos ducimus qui blanditiis praesentium voluptatum deleniti atque corrupti quos dolores et quas molestias excepturi sint occaecati cupiditate non provident, similique sunt in culpa qui officia deserunt mollitia animi, id est laborum et dolorum fuga. Et harum quidem rerum facilis est et expedita distinctio. Nam libero tempore, cum soluta nobis est eligendi optio cumque nihil impedit quo minus id quod maxime placeat facere possimus, omnis voluptas assumenda est, omnis dolor repellendus. Temporibus autem quibusdam et aut officiis debitis aut rerum necessitatibus saepe eveniet ut et voluptates repudiandae sint et molestiae non recusandae. Itaque earum rerum hic tenetur a sapiente delectus, ut aut reiciendis voluptatibus maiores alias consequatur aut perferendis doloribus asperiores repellat.";

Lorem_Ipsum3 :: "Proin sagittis quis risus et venenatis. Nulla blandit nulla ac pretium dignissim. Integer viverra ligula in augue maximus malesuada. Cras non elit sed lacus pulvinar imperdiet vitae quis ipsum. Maecenas bibendum vel lectus sit amet auctor. Pellentesque lobortis fringilla pulvinar. Maecenas vel sapien ac eros tempor fermentum. Suspendisse maximus risus sed magna ullamcorper, vitae convallis eros iaculis. Nullam placerat sapien eu lorem rhoncus, a elementum ligula ultricies. Aliquam fringilla metus justo, et commodo felis condimentum vitae. Sed maximus pretium sollicitudin. Praesent a odio eget ex pulvinar euismod. Nunc gravida lectus vitae porta varius. Cras gravida libero vitae dolor malesuada convallis. Etiam eget iaculis tortor. Donec tristique ligula ac maximus congue. ";

g_text_input_flags: OMG.TextInputFlags;

g_grid_num_items := 10;

g_tab1_opened := true;
g_tab2_opened := true;
g_tab3_opened := true;
g_tab4_opened := true;

g_tree_node_flags: enum_flags {
    NoIndent :: OMG.TreeNodeFlags.NoIndent;
    OpenOnArrowClick :: OMG.TreeNodeFlags.OpenOnArrowClick;
    OpenOnDoubleClick :: OMG.TreeNodeFlags.OpenOnDoubleClick;
}

InitGallery :: () {
    config: OMG.FontConfig;
    config.glyph_ranges = .[
        .{0x20, 0x7f}, // ASCII
        .{0xa0, 0x24f}, // Latin
        .{0x20A0, 0x20CF}, // Currency symbols
        .{0x400, 0x4ff}, // Russian
        .{0x600, 0x6ff}, // Arabic
        .{0x370, 0x3ff}, // Greek
        .{0x1f00, 0x1fff}, // Greek extended
    ];
    config.atlas_width = 2048;
    config.atlas_height = 2048;

    g_roboto_extended_font = OMG.LoadFontFromMemory("Roboto-Regular", OMG.Roboto_Regular, config);
    g_lora_font = OMG.LoadFontFromFile("Assets/Lora-Regular.ttf", config);

    g_text_font = g_roboto_extended_font;
}

SlidersGallery :: (parent: *OMG.Node, axis: OMG.Axis, values: *SliderValues) {
    SlidersGallery(parent, axis, *values.value, *values.min, *values.max, *values.step);
}

SlidersGallery :: (parent: *OMG.Node, axis: OMG.Axis, value: *$T, min: *T, max: *T, step: *T) {
    min_max_step_container := OMG.LabelAndContent(parent, "Min, Max, Step");
    OMG.NumberInput(min_max_step_container, min, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));
    OMG.NumberInput(min_max_step_container, max, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));
    OMG.NumberInput(min_max_step_container, step, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));

    container := OMG.GetNode(parent);
    OMG.SetChildGap(container, parent.child_gap);
    if axis == .X {
        OMG.SetLayout(container, .TopToBottom);
        OMG.SetSize(container, OMG.SizeFill(), OMG.SizeFit());

        OMG.HorizontalSeparatorText(container, "Normal");
        OMG.Slider(container, value, min.*, max.*, step.*, axis=axis);

        OMG.HorizontalSeparatorText(container, "Knob style");
        OMG.KnobSlider(container, value, min.*, max.*, step.*, axis=axis);

        OMG.HorizontalSeparatorText(container, "Fill style");
        OMG.FillSlider(container, value, min.*, max.*, step.*, axis=axis);
    } else {
        OMG.SetLayout(container, .LeftToRight);
        OMG.SetSize(container, OMG.SizeFill(), OMG.SizePx(300));

        normal := OMG.GetNode(container);
        OMG.SetLayout(normal, .TopToBottom);
        OMG.SetSize(normal, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(normal, 0.5, 0);

        OMG.HorizontalSeparatorText(normal, "Normal");
        OMG.Slider(normal, value, min.*, max.*, step.*, axis=axis);

        knob := OMG.GetNode(container);
        OMG.SetLayout(knob, .TopToBottom);
        OMG.SetSize(knob, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(knob, 0.5, 0);

        OMG.HorizontalSeparatorText(knob, "Knob style");
        OMG.KnobSlider(knob, value, min.*, max.*, step.*, axis=axis);

        fill := OMG.GetNode(container);
        OMG.SetLayout(fill, .TopToBottom);
        OMG.SetSize(fill, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(fill, 0.5, 0);

        OMG.HorizontalSeparatorText(fill, "Fill style");
        OMG.FillSlider(fill, value, min.*, max.*, step.*, axis=axis);
    }
}

WidgetsGallery :: (parent: *OMG.Node) {
    OMG.SetLayout(parent, .TopToBottom);
    OMG.SetChildGap(parent, 6);

    disable_container := OMG.LabelAndContent(parent, "Disable All");
    OMG.Checkbox(disable_container, *g_disabled);

    OMG.PushDisabled(g_disabled);
    defer OMG.PopDisabled();

    scroll_view := OMG.Container(parent, OMG.SizeFill(), OMG.SizeFill(), flags=.NoBackground | .ScrollY | .ScrollbarY);

    buttons := OMG.CollapsingHeader(scroll_view, "Buttons");
    if buttons {
        buttons.padding.x += 4;
        buttons.padding.z += 4;

        ButtonsGallery(buttons);
    }

    text := OMG.CollapsingHeader(scroll_view, "Text");
    if text {
        language := OMG.LabelAndContent(text, "Language");
        OMG.EnumCombo(language, *g_text_language);

        if !g_text_font {
            g_text_font = OMG.GetStyle("text", OMG.TextStyle).font;
        }

        font := OMG.LabelAndContent(text, "Font");
        fonts_menu := OMG.ComboMenu(font, ifx g_text_font then g_text_font.name else "None");
        if fonts_menu {
            menu_style := OMG.GetStyle("combo", OMG.ComboStyle);
            selected: *OMG.Font;
            for :OMG.Fonts context.omg {
                OMG.PushID(OMG.GetID(it_index));
                defer OMG.PopID();

                if OMG.MenuItem(fonts_menu, it.name, selected=it == g_text_font, style=*menu_style.item) {
                    selected = it;
                }
            }

            if selected {
                g_text_font = selected;
            }
        }

        flags := OMG.LabelAndContent(text, "Flags & Effects");
        OMG.EnumCombo(flags, *g_text_flags);
        OMG.EnumCombo(flags, *g_text_effects);

        size := OMG.LabelAndContent(text, "Size");
        OMG.IntInput(size, *g_text_size, 3, 100, 1);

        OMG.Spacing(text, 10);

        _, _, text_node := OMG.ClickableText(text, "%", Pangrams[g_text_language]);
        OMG.SetSize(text_node, OMG.SizeFill(), OMG.SizeFit());

        text_node.text_size = g_text_size;
        text_node.font_id = ifx g_text_font then g_text_font.id;
        text_node.flags |= xx g_text_flags;
        text_node.styling_flags |= OMG.GetNodeStylingFlags(g_text_effects);

        text_node = OMG.Text(text, "%", Lorem_Ipsum);
        OMG.SetSize(text_node, OMG.SizeFill(), OMG.SizeFit());

        text_node.text_size = g_text_size;
        text_node.font_id = ifx g_text_font then g_text_font.id;
        text_node.flags |= xx g_text_flags;
        text_node.styling_flags |= OMG.GetNodeStylingFlags(g_text_effects);
    }

    text_inputs := OMG.CollapsingHeader(scroll_view, "Text Inputs");
    if text_inputs {
        OMG.SetLayout(text_inputs, .LeftToRight);
        OMG.TextInput(text_inputs, flags=g_text_input_flags);

        flags := OMG.LabelAndContent(text_inputs, "Flags");
        OMG.EnumCombo(flags, *g_text_input_flags);
    }

    sliders := OMG.CollapsingHeader(scroll_view, "Sliders");
    if sliders {
        sliders.padding.x += 4;
        sliders.padding.z += 4;

        data_type_container := OMG.LabelAndContent(sliders, "Type");
        OMG.EnumCombo(data_type_container, *g_sliders_data_type);

        axis := OMG.LabelAndContent(sliders, "Axis");
        OMG.EnumCombo(axis, *g_sliders_axis);

        if #complete g_sliders_data_type == {
        case .Float32;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_float32);
        case .Float64;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_float64);
        case .Int8;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_s8);
        case .Int16;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_s16);
        case .Int32;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_s32);
        case .Int64;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_s64);
        case .UInt8;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_u8);
        case .UInt16;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_u16);
        case .UInt32;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_u32);
        case .UInt64;
            SlidersGallery(sliders, g_sliders_axis, *g_slider_u64);
        }
    }

    trees := OMG.CollapsingHeader(scroll_view, "Trees");
    if trees {
        flags := OMG.LabelAndContent(trees, "Flags");
        OMG.EnumCombo(flags, *g_tree_node_flags);

        tree1 := OMG.TreeNode(trees, "1", flags=.OpenByDefault | xx g_tree_node_flags);
        if tree1 {
            tree1_1 := OMG.TreeNode(tree1, "1.1", flags=xx g_tree_node_flags);
            if tree1_1 {
                OMG.TreeNode(tree1_1, "1.1.1", .Leaf | xx g_tree_node_flags);
            }

            OMG.TreeNode(tree1, "1.2", .Leaf | xx g_tree_node_flags);
        }

        tree2 := OMG.TreeNode(trees, "2", flags=xx g_tree_node_flags);
        if tree2 {
            tree2_1 := OMG.TreeNode(tree2, "2.1", flags=xx g_tree_node_flags);
            if tree2_1 {
                OMG.TreeNode(tree2_1, "2.1.1", .Leaf | xx g_tree_node_flags);
            }

            OMG.TreeNode(tree2, "2.2", .Leaf | xx g_tree_node_flags);
        }

        InfiniteTreeNode :: (parent: *OMG.Node) {
            tree := OMG.TreeNode(parent, "Infinity Tree", flags=xx g_tree_node_flags);
            if tree {
                InfiniteTreeNode(tree);
            }
        }

        InfiniteTreeNode(trees);
    }

    tables := OMG.CollapsingHeader(scroll_view, "Tables");
    if tables {
        if g_entity_table.count == 0 {
            FillEntities();
        }

        flags := OMG.LabelAndContent(tables, "Flags");
        OMG.EnumCombo(flags, *g_table_flags);

        table := OMG.Table(tables, g_table_flags);

        if !g_table_flags & .FitContent {
            OMG.SetHeight(table, OMG.SizePx(500));
        }

        OMG.TableAddColumn(table, "ID", "id", OMG.SizeFill(0.2), flags=.Sortable);
        OMG.TableAddColumn(table, "Name", "name", OMG.SizeFill(0.4), flags=.Sortable);
        OMG.TableAddColumn(table, "Type", "type", OMG.SizeFill(0.4), flags=.Sortable);
        OMG.TableAddColumn(table, "Visible", "visible", OMG.SizePx(40));
        OMG.TableHeadersRow(table);

        sort_params := OMG.GetTableSortParams(table);
        if sort_params && sort_params.modified {
            SortEntities(sort_params);
        }

        for * g_entity_table {
            cell := OMG.TableNextRow(table);

            OMG.Text(cell, "%", it.id);

            cell = OMG.TableNextColumn(table);

            if it.name {
                OMG.Text(cell, "%", it.name);
            } else {
                text := OMG.Text(cell, "Unnamed");
                OMG.SetAlpha(*text.text_color, 0.5);
            }

            cell = OMG.TableNextColumn(table);

            OMG.Text(cell, "%", it.type);

            cell = OMG.TableNextColumn(table);
            OMG.Checkbox(cell, *it.visible, 15);
        }
    }

    grids := OMG.CollapsingHeader(scroll_view, "Grids");
    if grids {
        grid := OMG.GridView(grids, .{70, 90}, g_grid_num_items + 1);
        for i: 0..g_grid_num_items - 1 {
            cell := OMG.GridViewNextItem(grid);
            if !cell {
                continue;
            }

            OMG.SetPadding(cell, 2, 2);

            node := OMG.GetNode(cell);
            OMG.SetSize(node, OMG.SizeFill(), OMG.SizeFill());
            OMG.SetCornerRadius(node, 4);
            OMG.SetFillColor(node, OMG.SetAlpha(0xffffffff, 0.3));
            OMG.SetChildAlign(node, 0.5, 0.5);

            OMG.Text(node, "Item %", i);
        }

        cell := OMG.GridViewNextItem(grid);
        if cell {
            OMG.SetPadding(cell, 2, 2);

            add_item, add_item_btn := OMG.Button(cell, OMG.SizeFill(), OMG.SizeFill());
            OMG.Text(add_item_btn, "+");

            if add_item {
                g_grid_num_items += 1;
            }
        }
    }

    tabs := OMG.CollapsingHeader(scroll_view, "Tabs");
    if tabs {
        tab_bar := OMG.TabBar(tabs, "tabs_gallery");

        if OMG.Tab(tab_bar, "One", "one", *g_tab1_opened) {
            OMG.Text(tabs, Lorem_Ipsum, flags=.Wrap | .Justify);
        }

        if OMG.Tab(tab_bar, "Two", "two", *g_tab2_opened) {
            OMG.Text(tabs, Lorem_Ipsum1, flags=.Wrap | .Justify);
        }

        if OMG.Tab(tab_bar, "Three", "three", *g_tab3_opened) {
            OMG.Text(tabs, Lorem_Ipsum2, flags=.Wrap | .Justify);
        }

        if OMG.Tab(tab_bar, "Four", "four", *g_tab4_opened) {
            OMG.Text(tabs, Lorem_Ipsum3, flags=.Wrap | .Justify);
        }

        if OMG.ClickableText(tabs, "Open All Tabs") {
            g_tab1_opened = true;
            g_tab2_opened = true;
            g_tab3_opened = true;
            g_tab4_opened = true;
        }
    }

    color := OMG.CollapsingHeader(scroll_view, "Color");
    if color {
        container := OMG.GetNode(color);
        OMG.SetSize(container, OMG.SizeFill(), OMG.SizePx(400));

        OMG.ColorPicker(container, *g_color_value);
    }
}

WidgetsGallerySubwindow :: (window: *OMG.Window) {
    subwindow, subwindow_menu_container := OMG.Subwindow(window, "Widgets Gallery", "widgets_gallery", initial_size=.{500,600}, opened=*g_widgets_gallery_opened);
    if subwindow {
        menu_bar := OMG.MenuBar(subwindow_menu_container, "menu_bar");
        file := OMG.Menu(menu_bar, "File");
        if file {
            new := OMG.Menu(file, "New");
            if new {
                OMG.MenuItem(new, "Document");
                OMG.MenuItem(new, "Folder");
            }

            if OMG.MenuItem(file, "Toggle Me!", selected=g_toggle_value) {
                g_toggle_value = !g_toggle_value;
            }

            OMG.MenuItem(file, "Open");
            OMG.MenuItem(file, "Save");
            OMG.MenuItem(file, "Save As");
            OMG.MenuItem(file, "Save All");

            InfiniteMenu :: (parent: *OMG.Node) {
                menu := OMG.Menu(parent, "Infinite");
                if menu {
                    InfiniteMenu(menu);
                }
            }

            InfiniteMenu(file);
        }

        OMG.PushDisabled(true);
        OMG.MenuItem(menu_bar, "Disabled");
        OMG.PopDisabled();

        WidgetsGallery(subwindow);
    }
}
