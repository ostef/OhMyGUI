Enable_Memory_Debugger :: false;

Graphics_Backend: enum {
    GL;
    Vulkan;
} : .GL;

#import "Basic"()(MEMORY_DEBUGGER=Enable_Memory_Debugger);
#import "Math";

OMG :: #import "OhMyGUI";
using,only(.["*"]) OMG;

OMG_SDL :: #import "OhMyGUI/SDL";

#if Graphics_Backend == .GL {
    OMG_Renderer :: #import "OhMyGUI/GL";
    #load "gl.jai";
} else #if Graphics_Backend == .Vulkan {
    OMG_Renderer :: #import "OhMyGUI/Vulkan";
    #load "vulkan.jai";
}

#import "SDL";
#import "GL";
#import "File";
#import "File_Utilities";
#import "String";

#if #exists(__Tracy) {
    Tracy :: __Tracy;
}

#load "theme.jai";
#load "node_graph.jai";
#load "demo.jai";

g_quit := false;
g_show_stats := false;
g_window: *Window;
g_time: float;
g_delta_time: float;
g_gpu_time: float;
g_user_time: float;
g_slow_down: bool;

g_icons: struct {
    gear: OMG.TextureHandle;
    magnifying_glass: OMG.TextureHandle;
    bin: OMG.TextureHandle;
    floppy: OMG.TextureHandle;
    eye: OMG.TextureHandle;
    eye_closed: OMG.TextureHandle;
    pose_empty: OMG.TextureHandle;
    pose_filled: OMG.TextureHandle;
};

LoadFonts :: () {
    config: OMG.FontConfig;
    config.glyph_ranges = .[
        .{0x20, 0x7f}, // ASCII
        .{0xa0, 0x24f}, // Latin
        .{0x20A0, 0x20CF}, // Currency symbols
        .{0x400, 0x4ff}, // Russian
        .{0x370, 0x3ff}, // Greek
        .{0x1f00, 0x1fff}, // Greek extended
    ];
    config.atlas_width = 2048;
    config.atlas_height = 2048;

    OMG.LoadFontFromMemory("Roboto-Regular", OMG.Roboto_Regular, config);

    font_files := file_list("Assets");
    for font_files {
        if path_extension(it) == {
        case "ttf"; #through;
        case "otf";
            OMG.LoadFontFromFile(it, config);
        }
    }
}

LoadIcons :: () {
    using g_icons;

    gear = OMG.LoadImageFromFile("Assets/Gear_32x32.png");
    magnifying_glass = OMG.LoadImageFromFile("Assets/MagnifyingGlass_32x32.png");
    bin = OMG.LoadImageFromFile("Assets/Bin_32x32.png");
    floppy = OMG.LoadImageFromFile("Assets/Floppy_32x32.png");
    eye = OMG.LoadImageFromFile("Assets/Eye_32x32.png");
    eye_closed = OMG.LoadImageFromFile("Assets/EyeClosed_32x32.png");
    pose_empty = OMG.LoadImageFromFile("Assets/PoseEmpty.png");
    pose_filled = OMG.LoadImageFromFile("Assets/PoseFilled.png");
}

