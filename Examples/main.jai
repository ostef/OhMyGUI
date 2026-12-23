Enable_Memory_Debugger :: false;

#import "Basic"()(MEMORY_DEBUGGER=Enable_Memory_Debugger);
#import "Math";

OMG :: #import "OhMyGUI";
using,only(.["*"]) OMG;

OMG_SDL :: #import "OhMyGUI/SDL2";
OMG_GL :: #import "OhMyGUI/GL";

#import "SDL";
#import "GL";

#if #exists(__Tracy) {
    Tracy :: __Tracy;
}

#load "gl.jai";
#load "gallery.jai";
#load "draw.jai";
#load "style.jai";
#load "node_editor.jai";
#load "demo.jai";

g_quit := false;
g_window: *Window;
g_node_graph_window: *Window;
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

    InitGL();

    OMG.Init(OMG_SDL.GetPlatformFuncs(), OMG_GL.GetRendererFuncs());
    defer OMG.Terminate();

    g_window = CreateWindow("OhMyGUI", "main_window", 1600, 900, enable_custom_window_decorations=true);
    defer DestroyWindow(g_window);

    // g_node_graph_window = CreateWindow("Node Graph", "node_graph", 1200, 800, enable_custom_window_decorations=false);
    // defer DestroyWindow(g_node_graph_window);

    OMG_GL.Init();
    defer OMG_GL.Terminate();

    InitGallery();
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
            if event.type == SDL_QUIT {
                g_quit = true;
            }

            OMG_SDL.HandleEvent(event);

            if event.type == SDL_WINDOWEVENT && event.window.event == SDL_WINDOWEVENT_CLOSE {
                sdl_window := SDL_GetWindowFromID(event.window.windowID);
                if sdl_window == g_window.sdl_window {
                    g_quit = true;
                }

                if g_node_graph_window != null && sdl_window == g_node_graph_window.sdl_window {
                    DestroyWindow(g_node_graph_window);
                    g_node_graph_window = null;
                }
            }
        }

        #if #exists(Tracy) {
            Tracy.EmitMessage("OMG.NewFrame");
        }
        OMG.NewFrame(g_delta_time);

        window := OMG.GetWindow(g_window.sdl_window);
        if window.has_custom_decorations {
            TitleBar(OMG.GetRoot(window));
        }

        root := OMG.GetRoot(window);
        OMG.DockSpace(root, "dock_space");

        WidgetsGallerySubwindow(window);
        // DrawingExamplesSubwindow(window);
        StyleEditorSubwindow(window);

        WidgetsDemo(window);
        LayoutDemo(window);
        DrawingDemo(window);
        NodeGraphDemo(window);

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

TitleBar :: (parent: *OMG.Node, location := #caller_location) -> *OMG.Node {
    window := parent.window;

    base_background_color := OMG.GetStyle("base", OMG.BoxStyle).fill_colors.top_left;

    title_bar := OMG.GetNode(parent, location);
    {
        OMG.SetChildGap(title_bar, 4);
        OMG.SetChildAlign(title_bar, 0.5, 0.5);
        OMG.SetWidth(title_bar, OMG.SizeFill());
        OMG.SetHeight(title_bar, OMG.SizeFit());

        OMG.SetFillColor(title_bar, base_background_color);

        title_bar.flags |= .Focusable;

        if OMG.HasMouseFocus(title_bar) {
            parent.window.hovered_area = .Draggable;
        }

        title_container := OMG.GetNode(title_bar);
        OMG.SetPadding(title_container, 6, 6, 6, 6);
        OMG.SetSize(title_container, OMG.SizeFill(), OMG.SizeFill());

        text := OMG.Text(title_container, OMG.GetWindowTitle(window));
        OMG.SetWidth(text, OMG.SizeFill());

        Btn_Size :: 30.0;

        button_style := OMG.GetStyle("button_small", OMG.ButtonStyle).*;
        for * button_style.states {
            it.background.corner_radiuses = .{2,2,2,2};
        }

        if OMG.CollapseButton(title_bar, Btn_Size, style=*button_style) {
            SDL_MinimizeWindow(window.platform_handle);
        }

        flags := SDL_GetWindowFlags(window.platform_handle);
        is_maximized := (flags & SDL_WINDOW_MAXIMIZED) != 0;
        if is_maximized {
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

    return title_bar;
}
