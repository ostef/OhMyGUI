g_layout_demo: struct {
    opened := true;

    layout_mode := OMG.LayoutMode.LeftToRight;
    padding := OMG.Vec2b.{20,20};
    child_gap: s8 = 10;
    child_align := OMG.Vec2f.{0.5,0.5};
    child_padding := OMG.Vec2b.{20,20};
    size: OMG.Size2D = .{
        .{kind=.FillParent, value=1},
        .{kind=.FitChildren},
    };
    min_size := OMG.Vec2f.{0, 0};
    max_size := OMG.Vec2f.{10000, 10000};
    min_width_fit := false;
    min_height_fit := false;
    max_width_fit := false;
    max_height_fit := false;
}

SizeInput :: (parent: *OMG.Node, size: *OMG.Size1D, min: *float, max: *float, min_fit: *bool, max_fit: *bool, location := #caller_location) {
    OMG.PushID(OMG.GetID(location));
    defer OMG.PopID();

    if OMG.EnumCombo(parent, *size.kind) {
        if size.kind == {
        case .Pixels;
            size.value = 50;
        case .ParentPercent;
            size.value = 0.1;
        case .FillParent;
            size.value = 1;
        }
    }

    if size.kind == .Pixels {
        OMG.FloatInput(parent, *size.value, 0, 10000, 1, suffix="px");
    } else if size.kind == .ParentPercent {
        OMG.FloatInputPercent(parent, *size.value, suffix="%");
    }

    min_container := OMG.LabelAndContent(parent, "Min", label_width=OMG.SizeFit());
    OMG.FloatInput(min_container, min, 0, 10000, 1, suffix="px");
    OMG.Checkbox(OMG.LabelAndContent(min_container, "Fit", label_width=OMG.SizeFit()), min_fit);

    max_container := OMG.LabelAndContent(parent, "Max", label_width=OMG.SizeFit());
    OMG.FloatInput(max_container, max, 0, 10000, 1, suffix="px");
    OMG.Checkbox(OMG.LabelAndContent(max_container, "Fit", label_width=OMG.SizeFit()), max_fit);
}

LayoutDemo :: (window: *OMG.Window) {
    using g_layout_demo;

    w, h := OMG.GetWindowSize(window);

    subwindow := OMG.Subwindow(window, "Layout", "layout", opened=*opened, initial_size=.{w * 0.9, h * 0.9});
    if !subwindow {
        return;
    }

    container := HorizontalContainer(subwindow);
    prev_layout_mode := layout_mode;
    if OMG.EnumCombo(OMG.LabelAndContent(container, "Layout Mode", label_width=OMG.SizeFit()), *layout_mode) {
        if layout_mode != .None && OMG.GetLayoutAxis(prev_layout_mode) != OMG.GetLayoutAxis(layout_mode) {
            swap(*child_align.x, *child_align.y);
            swap(*child_padding.x, *child_padding.y);
            swap(*size.x, *size.y);
            swap(*min_size.x, *min_size.y);
            swap(*max_size.x, *max_size.y);
            swap(*min_width_fit, *min_height_fit);
            swap(*max_width_fit, *max_height_fit);
        }
    }

    if subwindow.size.x < 400 {
        container = HorizontalContainer(subwindow);
    }

    align_container := OMG.LabelAndContent(container, "Align", label_width=OMG.SizeFit());
    OMG.FloatInputPercent(align_container, *child_align.x, prefix="X", suffix="%");
    OMG.FloatInputPercent(align_container, *child_align.y, prefix="Y", suffix="%");

    if subwindow.size.x < 600 {
        container = HorizontalContainer(subwindow);
    }

    padding_container := OMG.LabelAndContent(container, "Padding", label_width=OMG.SizeFit());
    OMG.IntInput(padding_container, *padding.x, OMG.MinValue(s8), OMG.MaxValue(s8), prefix="X", suffix="px");
    OMG.IntInput(padding_container, *padding.y, OMG.MinValue(s8), OMG.MaxValue(s8), prefix="Y", suffix="px");

    if subwindow.size.x < 800 {
        container = HorizontalContainer(subwindow);
    }

    OMG.IntInput(OMG.LabelAndContent(container, "Gap", label_width=OMG.SizeFit()), *child_gap, OMG.MinValue(s8), OMG.MaxValue(s8), suffix="px");

    OMG.Spacing(subwindow, 15);

    container = HorizontalContainer(subwindow);
    OMG.SetMaxWidth(container, 350);

    child_padding_container := OMG.LabelAndContent(container, "Child Padding", label_width=OMG.SizeFit());
    OMG.IntInput(child_padding_container, *child_padding.x, OMG.MinValue(s8), OMG.MaxValue(s8), prefix="X", suffix="px");
    OMG.IntInput(child_padding_container, *child_padding.y, OMG.MinValue(s8), OMG.MaxValue(s8), prefix="Y", suffix="px");

    container = HorizontalContainer(subwindow);
    SizeInput(OMG.LabelAndContent(container, "Width", label_width=OMG.SizeFit()), *size.x, *min_size.x, *max_size.x, *min_width_fit, *max_width_fit);

    if subwindow.size.x < 1100 {
        container = HorizontalContainer(subwindow);
    }

    SizeInput(OMG.LabelAndContent(container, "Height", label_width=OMG.SizeFit()), *size.y, *min_size.y, *max_size.y, *min_height_fit, *max_height_fit);

    OMG.Spacing(subwindow, 15);

    content := OMG.Container(subwindow, OMG.SizeFill(), OMG.SizeFill());
    OMG.SetLayout(content, layout_mode);
    OMG.SetPadding(content, padding.x, padding.y);
    OMG.SetChildAlign(content, child_align);
    OMG.SetChildGap(content, child_gap);

    button_style := OMG.GetStyle("button_accent", OMG.ButtonStyle);
    for i: 0..4 {
        OMG.PushID(OMG.GetID(i));
        defer OMG.PopID();

        node := OMG.GetNode(content);
        OMG.SetSize(node, size);
        OMG.SetMinWidth(node, min_size.x);
        OMG.SetMinWidthFit(node, min_width_fit);
        OMG.SetMaxWidth(node, max_size.x);
        OMG.SetMaxWidthFit(node, max_width_fit);
        OMG.SetMinHeight(node, min_size.y);
        OMG.SetMinHeightFit(node, min_height_fit);
        OMG.SetMaxHeight(node, max_size.y);
        OMG.SetMaxHeightFit(node, max_height_fit);
        OMG.SetFillColors(node, button_style.normal.background.fill_colors);
        OMG.SetCornerRadius(node, 5);
        OMG.SetOuterShadowSize(node, 10);
        OMG.SetOuterShadowOpacity(node, 0.3);
        OMG.SetChildAlign(node, 0.5, 0.5);
        OMG.SetPadding(node, child_padding.x, child_padding.y);
        OMG.SetLayout(node, .TopToBottom);

        OMG.Text(node, "Node %", i, style=*button_style.normal.text);
    }
}

