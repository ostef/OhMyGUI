#import "OhMyGUI";
#import "GL";
#import "Basic";
#import "String";

GetRendererFuncs :: inline () -> RendererFunctions {
    return .{
        InitWindow=InitWindow,
        UninitWindow=UninitWindow,
        CreateRGBA8Texture=CreateRGBA8Texture,
        DestroyTexture=DestroyTexture,
    };
}

#scope_module

g_white_texture: GLuint;

g_triangle_shader: GLuint;
g_blur_shader: GLuint;

// Buffers are shared between GL contexts, so they can be released from any context.
// Vertex array objects are not, see Render.
WindowData :: struct {
    render_target_w: u32;
    render_target_h: u32;

    texture: GLuint;
    framebuffer: GLuint;

    blur_intermediate_texture: GLuint;
    blur_intermediate_framebuffer: GLuint;

    clip_boxes_buffer: GLuint;
    vertices_buffer: GLuint;
    indices_buffer: GLuint;
}

InitWindow :: (window: *Window) {
    data := New(WindowData);
    glGenBuffers(1, *data.clip_boxes_buffer);
    glGenBuffers(1, *data.vertices_buffer);
    glGenBuffers(1, *data.indices_buffer);

    glGenTextures(1, *data.texture);
    glGenTextures(1, *data.blur_intermediate_texture);

    window.renderer_data = data;
}

UninitWindow :: (window: *Window) {
    data := cast(*WindowData, window.renderer_data);
    if !data {
        return;
    }

    glDeleteTextures(1, *data.texture);
    glDeleteTextures(1, *data.blur_intermediate_texture);
    glDeleteFramebuffers(1, *data.framebuffer);
    glDeleteFramebuffers(1, *data.blur_intermediate_framebuffer);

    glDeleteBuffers(1, *data.clip_boxes_buffer);
    glDeleteBuffers(1, *data.vertices_buffer);
    glDeleteBuffers(1, *data.indices_buffer);

    free(data);
    window.renderer_data = null;
}

CreateVertexArray :: (vertices_buffer: GLuint, indices_buffer: GLuint) -> GLuint {
    vao: GLuint;
    glGenVertexArrays(1, *vao);
    glBindVertexArray(vao);

    glBindBuffer(GL_ARRAY_BUFFER, vertices_buffer);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, indices_buffer);

    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, size_of(Vertex), cast(*void, 0));

    glEnableVertexAttribArray(1);
    glVertexAttribPointer(1, 2, GL_FLOAT, GL_FALSE, size_of(Vertex), cast(*void, 8));

    glEnableVertexAttribArray(2);
    glVertexAttribPointer(2, 4, GL_UNSIGNED_BYTE, GL_TRUE, size_of(Vertex), cast(*void, 16));

    glEnableVertexAttribArray(3);
    glVertexAttribPointer(3, 1, GL_FLOAT, GL_FALSE, size_of(Vertex), cast(*void, 20));

    glEnableVertexAttribArray(4);
    glVertexAttribPointer(4, 1, GL_FLOAT, GL_FALSE, size_of(Vertex), cast(*void, 24));

    glEnableVertexAttribArray(5);
    glVertexAttribIPointer(5, 1, GL_INT, size_of(Vertex), cast(*void, 28));

    return vao;
}