main :: () {
    #if Enable_Memory_Debugger {
        defer report_memory_leaks();
    }

    #if #exists(Tracy) {
        Tracy.EnableProfiling();
        if Tracy.IsProfiling() {
            print("Profiling is enabled\n");
        }
    }

    InitRenderer();
    defer TerminateRenderer();

    OMG.Init(OMG_SDL.GetPlatformFuncs(), OMG_Renderer.GetRendererFuncs());
    defer OMG.Terminate();

    g_window = CreateWindow("OhMyGUI", "main_window", 1600, 900, enable_custom_window_decorations=true);
    defer DestroyWindow(g_window);

    OMG_Renderer.Init();
    defer OMG_Renderer.Terminate();

    InitThemes();
    LoadFonts();
    LoadIcons();

    program_start := current_time_monotonic();
    g_delta_time = 1 / 60.0;
    while !g_quit {
        reset_temporary_storage();

        memory_visualizer_per_frame_update();

        #if #exists(Tracy) {
            Tracy.EmitMessage("Frame Start");
        }

        frame_start := current_time_monotonic();

        g_time = xx to_float64_seconds(frame_start - program_start);

        defer {
            frame_end := current_time_monotonic();
            g_delta_time = xx to_float64_seconds(frame_end - frame_start);
        }

        user_start := current_time_monotonic();

        event: SDL_Event;
        while SDL_PollEvent(*event) {
            SDL_QUIT :: 256;

            if event.type == SDL_QUIT {
                g_quit = true;
            }

            OMG_SDL.HandleEvent(event);

            closed := #ifx SDL_MAJOR_VERSION == 3
                then event.type == xx SDL_EventType.WINDOW_CLOSE_REQUESTED
                else event.type == SDL_WINDOWEVENT && event.window.event == SDL_WINDOWEVENT_CLOSE;
            if closed {
                sdl_window := SDL_GetWindowFromID(event.window.windowID);
                if sdl_window == g_window.sdl_window {
                    g_quit = true;
                }
            }
        }

        #if #exists(Tracy) {
            Tracy.EmitMessage("OMG.NewFrame");
        }
        OMG.NewFrame(g_delta_time);

        window := OMG.GetWindow(g_window.sdl_window);
        root := OMG.GetRoot(window);
        OMG.SetLayout(root, .TopToBottom);

        menu_bar: *OMG.Node;
        if window.has_custom_decorations {
            menu_container := TitleBar(root);
            menu_bar = OMG.MenuBar(menu_container, "main_menu_bar", act_as_title_bar=true);
        } else {
            menu_bar = OMG.MenuBar(root, "main_menu_bar");
        }

        demo_menu := OMG.Menu(menu_bar, "Demo");
        if demo_menu {
            if OMG.MenuItem(demo_menu, "Widgets Demo") {
                g_widgets_demo.opened = true;
                OMG.FocusSubwindow("widgets");
            }
            if OMG.MenuItem(demo_menu, "Layout Demo") {
                g_layout_demo.opened = true;
                OMG.FocusSubwindow("layout");
            }
            if OMG.MenuItem(demo_menu, "Box Drawing Demo") {
                g_box_drawing_demo.opened = true;
                OMG.FocusSubwindow("box_drawing");
            }
            if OMG.MenuItem(demo_menu, "Lines & Shapes Demo") {
                g_lines_and_shapes_demo.opened = true;
                OMG.FocusSubwindow("lines_and_shapes");
            }
            if OMG.MenuItem(demo_menu, "Node Graph Demo") {
                g_node_graph_demo.opened = true;
                OMG.FocusSubwindow("node_graph_demo");
            }
        }

        theme_menu := OMG.Menu(menu_bar, "Theme");
        if theme_menu {
            if OMG.MenuItem(theme_menu, "Edit Theme") {
                g_theme_editor.opened = true;
            }

            OMG.Separator(theme_menu, 10);

            for type_info(type_of(g_themes)).members {
                OMG.PushID(OMG.GetID(it.name));
                defer OMG.PopID();

                menu := OMG.Menu(theme_menu, OMG.Capitalize(it.name ,, temp));
                if menu {
                    theme: *ThemeColors = cast(*void, *g_themes) + it.offset_in_bytes;
                    for i: -1..theme.colors.count - 1 {
                        color := ifx i < 0 then theme.accent_color else theme.colors[i];
                        if color == 0 {
                            continue;
                        }

                        OMG.PushID(OMG.GetID(i));
                        defer OMG.PopID();

                        clicked, item := OMG.MenuItem(menu, 0, 16, tprint("% accent", ifx i < 0 then "Default" else ThemeColors.Color_Names[i]));

                        icon := OMG.FindNode(item, "icon");
                        if icon {
                            OMG.SetCornerRadius(icon, 16 * 0.5);
                            OMG.SetFillColor(icon, color);
                        }

                        if clicked {
                            SetThemeColors(theme, i);
                        }
                    }
                }
            }
        }

        if OMG.MenuItem(menu_bar, "Stats", selected=g_show_stats) {
            g_show_stats = !g_show_stats;
        }

        // Stats
        if g_show_stats {
            stats_root := OMG.GetPopupNode(window);
            OMG.SetSize(stats_root, OMG.SizeFill(), OMG.SizeFill());
            OMG.SetChildAlign(stats_root, 0, 1);

            stats := OMG.GetNode(stats_root);
            stats.offset = .{10,-10};
            OMG.SetFillColor(stats, OMG.MakeRGBA8(0.1, 0.1, 0.1, 0.7));
            OMG.SetSize(stats, OMG.SizeFit(), OMG.SizeFit());
            OMG.SetLayout(stats, .TopToBottom);
            OMG.SetPadding(stats, 10, 10);
            OMG.SetBackgroundBlurSize(stats, 10);
            OMG.SetCornerRadius(stats, 5);

            text_style := OMG.GetStyle("text", OMG.TextStyle);
            prev_text_style := text_style.*;
            defer text_style.* = prev_text_style;

            text_style.text_color = 0xfefefeff;

            OMG.Text(stats, "% nodes", context.omg.node_pool.count);
            OMG.Text(stats, "FPS: %", cast(int, 1 / g_delta_time));
            OMG.Text(stats, "CPU: % ms", FormatFloat.{value=(g_user_time + context.omg.total_time_last_frame) * 1000, trailing_width=3});
            OMG.Text(stats, "\tUser: % ms", FormatFloat.{value=g_user_time * 1000, trailing_width=3});
            OMG.Text(stats, "\tRender: % ms", FormatFloat.{value=context.omg.total_time_last_frame * 1000, trailing_width=3});
            OMG.Text(stats, "\t\tLayout: % ms", FormatFloat.{value=context.omg.layout_time_last_frame * 1000, trailing_width=3});
            OMG.Text(stats, "\t\tDraw: % ms", FormatFloat.{value=context.omg.draw_time_last_frame * 1000, trailing_width=3});
            OMG.Text(stats, "\t\tOther: % ms", FormatFloat.{value=(context.omg.total_time_last_frame - context.omg.layout_time_last_frame - context.omg.draw_time_last_frame) * 1000, trailing_width=3});
            OMG.Text(stats, "GPU: % ms", FormatFloat.{value=g_gpu_time * 1000, trailing_width=3});
            OMG.Text(stats, "Num vertices: %", context.omg.num_vertices_last_frame);
            OMG.Text(stats, "Num indices: %", context.omg.num_indices_last_frame);
        }

        OMG.DockSpace(root, "dock_space");

        WidgetsDemo(window);
        LayoutDemo(window);
        BoxDrawingDemo(window);
        LinesAndShapesDemo(window);
        NodeGraphDemo(window);
        ThemeEditorSubwindow(window);

        user_end := current_time_monotonic();
        g_user_time = xx to_float64_seconds(user_end - user_start);

        #if #exists(Tracy) {
            Tracy.EmitMessage("OMG.Render");
        }
        OMG.Render();

        RenderWindows();

        if g_slow_down {
            sleep_milliseconds(100);
        }
    }
}

