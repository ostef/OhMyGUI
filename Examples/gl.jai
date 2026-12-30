#import "GL";

Window :: struct {
    sdl_window: *SDL_Window;
    gl_context: SDL_GLContext;
    current_timestamp_query: int;
    timestamp_queries: [2][2]GLuint;
}

g_windows: [..]*Window;

// Dummy window used to have an OpenGL context even when no windows exist.
// If we don't have this then no texture or shader can be created unless there is a window which means OMG cannot be initialized.
g_dummy_window: Window;

InitRenderer :: () {
    #if SDL_MAJOR_VERSION == 3 {
        g_dummy_window.sdl_window = SDL_CreateWindow("dummy", 10, 10, .OPENGL | .HIDDEN);
    } else {
        g_dummy_window.sdl_window = SDL_CreateWindow("dummy", SDL_WINDOWPOS_UNDEFINED, SDL_WINDOWPOS_UNDEFINED, 10, 10, SDL_WINDOW_OPENGL | SDL_WINDOW_HIDDEN);
    }

    SDL_GL_SetAttribute(.SDL_GL_CONTEXT_PROFILE_MASK, xx SDL_GL_CONTEXT_PROFILE_CORE);
    SDL_GL_SetAttribute(.SDL_GL_CONTEXT_MAJOR_VERSION, 4);
    SDL_GL_SetAttribute(.SDL_GL_CONTEXT_MINOR_VERSION, 3);

    g_dummy_window.gl_context = SDL_GL_CreateContext(g_dummy_window.sdl_window);
    assert(g_dummy_window.gl_context != null, "Could not create OpenGL 4.3 context: %", to_string(SDL_GetError()));

    gl_load(*gl);

    OMG_Renderer.Init();
}

TerminateRenderer :: () {
    OMG_Renderer.Terminate();

    #if SDL_MAJOR_VERSION == 3 {
        SDL_GL_DestroyContext(g_dummy_window.gl_context);
    } else {
        SDL_GL_DeleteContext(g_dummy_window.gl_context);
    }
    SDL_DestroyWindow(g_dummy_window.sdl_window);
}

CreateWindow :: (title: string, str_id: string, width: s32, height: s32, enable_custom_window_decorations: bool) -> *Window {
    window := New(Window);
    array_add(*g_windows, window);

    #if SDL_MAJOR_VERSION == 3 {
        window.sdl_window = SDL_CreateWindow(to_c_string(title ,, temp), width, height, .OPENGL | .HIDDEN | .RESIZABLE);
    } else {
        window.sdl_window = SDL_CreateWindow(to_c_string(title ,, temp), SDL_WINDOWPOS_UNDEFINED, SDL_WINDOWPOS_UNDEFINED, width, height, SDL_WINDOW_OPENGL | SDL_WINDOW_HIDDEN | SDL_WINDOW_RESIZABLE);
    }

    SDL_GL_SetAttribute(.SDL_GL_CONTEXT_PROFILE_MASK, xx SDL_GL_CONTEXT_PROFILE_CORE);
    SDL_GL_SetAttribute(.SDL_GL_CONTEXT_MAJOR_VERSION, 4);
    SDL_GL_SetAttribute(.SDL_GL_CONTEXT_MINOR_VERSION, 3);
    SDL_GL_SetAttribute(.SDL_GL_SHARE_WITH_CURRENT_CONTEXT, 1); // Share objects with the dummy context

    window.gl_context = SDL_GL_CreateContext(window.sdl_window);

    glGenQueries(xx (window.timestamp_queries.count * 2), xx window.timestamp_queries.data);

    // Make first query result not cause an error
    for queries, query_backbuffer_index: window.timestamp_queries {
        for queries {
            glQueryCounter(it, GL_TIMESTAMP);

            name := tprint("Query 'Frame Time %, Backbuffer %'", ifx it_index == 0 then "Start" else "End", query_backbuffer_index);
            glObjectLabel(GL_QUERY, it, xx name.count, name.data);
        }
    }

    omg_window := OMG.CreateWindow(str_id, window.sdl_window);

    if enable_custom_window_decorations {
        OMG.EnableCustomWindowDecorations(omg_window);
    }

    SDL_ShowWindow(window.sdl_window);

    return window;
}

DestroyWindow :: (window: *Window) {
    if !window {
        return;
    }

    omg_window := OMG.GetWindow(window.sdl_window);
    if omg_window {
        OMG.DestroyWindow(omg_window);
    }

    glDeleteQueries(xx (window.timestamp_queries.count * 2), xx window.timestamp_queries.data);

    if SDL_GL_GetCurrentContext() == window.gl_context {
        SDL_GL_MakeCurrent(g_dummy_window.sdl_window, g_dummy_window.gl_context);
    }

    #if SDL_MAJOR_VERSION == 3 {
        SDL_GL_DestroyContext(window.gl_context);
    } else {
        SDL_GL_DeleteContext(window.gl_context);
    }
    SDL_DestroyWindow(window.sdl_window);

    array_ordered_remove_by_value(*g_windows, window);
    free(window);
}

RenderWindows :: () {
    g_gpu_time = 0;

    for g_windows {
        SDL_GL_MakeCurrent(it.sdl_window, it.gl_context);

        last_query_index := it.current_timestamp_query - (it.timestamp_queries.count - 1);
        if last_query_index < 0 {
            last_query_index += it.timestamp_queries.count;
        }

        start_time, end_time: s64;
        glGetQueryObjecti64v(it.timestamp_queries[last_query_index][0], GL_QUERY_RESULT, *start_time);
        glGetQueryObjecti64v(it.timestamp_queries[last_query_index][1], GL_QUERY_RESULT, *end_time);
        elapsed := end_time - start_time;

        g_gpu_time = max(g_gpu_time, cast(float, elapsed / 1_000_000_000.0));

        glQueryCounter(it.timestamp_queries[it.current_timestamp_query][0], GL_TIMESTAMP);

        w, h: s32;
        SDL_GetWindowSize(it.sdl_window, *w, *h);

        omg_window := OMG.GetWindow(it.sdl_window);
        OMG_Renderer.Render(omg_window, xx w, xx h);

        glQueryCounter(it.timestamp_queries[it.current_timestamp_query][1], GL_TIMESTAMP);

        it.current_timestamp_query = (it.current_timestamp_query + 1) % it.timestamp_queries.count;
    }

    for g_windows {
        SDL_GL_MakeCurrent(it.sdl_window, it.gl_context);
        SDL_GL_SwapWindow(it.sdl_window);
    }
}