LoadShader :: (name: string, vertex_source: string, fragment_source: string) -> GLuint {
    status, log_length: GLint;

    vertex_shader := glCreateShader(GL_VERTEX_SHADER);
    defer glDeleteShader(vertex_shader);

    fragment_shader := glCreateShader(GL_FRAGMENT_SHADER);
    defer glDeleteShader(fragment_shader);

    vertex_name := tprint("Vertex Shader '%'", name);
    glObjectLabel(GL_SHADER, vertex_shader, xx vertex_name.count, vertex_name.data);

    fragment_name := tprint("Fragment Shader '%'", name);
    glObjectLabel(GL_SHADER, fragment_shader, xx fragment_name.count, fragment_name.data);

    vertex_length := cast(s32, vertex_source.count);
    glShaderSource(vertex_shader, 1, *vertex_source.data, *vertex_length);
    glCompileShader(vertex_shader);

    glGetShaderiv(vertex_shader, GL_COMPILE_STATUS, *status);
    glGetShaderiv(vertex_shader, GL_INFO_LOG_LENGTH, *log_length);
    if !status {
        log: *u8 = alloc(log_length + 1 ,, temp);
        glGetShaderInfoLog(vertex_shader, xx log_length, null, log);

        message := string.{log_length, log};

        log_error("Could not compile vertex shader '%': %", name, message);

        return 0;
    }

    fragment_length := cast(s32, fragment_source.count);
    glShaderSource(fragment_shader, 1, *fragment_source.data, *fragment_length);
    glCompileShader(fragment_shader);

    glGetShaderiv(fragment_shader, GL_COMPILE_STATUS, *status);
    glGetShaderiv(fragment_shader, GL_INFO_LOG_LENGTH, *log_length);
    if !status {
        log: *u8 = alloc(log_length + 1 ,, temp);
        glGetShaderInfoLog(fragment_shader, xx log_length, null, log);

        message := string.{log_length, log};

        log_error("Could not compile fragment shader '%': %", name, message);

        return 0;
    }

    program := glCreateProgram();

    program_name := tprint("Shader Program '%'", name);
    glObjectLabel(GL_PROGRAM, program, xx program_name.count, program_name.data);

    glAttachShader(program, vertex_shader);
    defer glDetachShader(program, vertex_shader);

    glAttachShader(program, fragment_shader);
    defer glDetachShader(program, fragment_shader);

    glLinkProgram(program);

    glGetProgramiv(program, GL_LINK_STATUS, *status);
    glGetProgramiv(program, GL_INFO_LOG_LENGTH, *log_length);
    if !status {
        log: *u8 = alloc(log_length + 1 ,, temp);
        glGetProgramInfoLog(program, xx log_length, null, log);

        message := string.{log_length, log};

        log_error("Could not compile shader '%': %", name, message);

        return 0;
    }

    clip_boxes_index := glGetProgramResourceIndex(program, GL_SHADER_STORAGE_BLOCK, "ClipBoxData");
    if clip_boxes_index != GL_INVALID_INDEX {
        glShaderStorageBlockBinding(program, clip_boxes_index, 0);
    }

    return program;
}

#scope_export

/**
 * @brief Initialize the renderer.
 *
 * Initialize the renderer. Must be called with an active GL context. Shaders and textures are created once
 * and used by all windows, so every GL context passed to Render must share objects with this context (e.g.
 * SDL_GL_SHARE_WITH_CURRENT_CONTEXT).
 */
Init :: () {
    Common :: #run EmbedFileContents("GL/common.glsl");

    Triangle_Vertex_Source :: #run EmbedFileContents("GL/triangle.vert.glsl");
    Triangle_Fragment_Source :: #run EmbedFileContents("GL/triangle.frag.glsl");

    triangle_vertex_source := tprint("%\n%", Common, Triangle_Vertex_Source);
    triangle_fragment_source := tprint("%\n%", Common, Triangle_Fragment_Source);

    g_triangle_shader = LoadShader("OhMyGUI UI", triangle_vertex_source, triangle_fragment_source);
    assert(g_triangle_shader != 0, "Could not load OhMyGUI UI shader");

    Blur_Vertex_Source :: #run EmbedFileContents("GL/blur.vert.glsl");
    Blur_Fragment_Source :: #run EmbedFileContents("GL/blur.frag.glsl");

    blur_vertex_source := tprint("%\n%", Common, Blur_Vertex_Source);
    blur_fragment_source := tprint("%\n%", Common, Blur_Fragment_Source);

    g_blur_shader = LoadShader("OhMyGUI Blur", blur_vertex_source, blur_fragment_source);
    assert(g_blur_shader != 0, "Could not load OhMyGUI Blur shader");

    white: u32 = 0xffffffff;
    g_white_texture = xx CreateRGBA8Texture("White Texture", *white, 1, 1);
}

Terminate :: () {
    glDeleteProgram(g_triangle_shader);
    g_triangle_shader = 0;

    glDeleteProgram(g_blur_shader);
    g_blur_shader = 0;

    glDeleteTextures(1, *g_white_texture);
}

/**
 * @brief Render a Window's draw list into the current framebuffer.
 *
 * Render a Window's draw list into the current framebuffer.
 * The GL context associated with the window must be active.
 */