TitleBar :: (parent: *OMG.Node, location := #caller_location) -> *OMG.Node, *OMG.Node {
    window := parent.window;

    base_background_color := OMG.GetStyle("base", OMG.BoxStyle).fill_colors.top_left;

    contents: *OMG.Node;
    title_bar := OMG.GetNode(parent, location);
    {
        OMG.SetChildGap(title_bar, 4);
        OMG.SetChildAlign(title_bar, 0, 0.5);
        OMG.SetWidth(title_bar, OMG.SizeFill());
        OMG.SetHeight(title_bar, OMG.SizeFit());

        OMG.SetFillColor(title_bar, base_background_color);

        title_bar.flags |= .Focusable;

        if OMG.HasMouseFocus(title_bar) {
            parent.window.hovered_area = .Draggable;
        }

        title_container := OMG.GetNode(title_bar);
        OMG.SetPadding(title_container, 6, 6, 6, 6);
        OMG.SetSize(title_container, OMG.SizeFit(), OMG.SizeFit());

        OMG.Text(title_container, OMG.GetWindowTitle(window));

        contents = OMG.GetNode(title_bar);
        OMG.SetSize(contents, OMG.SizeFill(), OMG.SizeFit());
        OMG.SetLayout(contents, .LeftToRight);

        Btn_Size :: 30.0;

        button_style := OMG.GetStyle("button_small", OMG.ButtonStyle).*;
        for * button_style.states {
            it.background.corner_radiuses = .{2,2,2,2};
        }

        if OMG.CollapseButton(title_bar, Btn_Size, style=*button_style) {
            SDL_MinimizeWindow(window.platform_handle);
        }

        flags := OMG.GetWindowFlags(window.platform_handle);
        if flags & .Maximized {
            if OMG.UnmaximizeButton(title_bar, Btn_Size, style=*button_style) {
                SDL_RestoreWindow(window.platform_handle);
            }
        } else {
            if OMG.MaximizeButton(title_bar, Btn_Size, style=*button_style) {
                SDL_MaximizeWindow(window.platform_handle);
            }
        }

        close_button_style := button_style;
        OMG.SetColors(*close_button_style.focused.background.fill_colors, 0xc81123ff);
        OMG.SetColors(*close_button_style.hot.background.fill_colors, 0xc81123ff);
        OMG.SetAlpha(*close_button_style.hot.background.fill_colors, 0.5);
        OMG.SetColors(*close_button_style.active.background.fill_colors, 0xc81123ff);

        if OMG.CloseButton(title_bar, Btn_Size, style=*close_button_style) {
            g_quit = true;
        }
    }

    return contents, title_bar;
}