g_widgets_demo: struct {
    opened := true;
    disable_all_widgets: bool;

    selectables: struct {
        selected_fruits: [#run type_info(Fruit).values.count]bool;
        single_fruit: Fruit;
    }

    sliders: struct {
        data_type: enum {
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
        flags: OMG.SliderFlags = .NoScroll;

        float32_value: SliderValues(float32);
        float64_value: SliderValues(float64);
        s8_value: SliderValues(s8);
        s16_value: SliderValues(s16);
        s32_value: SliderValues(s32);
        s64_value: SliderValues(s64);
        u8_value: SliderValues(u8);
        u16_value: SliderValues(u16);
        u32_value: SliderValues(u32);
        u64_value: SliderValues(u64);
    }

    text_inputs: struct {
        show_password := false;
        float_value := PI;
        float_input_flags: OMG.NumberInputFlags;
        color: OMG.Vec4f = .{1,1,1,1};
        color_input_flags := OMG.ColorInputFlags.IntegerMode;
    }

    trees: struct {
        flags: enum_flags {
            NoIndent :: OMG.TreeNodeFlags.NoIndent;
            OpenOnArrowClick :: OMG.TreeNodeFlags.OpenOnArrowClick;
            OpenOnDoubleClick :: OMG.TreeNodeFlags.OpenOnDoubleClick;
        };
    }

    text: struct {
        selected_font: *OMG.Font;
        text_size: u8 = 14;
        text_effects: OMG.TextEffects;
        text_flags := OMG.TextFlags.Wrap | .Justify;
        language: enum {
            English;
            French;
            Spanish;
            Italian;
            German;
            Russian;
            Arabic;
            Greek;
        }
        width := 1.0;
    }

    tables: struct {
        entries: [..]Entity;
        flags: OMG.TableFlags;
    }

    tabs: struct {
        opened: [4]bool = .[true,true,true,true];
    }
}

SliderValues :: struct(T: Type) {
    min := #run OMG.MinValue(T);
    max := #run OMG.MaxValue(T);
    step := #run OMG.DefaultStep(T);
    value: T;
}

Fruit :: enum {
    Apple;
    Pear;
    Strawberry;
    Cherry;
    Banana;
}

Entity :: struct {
    id: int;
    name: string;
    type: string;
    visible: bool;
}

SortEntities :: (params: *OMG.TableSortParams) {
    #import "Sort";
    #import "String";

    using g_widgets_demo;

    for params.column_params {
        if it.str_id == {
        case "id";
            if it.direction == .Ascending {
                quick_sort(tables.entries, (a, b) => a.id - b.id);
            } else {
                quick_sort(tables.entries, (a, b) => b.id - a.id);
            }
        case "name";
            if it.direction == .Ascending {
                quick_sort(tables.entries, (a, b) => compare(a.name, b.name));
            } else {
                quick_sort(tables.entries, (a, b) => -compare(a.name, b.name));
            }
        case "type";
            if it.direction == .Ascending {
                quick_sort(tables.entries, (a, b) => compare(a.type, b.type));
            } else {
                quick_sort(tables.entries, (a, b) => -compare(a.type, b.type));
            }
        }
    }

    if params.column_params.count == 0 {
        quick_sort(tables.entries, (a, b) => a.id - b.id);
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

    using g_widgets_demo;

    for i: 0..100 {
        e := array_add(*tables.entries);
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
    // Greek
    "Ξεσκεπάζω την ψυχοφθόρα σας βδελυγμία",
];

Lorem_Ipsum :: "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.";

Lorem_Ipsum1 :: "Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam, eaque ipsa quae ab illo inventore veritatis et quasi architecto beatae vitae dicta sunt explicabo. Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia consequuntur magni dolores eos qui ratione voluptatem sequi nesciunt. Neque porro quisquam est, qui dolorem ipsum quia dolor sit amet, consectetur, adipisci velit, sed quia non numquam eius modi tempora incidunt ut labore et dolore magnam aliquam quaerat voluptatem. Ut enim ad minima veniam, quis nostrum exercitationem ullam corporis suscipit laboriosam, nisi ut aliquid ex ea commodi consequatur? Quis autem vel eum iure reprehenderit qui in ea voluptate velit esse quam nihil molestiae consequatur, vel illum qui dolorem eum fugiat quo voluptas nulla pariatur?";

Lorem_Ipsum2 :: "At vero eos et accusamus et iusto odio dignissimos ducimus qui blanditiis praesentium voluptatum deleniti atque corrupti quos dolores et quas molestias excepturi sint occaecati cupiditate non provident, similique sunt in culpa qui officia deserunt mollitia animi, id est laborum et dolorum fuga. Et harum quidem rerum facilis est et expedita distinctio. Nam libero tempore, cum soluta nobis est eligendi optio cumque nihil impedit quo minus id quod maxime placeat facere possimus, omnis voluptas assumenda est, omnis dolor repellendus. Temporibus autem quibusdam et aut officiis debitis aut rerum necessitatibus saepe eveniet ut et voluptates repudiandae sint et molestiae non recusandae. Itaque earum rerum hic tenetur a sapiente delectus, ut aut reiciendis voluptatibus maiores alias consequatur aut perferendis doloribus asperiores repellat.";

Lorem_Ipsum3 :: "Proin sagittis quis risus et venenatis. Nulla blandit nulla ac pretium dignissim. Integer viverra ligula in augue maximus malesuada. Cras non elit sed lacus pulvinar imperdiet vitae quis ipsum. Maecenas bibendum vel lectus sit amet auctor. Pellentesque lobortis fringilla pulvinar. Maecenas vel sapien ac eros tempor fermentum. Suspendisse maximus risus sed magna ullamcorper, vitae convallis eros iaculis. Nullam placerat sapien eu lorem rhoncus, a elementum ligula ultricies. Aliquam fringilla metus justo, et commodo felis condimentum vitae. Sed maximus pretium sollicitudin. Praesent a odio eget ex pulvinar euismod. Nunc gravida lectus vitae porta varius. Cras gravida libero vitae dolor malesuada convallis. Etiam eget iaculis tortor. Donec tristique ligula ac maximus congue. ";

WidgetsDemo :: (window: *OMG.Window) {
    using g_widgets_demo;

    w, h := OMG.GetWindowSize(window);

    subwindow, subwindow_menu_container := OMG.Subwindow(window, "Widgets", "widgets", opened=*opened, initial_size=.{w * 0.9, h * 0.9});
    if !subwindow {
        return;
    }

    menu_bar := OMG.MenuBar(subwindow_menu_container, "menu_bar");
    if OMG.MenuItem(menu_bar, "Disable All Widgets", selected=disable_all_widgets) {
        disable_all_widgets = !disable_all_widgets;
    }

    OMG.PushDisabled(disable_all_widgets);
    defer OMG.PopDisabled();

    left, right: *OMG.Node;
    if subwindow.size.x > 1000 {
        OMG.SetLayout(subwindow, .LeftToRight);

        left = OMG.GetNode(subwindow);
        OMG.SetSize(left, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetChildGap(left, subwindow.child_gap);
        OMG.SetLayout(left, .TopToBottom);

        right = OMG.GetNode(subwindow);
        OMG.SetSize(right, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetChildGap(right, subwindow.child_gap);
        OMG.SetLayout(right, .TopToBottom);
    } else {
        left = subwindow;
        right = subwindow;

        OMG.SetLayout(subwindow, .TopToBottom);
    }

    buttons := OMG.Container(left, "Buttons", OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(buttons, .TopToBottom);
    {
        container := HorizontalContainer(OMG.LabelAndContent(buttons, "Default buttons", OMG.SizeFill(0.1)));
        OMG.Button(container, "Normal");
        OMG.Button(container, "Accent", style=OMG.GetStyle("button_accent", OMG.ButtonStyle));
        OMG.Button(container, "Accept", style=OMG.GetStyle("button_positive", OMG.ButtonStyle));
        OMG.Button(container, "Cancel", style=OMG.GetStyle("button_negative", OMG.ButtonStyle));
        OMG.Spacing(container, 20);
        OMG.ClickableText(container, "Link/Clickable text");

        container = HorizontalContainer(OMG.LabelAndContent(buttons, "With icons", OMG.SizeFill(0.1)));
        OMG.Button(container, g_icons.floppy, 16, "Save", style=OMG.GetStyle("button_accent", OMG.ButtonStyle));
        OMG.Button(container, g_icons.bin, 16, "Delete", style=OMG.GetStyle("button_negative", OMG.ButtonStyle));
        OMG.Button(container, g_icons.gear, 16, "Settings");
        OMG.Button(container, g_icons.magnifying_glass, 16, "Search");

        container = HorizontalContainer(OMG.LabelAndContent(buttons, "Built-in small icon buttons", OMG.SizeFill(0.1)));

        btn: *OMG.Node;
        _, btn = OMG.CollapseButton(container, 25);
        OMG.FocusTooltip(btn, "Collapse");
        _, btn = OMG.MaximizeButton(container, 25);
        OMG.FocusTooltip(btn, "Maximize");
        _, btn = OMG.UnmaximizeButton(container, 25);
        OMG.FocusTooltip(btn, "Unmaximize");
        _, btn = OMG.CloseButton(container, 25);
        OMG.FocusTooltip(btn, "Close");

        OMG.Spacing(container, 20);

        _, btn = OMG.ChevronButton(container, 25, .Up);
        OMG.FocusTooltip(btn, "Chevron Up");
        _, btn = OMG.ChevronButton(container, 25, .Down);
        OMG.FocusTooltip(btn, "Chevron Down");
        _, btn = OMG.ChevronButton(container, 25, .Left);
        OMG.FocusTooltip(btn, "Chevron Left");
        _, btn = OMG.ChevronButton(container, 25, .Right);
        OMG.FocusTooltip(btn, "Chevron Right");
    }

    selectables_container := OMG.Container(right, "Selectables", OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(selectables_container, .LeftToRight);
    {
        checkboxes := OMG.GetNode(selectables_container);
        OMG.SetSize(checkboxes, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetLayout(checkboxes, .TopToBottom);
        OMG.SetChildGap(checkboxes, selectables_container.child_gap);

        OMG.Text(checkboxes, "Checkboxes");

        fruit_info := type_info(Fruit);
        for fruit_info.names {
            OMG.PushID(OMG.GetID(it_index));
            defer OMG.PopID();

            container := HorizontalContainer(checkboxes);
            OMG.Checkbox(container, *selectables.selected_fruits[it_index]);
            OMG.Text(container, "%", it);
        }

        radios := OMG.GetNode(selectables_container);
        OMG.SetSize(radios, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetLayout(radios, .TopToBottom);
        OMG.SetChildGap(radios, selectables_container.child_gap);

        OMG.Text(radios, "Radio buttons");

        for fruit_info.names {
            OMG.PushID(OMG.GetID(it_index));
            defer OMG.PopID();

            container := HorizontalContainer(radios);
            OMG.RadioButton(container, *selectables.single_fruit, xx fruit_info.values[it_index]);
            OMG.Text(container, "%", it);
        }
    }

    sliders_container := OMG.Container(right, "Sliders", OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(sliders_container, .TopToBottom);

    OMG.EnumCombo(OMG.LabelAndContent(sliders_container, "Type"), *sliders.data_type);
    OMG.EnumCombo(OMG.LabelAndContent(sliders_container, "Flags"), *sliders.flags);

    Sliders :: (parent: *OMG.Node, using values: *SliderValues) {
        min_max_step_container := OMG.LabelAndContent(parent, "Min, Max, Step");
        OMG.NumberInput(min_max_step_container, *min, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));
        OMG.NumberInput(min_max_step_container, *max, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));
        OMG.NumberInput(min_max_step_container, *step, OMG.MinValue(T), OMG.MaxValue(T), OMG.DefaultStep(T));

        sliders_container := OMG.GetNode(parent);
        OMG.SetChildGap(sliders_container, parent.child_gap);
        OMG.SetChildAlign(sliders_container, 0.5, 0.5);
        OMG.SetSize(sliders_container, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetMinHeight(sliders_container, 250);
        OMG.SetLayout(sliders_container, .LeftToRight);

        sliders_x := OMG.GetNode(sliders_container);
        OMG.SetChildGap(sliders_x, parent.child_gap);
        OMG.SetSize(sliders_x, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetLayout(sliders_x, .TopToBottom);

        OMG.Slider(OMG.LabelAndContent(sliders_x, "Normal", label_width=OMG.SizeFill(0.2)), *value, min, max, step, flags=g_widgets_demo.sliders.flags, axis=.X);
        OMG.KnobSlider(OMG.LabelAndContent(sliders_x, "Knob style", label_width=OMG.SizeFill(0.2)), *value, min, max, step, flags=g_widgets_demo.sliders.flags, axis=.X);
        OMG.FillSlider(OMG.LabelAndContent(sliders_x, "Fill style", label_width=OMG.SizeFill(0.2)), *value, min, max, step, flags=g_widgets_demo.sliders.flags, axis=.X);

        sliders_y := OMG.GetNode(sliders_container);
        OMG.SetChildGap(sliders_y, parent.child_gap);
        OMG.SetSize(sliders_y, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetLayout(sliders_y, .LeftToRight);

        normal := OMG.GetNode(sliders_y);
        OMG.SetLayout(normal, .TopToBottom);
        OMG.SetSize(normal, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(normal, 0.5, 0);
        OMG.SetChildGap(normal, parent.child_gap);

        OMG.Text(normal, "Normal");
        OMG.Slider(normal, *value, min, max, step, flags=g_widgets_demo.sliders.flags, axis=.Y);

        knob := OMG.GetNode(sliders_y);
        OMG.SetLayout(knob, .TopToBottom);
        OMG.SetSize(knob, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(knob, 0.5, 0);
        OMG.SetChildGap(knob, parent.child_gap);

        OMG.Text(knob, "Knob style");
        OMG.KnobSlider(knob, *value, min, max, step, flags=g_widgets_demo.sliders.flags, axis=.Y);

        fill := OMG.GetNode(sliders_y);
        OMG.SetLayout(fill, .TopToBottom);
        OMG.SetSize(fill, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildAlign(fill, 0.5, 0);
        OMG.SetChildGap(fill, parent.child_gap);

        OMG.Text(fill, "Fill style");
        OMG.FillSlider(fill, *value, min, max, step, flags=g_widgets_demo.sliders.flags, axis=.Y);
    }

    if #complete sliders.data_type == {
    case .Float32;
        Sliders(sliders_container, *sliders.float32_value);
    case .Float64;
        Sliders(sliders_container, *sliders.float64_value);
    case .Int8;
        Sliders(sliders_container, *sliders.s8_value);
    case .Int16;
        Sliders(sliders_container, *sliders.s16_value);
    case .Int32;
        Sliders(sliders_container, *sliders.s32_value);
    case .Int64;
        Sliders(sliders_container, *sliders.s64_value);
    case .UInt8;
        Sliders(sliders_container, *sliders.u8_value);
    case .UInt16;
        Sliders(sliders_container, *sliders.u16_value);
    case .UInt32;
        Sliders(sliders_container, *sliders.u32_value);
    case .UInt64;
        Sliders(sliders_container, *sliders.u64_value);
    }

    inputs := OMG.Container(left, "Text and number inputs", OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(inputs, .TopToBottom);

    OMG.TextInput(OMG.LabelAndContent(inputs, "Name"), preview="Name");
    password_field := OMG.LabelAndContent(inputs, "Password");
    OMG.TextInput(password_field, preview="Password", flags=ifx !text_inputs.show_password then .Password);

    _, show_toggle := OMG.Toggle(password_field, ifx text_inputs.show_password then g_icons.eye else g_icons.eye_closed, 16, *text_inputs.show_password);
    OMG.FocusTooltip(show_toggle, ifx text_inputs.show_password then "Hide password" else "Show password");

    float_input_container := OMG.LabelAndContent(inputs, "Value");
    OMG.FloatInput(float_input_container, *text_inputs.float_value, 0, 100, 0.001, trailing_digits=3, flags=text_inputs.float_input_flags);
    OMG.EnumCombo(float_input_container, *text_inputs.float_input_flags);

    OMG.EnumCombo(OMG.LabelAndContent(inputs, "ColorInput Flags"), *text_inputs.color_input_flags);
    OMG.ColorInput(inputs, *text_inputs.color, flags=text_inputs.color_input_flags);

    trees_container := OMG.Container(left, "Trees", OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(trees_container, .TopToBottom);

    // @Todo: demo of custom tree item (add a checkbox or something)
    {
        flags_container := HorizontalContainer(trees_container);

        no_indent := trees.flags & .NoIndent != 0;
        open_on_arrow_click := trees.flags & .OpenOnArrowClick != 0;
        open_on_double_click := trees.flags & .OpenOnDoubleClick != 0;
        OMG.Checkbox(OMG.LabelAndContent(flags_container, "No Indent:", label_width=OMG.SizeFit()), *no_indent);
        OMG.Checkbox(OMG.LabelAndContent(flags_container, "Open On Arrow Click:", label_width=OMG.SizeFit()), *open_on_arrow_click);
        OMG.Checkbox(OMG.LabelAndContent(flags_container, "Open On Double Click:", label_width=OMG.SizeFit()), *open_on_double_click);

        trees.flags = 0;
        if no_indent {
            trees.flags |= .NoIndent;
        }
        if open_on_arrow_click {
            trees.flags |= .OpenOnArrowClick;
        }
        if open_on_double_click {
            trees.flags |= .OpenOnDoubleClick;
        }

        OMG.Spacing(trees_container, 20);

        header := OMG.CollapsingHeader(trees_container, "Collapsing Header", flags=.OpenByDefault | xx trees.flags);
        if header {
            OMG.Text(header, "A collapsing header is no more than a variation of a tree node with specific bulkier styling (similar to the slider variations). The default styling of a collapsing header has no indentation.", flags=.Wrap | .Justify);
            OMG.Spacing(header, 20);
        }

        tree1 := OMG.TreeNode(trees_container, "1", flags=.OpenByDefault | xx trees.flags);
        if tree1 {
            tree1_1 := OMG.TreeNode(tree1, "1.1", flags=xx trees.flags);
            if tree1_1 {
                OMG.TreeNode(tree1_1, "1.1.1", .Leaf | xx trees.flags);
            }

            OMG.TreeNode(tree1, "1.2", .Leaf | xx trees.flags);
        }

        tree2 := OMG.TreeNode(trees_container, "2", flags=xx trees.flags);
        if tree2 {
            tree2_1 := OMG.TreeNode(tree2, "2.1", flags=xx trees.flags);
            if tree2_1 {
                OMG.TreeNode(tree2_1, "2.1.1", .Leaf | xx trees.flags);
            }

            OMG.TreeNode(tree2, "2.2", .Leaf | xx trees.flags);
        }

        InfiniteTreeNode :: (parent: *OMG.Node) {
            tree := OMG.TreeNode(parent, "Infinity Tree", flags=xx g_widgets_demo.trees.flags);
            if tree {
                InfiniteTreeNode(tree);
            }
        }

        InfiniteTreeNode(trees_container);
    }

    text_container := OMG.Container(right, "Text", OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(text_container, .TopToBottom);
    {
        OMG.EnumCombo(OMG.LabelAndContent(text_container, "Language"), *text.language);

        if !text.selected_font {
            text.selected_font = OMG.GetStyle("text", OMG.TextStyle).font;
        }

        FontCombo(OMG.LabelAndContent(text_container, "Font"), *text.selected_font);

        flags := OMG.LabelAndContent(text_container, "Flags & Effects");
        OMG.EnumCombo(flags, *text.text_flags);
        OMG.EnumCombo(flags, *text.text_effects);

        OMG.IntInput(OMG.LabelAndContent(text_container, "Size"), *text.text_size, 3, 100, 1);
        OMG.Slider(OMG.LabelAndContent(text_container, "Width"), *text.width, 0, 1, 0.01);

        text_container = OMG.GetNode(text_container);
        OMG.SetSize(text_container, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetLayout(text_container, .TopToBottom);
        OMG.SetChildAlign(text_container, 0.5, 0);
        OMG.SetPadding(text_container, 0, 10);
        OMG.SetChildGap(text_container, 10);

        _, _, text_node := OMG.ClickableText(text_container, "%", Pangrams[text.language], flags=text.text_flags);
        OMG.SetSize(text_node, OMG.SizePercent(text.width), OMG.SizeFit());

        text_node.text_size = text.text_size;
        text_node.font_id = ifx text.selected_font then text.selected_font.id;
        text_node.styling_flags |= OMG.GetNodeStylingFlags(text.text_effects);

        text_node = OMG.Text(text_container, "%", Lorem_Ipsum, flags=text.text_flags);
        OMG.SetSize(text_node, OMG.SizePercent(text.width), OMG.SizeFit());

        text_node.text_size = text.text_size;
        text_node.font_id = ifx text.selected_font then text.selected_font.id;
        text_node.styling_flags |= OMG.GetNodeStylingFlags(text.text_effects);

        text_node = OMG.Text(text_container, "%", Lorem_Ipsum1, flags=text.text_flags);
        OMG.SetSize(text_node, OMG.SizePercent(text.width), OMG.SizeFit());

        text_node.text_size = text.text_size;
        text_node.font_id = ifx text.selected_font then text.selected_font.id;
        text_node.styling_flags |= OMG.GetNodeStylingFlags(text.text_effects);
    }

    tables_container := OMG.Container(left, "Tables", OMG.SizeFill(), OMG.SizePx(450), flags=.ScrollbarY | .ScrollY);
    OMG.SetLayout(tables_container, .TopToBottom);
    {
        if tables.entries.count == 0 {
            FillEntities();
        }

        OMG.EnumCombo(OMG.LabelAndContent(tables_container, "Flags"), *tables.flags);

        table := OMG.Table(tables_container, tables.flags);

        OMG.TableAddColumn(table, "ID", "id", OMG.SizeFill(0.2), flags=.Sortable);
        OMG.TableAddColumn(table, "Name", "name", OMG.SizeFill(0.4), flags=.Sortable);
        OMG.TableAddColumn(table, "Type", "type", OMG.SizeFill(0.4), flags=.Sortable);
        OMG.TableAddColumn(table, "Visible", "visible", OMG.SizePx(40));
        OMG.TableHeadersRow(table);

        sort_params := OMG.GetTableSortParams(table);
        if sort_params && sort_params.modified {
            SortEntities(sort_params);
        }

        for * tables.entries {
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

    tabs_container := OMG.Container(right, "Tabs", OMG.SizeFill(), OMG.SizeFit());
    OMG.SetLayout(tabs_container, .TopToBottom);
    {
        tab_bar := OMG.TabBar(tabs_container, "tabs");

        Names :: string.[
            "One", "Two", "Three", "Four",
        ];
        Contents :: string.[
            Lorem_Ipsum, Lorem_Ipsum1, Lorem_Ipsum2, Lorem_Ipsum3,
        ];

        for Names {
            if OMG.Tab(tab_bar, it, it, *tabs.opened[it_index]) {
                OMG.PushID(OMG.GetID(it));
                defer OMG.PopID();

                OMG.Text(tabs_container, Contents[it_index], flags=.Wrap | .Justify);
            }
        }

        all_tabs_opened := true;
        for tabs.opened {
            if !it {
                all_tabs_opened = false;
                break;
            }
        }

        OMG.Spacing(tabs_container, 20);

        OMG.PushDisabled(all_tabs_opened);

        if OMG.ClickableText(tabs_container, "Open Closed Tabs") {
            for * tabs.opened {
                it.* = true;
            }
        }

        OMG.PopDisabled();
    }
}

g_box_drawing_demo: struct {
    opened := true;

    box: struct {
        corner_radiuses := OMG.Vec4f.{10,10,10,10};
        fill_colors: OMG.BoxColors = .{0xff0013ff, 0xff1f00ff, 0xff9a00ff, 0xff5000ff};
        border_colors: OMG.BoxColors = .{0xffc000ff, 0xff9200ff, 0xffba00ff, 0xff7400ff};
        border_size := 6.0;
        border_inset: float;
        outer_shadow_offset := OMG.Vec2f.{0,0};
        outer_shadow_size := 30.0;
        outer_shadow_color: OMG.RGBA8 = #run OMG.MakeRGBA8(0, 0, 0, 0.5);
        inner_shadow_size := 30.0;
        inner_shadow_color: OMG.RGBA8 = #run OMG.MakeRGBA8(0, 0, 0, 0.25);
    }
}

BoxDrawingDemo :: (window: *OMG.Window) {
    using g_box_drawing_demo;

    w, h := OMG.GetWindowSize(window);

    subwindow := OMG.Subwindow(window, "Box Drawing", "box_drawing", opened=*opened, initial_size=.{w * 0.9, h * 0.9});
    if !subwindow {
        return;
    }

    left, right: *OMG.Node;
    if subwindow.size.x > 1000 {
        OMG.SetLayout(subwindow, .LeftToRight);

        left = OMG.GetNode(subwindow);
        OMG.SetSize(left, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildGap(left, subwindow.child_gap);
        OMG.SetLayout(left, .TopToBottom);

        right = OMG.GetNode(subwindow);
        OMG.SetSize(right, OMG.SizeFill(), OMG.SizeFill());
        OMG.SetChildGap(right, subwindow.child_gap);
        OMG.SetLayout(right, .TopToBottom);
    } else {
        left = subwindow;
        right = subwindow;

        OMG.SetLayout(subwindow, .TopToBottom);
    }

    base_color := OMG.GetStyle("base", OMG.BoxStyle).fill_colors.top_left;

    params := OMG.GetNode(left);
    OMG.SetLayout(params, .TopToBottom);
    OMG.SetChildGap(params, subwindow.child_gap);
    OMG.SetSize(params, OMG.SizeFill(), OMG.SizeFit());

    preview_container_style := OMG.GetStyle("container", OMG.ContainerStyle).*;
    for * preview_container_style.background.fill_colors.corners {
        it.* = OMG.MakeTone(base_color, 0.3);
    }

    preview_container := OMG.Container(right, OMG.SizeFill(), OMG.SizeFill(), style=*preview_container_style);
    OMG.SetLayout(preview_container, .TopToBottom);
    OMG.SetChildGap(preview_container, subwindow.child_gap);
    OMG.SetChildAlign(preview_container, 0.5, 0.5);
    OMG.SetSize(preview_container, OMG.SizeFill(), OMG.SizeFill());

    preview := OMG.GetNode(preview_container);
    OMG.SetSize(preview, OMG.SizePercent(0.5), OMG.SizePercent(0.5));

    half_size := ceil(min(preview.size.x, preview.size.y) * 0.5);

    radiuses := OMG.LabelAndContent(params, "Radiuses");
    OMG.FloatInput(radiuses, *box.corner_radiuses.x, 0, half_size, 1, prefix="TL", suffix="px");
    OMG.FloatInput(radiuses, *box.corner_radiuses.y, 0, half_size, 1, prefix="TR", suffix="px");
    OMG.FloatInput(radiuses, *box.corner_radiuses.z, 0, half_size, 1, prefix="BL", suffix="px");
    OMG.FloatInput(radiuses, *box.corner_radiuses.w, 0, half_size, 1, prefix="BR", suffix="px");
    OMG.SetCornerRadiuses(preview, box.corner_radiuses);

    BoxColorsInput(OMG.LabelAndContent(params, "Fill Color"), *box.fill_colors);
    OMG.SetFillColors(preview, box.fill_colors);

    BoxColorsInput(OMG.LabelAndContent(params, "Border Color"), *box.border_colors);
    OMG.SetBorderColors(preview, box.border_colors);

    OMG.FloatInput(OMG.LabelAndContent(params, "Border Size"), *box.border_size, 0, half_size, 1, suffix="px");
    OMG.SetBorderSize(preview, box.border_size);

    OMG.FloatInput(OMG.LabelAndContent(params, "Border Inset"), *box.border_inset, -half_size, half_size, 1, suffix="px");
    OMG.SetBorderInset(preview, box.border_inset);

    OMG.FloatInput(OMG.LabelAndContent(params, "Outer Shadow Size"), *box.outer_shadow_size, 0, 1000, 1, suffix="px");
    OMG.SetOuterShadowSize(preview, box.outer_shadow_size);

    OMG.ColorInput(OMG.LabelAndContent(params, "Outer Shadow Color"), *box.outer_shadow_color);
    OMG.SetOuterShadowColor(preview, box.outer_shadow_color);

    offset := OMG.LabelAndContent(params, "Outer Shadow Offset");
    OMG.FloatInput(offset, *box.outer_shadow_offset.x, 0, half_size, 1, prefix="X", suffix="px");
    OMG.FloatInput(offset, *box.outer_shadow_offset.y, 0, half_size, 1, prefix="Y", suffix="px");
    OMG.SetOuterShadowOffset(preview, box.outer_shadow_offset);

    OMG.FloatInput(OMG.LabelAndContent(params, "Inner Shadow Size"), *box.inner_shadow_size, 0, half_size, 1, suffix="px");
    OMG.SetInnerShadowSize(preview, box.inner_shadow_size);

    OMG.ColorInput(OMG.LabelAndContent(params, "Inner Shadow Color"), *box.inner_shadow_color);
    OMG.SetInnerShadowColor(preview, box.inner_shadow_color);
}

g_lines_and_shapes_demo: struct {
    opened := true;

    Drawing :: struct {
        mode: enum {
            Lines;
            ConvexShape;
            QuadraticBezierCurve;
            CubicBezierCurve;
        }
        closed_line: bool;
        line_thickness := 4.0;

        points: [..]OMG.Vec2f;
    }

    using current_drawing: Drawing;
    drawings: [..]Drawing;
}

LinesAndShapesDemo :: (window: *OMG.Window) {
    using g_lines_and_shapes_demo;

    w, h := OMG.GetWindowSize(window);

    subwindow := OMG.Subwindow(window, "Lines & Shapes", "lines_and_shapes", opened=*opened, initial_size=.{w * 0.9, h * 0.9});
    if !subwindow {
        return;
    }

    fields := OMG.GetNode(subwindow);
    OMG.SetLayout(fields, .TopToBottom);
    OMG.SetSize(fields, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetMaxWidth(fields, 400);
    OMG.SetChildGap(fields, subwindow.child_gap);

    OMG.EnumCombo(OMG.LabelAndContent(fields, "Mode"), *mode);
    if mode == .Lines {
        OMG.Checkbox(OMG.LabelAndContent(fields, "Closed"), *closed_line);
    }
    if mode != .ConvexShape {
        OMG.FloatInput(OMG.LabelAndContent(fields, "Line Thickness"), *line_thickness, 0, 100, 1);
    }

    fields = HorizontalContainer(fields);

    OMG.Text(fields, "Click to add points");

    OMG.Spacing(fields, 20);

    if OMG.Button(fields, "End Drawing") {
        array_add(*drawings, current_drawing);
        current_drawing.points.data = null;
        current_drawing.points.count = 0;
        current_drawing.points.allocated = 0;
    }

    if OMG.Button(fields, "Clear") {
        for * drawings {
            array_reset(*it.points);
        }

        array_reset_keeping_memory(*drawings);

        array_reset_keeping_memory(*current_drawing.points);
    }

    canvas := OMG.Container(subwindow, OMG.SizeFill(), OMG.SizeFill());
    clicked := OMG.ButtonBehavior(canvas).pressed;

    if OMG.HasMouseFocus(canvas) && OMG.HasCursorControl(canvas) {
        OMG.SetCursor(OMG.GetSystemCursor(.Hand));
    }

    if clicked {
        position := OMG.GetMousePosition(window) - canvas.rect.xy;
        array_add(*points, position);
    }

    OMG.SetDraw(canvas, (draw_list: *OMG.DrawList, node: *OMG.Node) -> bool {
        Draw :: (draw_list: *OMG.DrawList, offset: OMG.Vec2f, drawing: Drawing, color: OMG.RGBA8) {
            if #complete drawing.mode == {
            case .Lines;
                for drawing.points {
                    array_add(*draw_list.path, .{position=offset + it});
                }

                OMG.DrawPolygonLine(draw_list, draw_list.path, drawing.closed_line, drawing.line_thickness, color);
                array_reset_keeping_memory(*draw_list.path);

            case .ConvexShape;
                for drawing.points {
                    array_add(*draw_list.path, .{position=offset + it});
                }

                OMG.DrawConvexPolygon(draw_list, draw_list.path, color);
                array_reset_keeping_memory(*draw_list.path);

            case .QuadraticBezierCurve;
                i := 0;
                while i + 2 < drawing.points.count {
                    defer i += 2;

                    p0 := offset + drawing.points[i + 0];
                    p1 := offset + drawing.points[i + 1];
                    p2 := offset + drawing.points[i + 2];

                    OMG.PathPushBezierQuadratic(*draw_list.path, p0, p1, p2);
                }

                OMG.DrawPolygonLine(draw_list, draw_list.path, false, drawing.line_thickness, color);
                array_reset_keeping_memory(*draw_list.path);

            case .CubicBezierCurve;
                i := 0;
                while i + 3 < drawing.points.count {
                    defer i += 3;

                    p0 := offset + drawing.points[i + 0];
                    p1 := offset + drawing.points[i + 1];
                    p2 := offset + drawing.points[i + 2];
                    p3 := offset + drawing.points[i + 3];

                    OMG.PathPushBezierCubic(*draw_list.path, p0, p1, p2, p3);
                }

                OMG.DrawPolygonLine(draw_list, draw_list.path, false, drawing.line_thickness, color);
                array_reset_keeping_memory(*draw_list.path);
            }

            for drawing.points {
                OMG.DrawLine(draw_list, offset + it - .{0,4}, offset + it + .{0,4}, 2, color);
                OMG.DrawLine(draw_list, offset + it - .{4,0}, offset + it + .{4,0}, 2, color);
            }
        }

        using g_lines_and_shapes_demo;

        accent_color := OMG.GetStyle("accent", OMG.BoxStyle).fill_colors.top_left;

        if OMG.IsClipped(draw_list, node.rect) {
            return false;
        }

        for drawings {
            Draw(draw_list, node.rect.xy, it, 0x543aedff);
        }

        Draw(draw_list, node.rect.xy, current_drawing, 0xf8d235ff);

        return true;
    });
}

HorizontalContainer :: (parent: *OMG.Node, location := #caller_location) -> *OMG.Node {
    container := OMG.GetNode(parent, location);
    OMG.SetLayout(container, .LeftToRight);
    OMG.SetSize(container, OMG.SizeFill(), OMG.SizeFit());
    OMG.SetChildAlign(container, 0, 0.5);
    OMG.SetChildGap(container, 10);

    return container;
}

FontCombo :: (parent: *OMG.Node, value: **OMG.Font, location := #caller_location) -> bool {
    menu_style := OMG.GetStyle("combo", OMG.ComboStyle).*;
    if value.* {
        for * menu_style.button.states {
            it.text.font = value.*;
        }
    }

    modified: bool;
    fonts_menu := OMG.ComboMenu(parent, ifx value.* then value.*.name else "None", style=*menu_style, location=location);
    if fonts_menu {
        selected: *OMG.Font;
        for :OMG.Fonts font: context.omg {
            OMG.PushID(OMG.GetID(it_index));
            defer OMG.PopID();

            item_style := menu_style.item;
            for * item_style.button.states {
                it.text.font = font;
            }

            if OMG.MenuItem(fonts_menu, font.name, selected=font == value.*, style=*item_style) {
                modified = true;
                selected = font;
            }
        }

        if selected {
            value.* = selected;
        }
    }

    return modified;
}