Render :: (window: *Window, viewport_w: u32, viewport_h: u32) {
    data := cast(*WindowData, window.renderer_data);

    if viewport_w != data.render_target_w || viewport_h != data.render_target_h {
        data.render_target_w = viewport_w;
        data.render_target_h = viewport_h;

        glBindTexture(GL_TEXTURE_2D, data.texture);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, viewport_w, viewport_h, 0, GL_RGBA, GL_UNSIGNED_BYTE, null);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

        glBindTexture(GL_TEXTURE_2D, data.blur_intermediate_texture);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, viewport_w, viewport_h, 0, GL_RGBA, GL_UNSIGNED_BYTE, null);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

        glBindTexture(GL_TEXTURE_2D, 0);

        if !data.framebuffer {
            glGenFramebuffers(1, *data.framebuffer);
            glBindFramebuffer(GL_FRAMEBUFFER, data.framebuffer);
            glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, data.texture, 0);
        }

        if !data.blur_intermediate_framebuffer {
            glGenFramebuffers(1, *data.blur_intermediate_framebuffer);
            glBindFramebuffer(GL_FRAMEBUFFER, data.blur_intermediate_framebuffer);
            glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, data.blur_intermediate_texture, 0);
        }
    }

    draw_list := *window.draw_list;
    if draw_list.indices.count <= 0 {
        return;
    }

    glViewport(0, 0, xx viewport_w, xx viewport_h);

    glDisable(GL_DEPTH_TEST);
    glDisable(GL_CULL_FACE);
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    glBlendEquation(GL_FUNC_ADD);

    glActiveTexture(GL_TEXTURE0);

    glBindBuffer(GL_SHADER_STORAGE_BUFFER, data.clip_boxes_buffer);
    clip_boxes_size := draw_list.clip_boxes.count * size_of(ClipBox);
    glBufferData(GL_SHADER_STORAGE_BUFFER, xx clip_boxes_size, draw_list.clip_boxes.data, GL_DYNAMIC_DRAW);
    glBindBuffer(GL_SHADER_STORAGE_BUFFER, 0);

    glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 0, data.clip_boxes_buffer);
    defer glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 0, 0);

    // Vertex array objects are not shared between GL contexts, and we can't know which context
    // will be current when the window is destroyed, so create a temporary one each frame.
    vao := CreateVertexArray(data.vertices_buffer, data.indices_buffer);
    defer {
        glBindVertexArray(0);
        glBindBuffer(GL_ARRAY_BUFFER, 0);
        glDeleteVertexArrays(1, *vao);
    }

    vertices_size := draw_list.vertices.count * size_of(Vertex);
    glBufferData(GL_ARRAY_BUFFER, xx vertices_size, draw_list.vertices.data, GL_DYNAMIC_DRAW);

    indices_size := draw_list.indices.count * size_of(u32);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, xx indices_size, draw_list.indices.data, GL_DYNAMIC_DRAW);

    current_texture: GLuint;
    current_shader: GLuint;
    first_draw := true;

    glBindFramebuffer(GL_FRAMEBUFFER, data.framebuffer);
    glClearColor(0, 0, 0, 0);
    glClear(GL_COLOR_BUFFER_BIT);

    defer {
        // Blit the contents of out framebuffer to the default window framebuffer
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, 0);
        glBindFramebuffer(GL_READ_FRAMEBUFFER, data.framebuffer);
        glBlitFramebuffer(0, 0, xx viewport_w, xx viewport_h, 0, 0, xx viewport_w, xx viewport_h, GL_COLOR_BUFFER_BIT, GL_NEAREST);
        glBindFramebuffer(GL_FRAMEBUFFER, 0);
    }

    for draw_list.draw_commands {
        if #complete it.kind == {
        case .DrawTriangles;
            if it.draw_triangles.num_indices <= 0 {
                continue;
            }

            if current_shader != g_triangle_shader {
                current_shader = g_triangle_shader;

                glUseProgram(g_triangle_shader);

                u_viewport_size := glGetUniformLocation(g_triangle_shader, "u_viewport_size");
                u_texture := glGetUniformLocation(g_triangle_shader, "u_texture");

                glUniform2f(u_viewport_size, xx viewport_w, xx viewport_h);
                glUniform1i(u_texture, 0);
            }

            if first_draw || current_texture != it.draw_triangles.texture.handle {
                first_draw = false;
                current_texture = xx it.draw_triangles.texture.handle;

                if !it.draw_triangles.texture.handle {
                    glBindTexture(GL_TEXTURE_2D, g_white_texture);
                } else {
                    glBindTexture(GL_TEXTURE_2D, xx it.draw_triangles.texture.handle);
                }
            }

            indices_offset := it.draw_triangles.index_offset * size_of(u32);
            glDrawElements(GL_TRIANGLES, xx it.draw_triangles.num_indices, GL_UNSIGNED_INT, cast(*void, indices_offset));

        case .BlurRenderTarget;
            kernel: [32]Vec2f;
            blur_size := clamp(it.blur_render_target.blur_size, 2, xx kernel.count);
            blur_kernel_count := GenerateGaussianBlurKernel(kernel, blur_size);

            if current_shader != g_blur_shader {
                current_shader = g_blur_shader;
                glUseProgram(g_blur_shader);
            }

            u_viewport_size := glGetUniformLocation(g_blur_shader, "u_viewport_size");
            u_rect_bounds := glGetUniformLocation(g_blur_shader, "u_rect_bounds");
            u_rect_corner_radiuses := glGetUniformLocation(g_blur_shader, "u_rect_corner_radiuses");
            u_texture := glGetUniformLocation(g_blur_shader, "u_texture");
            u_blur_kernel := glGetUniformLocation(g_blur_shader, "u_blur_kernel");
            u_blur_kernel_size := glGetUniformLocation(g_blur_shader, "u_blur_kernel_size");
            u_blur_direction := glGetUniformLocation(g_blur_shader, "u_blur_direction");
            u_clip_box_index := glGetUniformLocation(g_blur_shader, "u_clip_box_index");

            glUniform2f(u_viewport_size, xx viewport_w, xx viewport_h);
            glUniform1i(u_texture, 0);
            glUniform2fv(u_blur_kernel, kernel.count, xx kernel.data);
            glUniform1i(u_blur_kernel_size, xx blur_kernel_count);
            glUniform1i(u_clip_box_index, it.blur_render_target.clip_box_index);

            // Horizontal pass
            glBindFramebuffer(GL_FRAMEBUFFER, data.blur_intermediate_framebuffer);
            glBindTexture(GL_TEXTURE_2D, data.texture);
            glUniform2f(u_blur_direction, 1 / cast(float, viewport_w), 0);

            inflated_bounds := InflateRect(it.blur_render_target.bounds, blur_size);
            glUniform4fv(u_rect_bounds, 1, xx *inflated_bounds);
            glUniform4f(u_rect_corner_radiuses, 0, 0, 0, 0);

            glClearColor(0, 0, 0, 0);
            glClear(GL_COLOR_BUFFER_BIT);

            glDrawArrays(GL_TRIANGLES, 0, 6);

            // Vertical pass
            glBindFramebuffer(GL_FRAMEBUFFER, data.framebuffer);
            glBindTexture(GL_TEXTURE_2D, data.blur_intermediate_texture);
            glUniform2f(u_blur_direction, 0, 1 / cast(float, viewport_h));
            glUniform4fv(u_rect_bounds, 1, xx *it.blur_render_target.bounds);
            glUniform4fv(u_rect_corner_radiuses, 1, xx *it.blur_render_target.corner_radiuses);

            glDrawArrays(GL_TRIANGLES, 0, 6);

            current_texture = data.blur_intermediate_texture;
        }
    }
}

CreateRGBA8Texture :: (name: string, data: *void, width: u32, height: u32) -> TextureHandle {
    result: GLuint;
    glCreateTextures(GL_TEXTURE_2D, 1, *result);
    glTextureStorage2D(result, 1, GL_RGBA8, width, height);
    glTextureSubImage2D(result, 0, 0, 0, width, height, GL_RGBA, GL_UNSIGNED_BYTE, data);

    glTextureParameteri(result, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTextureParameteri(result, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTextureParameteri(result, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTextureParameteri(result, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

    glObjectLabel(GL_TEXTURE, result, xx name.count, name.data);

    return result;
}

DestroyTexture :: (texture: TextureHandle) {
    gl_texture: GLuint = xx texture;
    glDeleteTextures(1, *gl_texture);
}
