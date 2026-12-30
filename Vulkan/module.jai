// Vulkan renderer implementation
// We want to keep this small, it's here mainly as a reference or if your main source
// of rendering commands is OhMyGUI (in that case the examples vulkan.jai is also important).
// When integrating OhMyGUI into a game engine using Vulkan you most likely want to
// have your own renderer implementation.

// @Todo: debug names and markers

#import "OhMyGUI";
#import "Vulkan";
#import "Basic";

GetRendererFuncs :: inline () -> RendererFunctions {
    return .{
        InitWindow=InitWindow,
        UninitWindow=UninitWindow,

        CreateRGBA8Texture = (name: string, data: *void, width: u32, height: u32) -> TextureHandle {
            texture, ok := CreateTexture(name, data, width, height, .TransferDst | .Sampled);
            if !ok {
                return 0;
            }

            ptr := New(Texture);
            ptr.* = texture;

            return xx ptr;
        },

        DestroyTexture = (handle: TextureHandle) {
            texture := cast(*Texture, handle);
            DestroyTexture(texture);
            free(texture);
        },
    };
}

#scope_file

Renderer :: struct {
    physical_device: VkPhysicalDevice;
    device: VkDevice;
    allocator: VmaAllocator;
    allocation_cb: *VkAllocationCallbacks;

    general_purpose_queue_index: u32;

    num_frames_in_flight: int;
    frame_in_flight: int;

    sampler: VkSampler;
    white_texture: Texture;

    desc_set_layout: VkDescriptorSetLayout;
    frame_desc_pools: []VkDescriptorPool;

    triangle_vert_shader: VkShaderModule;
    triangle_frag_shader: VkShaderModule;

    draw_triangles_pipeline: VkPipeline;
    draw_triangles_pipeline_layout: VkPipelineLayout;
}

WindowData :: struct {
    render_target_w: u32;
    render_target_h: u32;
    blur_render_target: Texture;

    frame_buffers: []Buffer;
}

#scope_export

RendererInitParams :: struct {
    physical_device: VkPhysicalDevice;
    device: VkDevice;
    allocator: VmaAllocator;
    allocation_cb: *VkAllocationCallbacks;

    general_purpose_queue_index: u32; ///> Index of a queue that can do graphics and transfer

    num_frames_in_flight := 2;
}

/**
 * @brief Initialize the Vulkan renderer. Must be called before OhMyGUI's Init.
 */
Init :: (params: RendererInitParams) -> bool {
    using renderer := New(Renderer);
    context.omg.renderer_data = renderer;

    physical_device = params.physical_device;
    device = params.device;
    allocator = params.allocator;
    allocation_cb = params.allocation_cb;
    general_purpose_queue_index = params.general_purpose_queue_index;
    num_frames_in_flight = params.num_frames_in_flight;

    // Create the descriptor set layout
    desc_set_layout_binding: VkDescriptorSetLayoutBinding;
    desc_set_layout_binding.binding = 0;
    desc_set_layout_binding.descriptorType = .COMBINED_IMAGE_SAMPLER;
    desc_set_layout_binding.descriptorCount = 1;
    desc_set_layout_binding.stageFlags = .FRAGMENT_BIT;

    desc_set_layout_info: VkDescriptorSetLayoutCreateInfo;
    desc_set_layout_info.bindingCount = 1;
    desc_set_layout_info.pBindings = *desc_set_layout_binding;

    if vkCreateDescriptorSetLayout(device, *desc_set_layout_info, allocation_cb, *desc_set_layout) != .SUCCESS {
        return false;
    }

    // Create a descriptor pool for each frame in flight
    frame_desc_pools = NewArray(num_frames_in_flight, VkDescriptorPool);

    for * pool: frame_desc_pools {
        pool_info: VkDescriptorPoolCreateInfo;
        pool_info.maxSets = 128;

        desc_pool_image_sampler_size: VkDescriptorPoolSize;
        desc_pool_image_sampler_size.type = .COMBINED_IMAGE_SAMPLER;
        desc_pool_image_sampler_size.descriptorCount = 128;

        pool_info.poolSizeCount = 1;
        pool_info.pPoolSizes = *desc_pool_image_sampler_size;

        if vkCreateDescriptorPool(device, *pool_info, allocation_cb, pool) != .SUCCESS {
            return false;
        }
    }

    // Create sampler
    sampler_info: VkSamplerCreateInfo;
    sampler_info.minFilter = .LINEAR;
    sampler_info.magFilter = .LINEAR;
    sampler_info.mipmapMode = .LINEAR;
    sampler_info.addressModeU = .CLAMP_TO_EDGE;
    sampler_info.addressModeV = .CLAMP_TO_EDGE;
    sampler_info.addressModeW = .CLAMP_TO_EDGE;

    if vkCreateSampler(device, *sampler_info, allocation_cb, *sampler) != .SUCCESS {
        return false;
    }

    // Create white texture
    white: u32 = 0xffffffff;
    white_texture = CreateTexture("White Texture", *white, 1, 1, .TransferDst | .Sampled);

    ShaderStage :: enum {
        Vertex;
        Fragment;
    }

    EmbedShader :: (filename: string, stage: ShaderStage, location := #caller_location) -> []u32 {
        #import "Process";

        args: [..]string;
        args.allocator = temp;
        array_add(*args, "glslc");
        array_add(*args, "-O");
        array_add(*args, "-std=460");
        array_add(*args, "--target-env=vulkan1.3");
        if #complete stage == {
        case .Vertex;   array_add(*args, "-fshader-stage=vert");
        case .Fragment; array_add(*args, "-fshader-stage=frag");
        }

        absolute_filename := sprint("%/%", #filepath, filename);
        array_add(*args, absolute_filename);

        array_add(*args, "-o", "-");

        result, stdout, stderr := run_command(..args, capture_and_return_output=true);

        if result.exit_code != 0 {
            #import "Compiler";

            compiler_report(tprint("Could not compile shader '%':\n%", filename, stderr), loc=location);
        }

        assert(stdout.count % 4 == 0, "Invalid SPIR-V output");

        data := add_global_data(xx stdout, .READ_ONLY);

        code: []u32;
        code.data = xx data.data;
        code.count = data.count / 4;

        return code;
    }

    LoadShader :: (name: string, code: []u32) -> VkShaderModule {
        renderer := cast(*Renderer, context.omg.renderer_data);

        shader_info: VkShaderModuleCreateInfo;
        shader_info.codeSize = xx (code.count * size_of(u32));
        shader_info.pCode = code.data;

        module: VkShaderModule;
        if vkCreateShaderModule(renderer.device, *shader_info, renderer.allocation_cb, *module) != .SUCCESS {
            return null;
        }

        return module;
    }

    // Load shaders
    Triangle_Vertex_Shader :: #run EmbedShader("triangle.vert.glsl", .Vertex);
    renderer.triangle_vert_shader = LoadShader("OhMyGUI Triangle Vertex", Triangle_Vertex_Shader);
    if !renderer.triangle_vert_shader {
        return false;
    }

    Triangle_Fragment_Shader :: #run EmbedShader("triangle.frag.glsl", .Fragment);
    renderer.triangle_frag_shader = LoadShader("OhMyGUI Triangle Fragment", Triangle_Fragment_Shader);
    if !renderer.triangle_frag_shader {
        return false;
    }

    // Create pipelines

    return true;
}

Terminate :: () {
    using renderer := cast(*Renderer, context.omg.renderer_data);

    vkDestroyShaderModule(device, triangle_frag_shader, allocation_cb);
    vkDestroyShaderModule(device, triangle_vert_shader, allocation_cb);

    DestroyTexture(*white_texture);
    vkDestroySampler(device, sampler, allocation_cb);

    vkDestroyDescriptorSetLayout(device, desc_set_layout, allocation_cb);

    for frame_desc_pools {
        vkDestroyDescriptorPool(device, it, allocation_cb);
    }
    free(frame_desc_pools.data);

    free(context.omg.renderer_data);
    context.omg.renderer_data = null;
}

#scope_file

CreatePipeline :: () {
}

#scope_export

RenderTarget :: struct {
    view: VkImageView;
    format: VkFormat;
    width: u32;
    height: u32;
}

/**
 * @brief Render a Window to a specified render target and into a command buffer.
 *
 * Render a Window to a specified render target and into a command buffer.
 * The render target should be in COLOR_ATTACHMENT_OPTIMAL image layout and usable for sampling.
 */
Render :: (window: *Window, command_buffer: VkCommandBuffer, render_target: RenderTarget) {
    renderer := cast(*Renderer, context.omg.renderer_data);

        window_data := cast(*WindowData, window.renderer_data);

    defer window_data.frame_in_flight = (window_data.frame_in_flight + 1) % renderer.num_frames_in_flight;

    if window_data.render_target_w != render_target.width
    || window_data.render_target_h != render_target.height {
        RecreateRenderTargets(window_data, render_target.width, render_target.height);
    }

    draw_list := *window.draw_list;

    clip_boxes_size := cast(u64, draw_list.clip_boxes.count * size_of(ClipBox));
    vertices_size   := cast(u64, draw_list.vertices.count   * size_of(Vertex));
    indices_size    := cast(u64, draw_list.indices.count    * size_of(u32));

    buffer := *window_data.frame_buffers[renderer.frame_in_flight];
    if buffer.size < clip_boxes_size + vertices_size + indices_size {
        DestroyBuffer(buffer);

        // Round to 10k
        Granularity :: 10 * 1024;
        size := clip_boxes_size + vertices_size + indices_size;
        size = (size / Granularity + 1) * Granularity;

        buffer.* = CreateBuffer(tprint("Window % frame buffer %", FormatInt.{value=window.id, base=16}, renderer.frame_in_flight), size);
    }

    clip_boxes_offset: u64;
    vertices_offset: u64;
    indices_offset: u64;
    // @Todo: populate buffer

    BeginRenderPass :: (command_buffer: VkCommandBuffer, view: VkImageView, width: u32, height: u32, clear: bool) {
        color_attachment: VkRenderingAttachmentInfo;
        color_attachment.imageView = view;
        color_attachment.imageLayout = .ATTACHMENT_OPTIMAL_KHR;
        color_attachment.loadOp = ifx clear then .CLEAR else .LOAD;
        color_attachment.storeOp = .STORE;

        render_info: VkRenderingInfo;
        render_info.layerCount = 1;
        render_info.colorAttachmentCount = 1;
        render_info.pColorAttachments = *color_attachment;
        render_info.renderArea.extent = .{width=xx width, height=xx height};

        vkCmdBeginRendering(command_buffer, *render_info);
    }

    EndRenderPass :: (command_buffer: VkCommandBuffer) {
        vkCmdEndRendering(command_buffer);
    }

    BeginRenderPass(command_buffer, render_target.view, render_target.width, render_target.height, clear=true);

    viewport_size: Vec2f = .{xx render_target.width, xx render_target.height};
    vkCmdBindVertexBuffers(command_buffer, 0, 1, *buffer.buffer, *vertices_offset);
    vkCmdBindIndexBuffer(command_buffer, buffer.buffer, indices_offset, .UINT32);

    // @Todo: reuse descriptor sets that already exist for a specific texture
    CreateDescriptorSet :: (pool: VkDescriptorPool, texture: VkImageView) -> VkDescriptorSet {
        renderer := cast(*Renderer, context.omg.renderer_data);

        info: VkDescriptorSetAllocateInfo;
        info.descriptorPool = pool;
        info.descriptorSetCount = 1;
        info.pSetLayouts = *renderer.desc_set_layout;

        set: VkDescriptorSet;
        if vkAllocateDescriptorSets(renderer.device, *info, *set) != .SUCCESS {
            return null;
        }

        write: VkWriteDescriptorSet;
        write.dstSet = set;
        write.dstBinding = 0;
        write.descriptorCount = 1;
        write.descriptorType = .COMBINED_IMAGE_SAMPLER;

        image_info: VkDescriptorImageInfo;
        image_info.sampler = renderer.sampler;
        image_info.imageView = texture;
        image_info.imageLayout = .READ_ONLY_OPTIMAL;
        write.imageInfo = *image_info;

        vkUpdateDescriptorSets(renderer.device, 1, *write, 0, null);

        return set;
    }

    desc_pool := renderer.frame_descriptor_pools[renderer.frame_in_flight];

    current_pipeline: VkPipeline;
    current_texture: VkImageView;
    for draw_list.draw_commands {
        if #complete it.kind == {
        case .DrawTriangles;
            reset_pipeline := false;
            if current_pipeline != renderer.draw_triangles_pipeline {
                vkCmdBindPipeline(command_buffer, .GRAPHICS, renderer.draw_triangles_pipeline);
                vkCmdPushConstants(command_buffer, renderer.draw_triangles_pipeline_layout, .VERTEX_BIT | .FRAGMENT_BIT, 0, size_of(Vec2f), *viewport_size);

                reset_pipeline = true;
                current_pipeline = renderer.draw_triangles_pipeline;
            }

            texture := cast(*Texture, it.draw_triangles.texture);
            if reset_pipeline || current_texture != texture.view {
                current_texture = texture.view;

                set := ifx !current_texture
                    then CreateDescriptorSet(desc_pool, renderer.white_texture.view)
                    else CreateDescriptorSet(desc_pool, current_texture);

                vkCmdBindDescriptorSets(command_buffer, .GRAPHICS, renderer.draw_triangles_pipeline_layout, 0, set, 0, null);
            }

            vkCmdDrawIndexed(command_buffer, it.draw_triangles.num_indices, 1, it.draw_triangles.index_offset, 0, 0);

        case .BlurRenderTarget;
        //     EndRenderPass(command_buffer);

        //     vkCmdBindPipeline(command_buffer, .GRAPHICS, renderer.blur_render_target_pipeline);
        //     current_pipeline = renderer.blur_render_target_pipeline;

        //     BeginRenderPass(command_buffer, window_data.blur_render_target.view, render_target.width, render_target.height, clear=true);

        //     vkCmdDraw(command_buffer, 6, 1, 0, 0);

        //     EndRenderPass(command_buffer);

        //     BeginRenderPass(command_buffer, render_target.view, render_target.width, render_target.height, clear=false);
        }
    }

    EndRenderPass(command_buffer);
}

InitWindow :: (window: *Window) {
    renderer := cast(*Renderer, context.omg.renderer_data);

    data := New(WindowData);
    window.renderer_data = data;

    // Buffers are actually created and allocated in the Render function
    data.frame_buffers = NewArray(renderer.num_frames_in_flight, Buffer);
}

UninitWindow :: (window: *Window) {
    data := cast(*WindowData, window.renderer_data);

    DestroyTexture(*data.blur_render_target);

    for * data.frame_buffers {
        DestroyBuffer(it);
    }

    free(data);
    window.renderer_data = null;
}

RecreateRenderTargets :: (data: *WindowData, width: u32, height: u32) {
    DestroyTexture(*data.blur_render_target);

    data.render_target_w = width;
    data.render_target_h = height;
    data.blur_render_target = CreateTexture(
        tprint("Window % blur render target", FormatInt.{value=window.id, base=16}),
        null, data.render_target_w, data.render_target_h,
        .Sampled | .ColorAttachment
    );
}

FindMemoryType :: (physical_device: VkPhysicalDevice, properties: VkMemoryPropertyFlags, type_bits: u32) -> u32 {
    prop: VkPhysicalDeviceMemoryProperties;
    vkGetPhysicalDeviceMemoryProperties(physical_device, *prop);

    i: u32;
    while i < prop.memoryTypeCount {
        defer i += 1;
        if (prop.memoryTypes[i].propertyFlags & properties) == properties && type_bits & (1 << i) {
            return i;
        }
    }

    return 0xffffffff;
}

Texture :: struct {
    image: VkImage;
    allocation: VmaAllocation;
    view: VkImageView;
}

TextureUsage :: enum_flags {
    TransferDst;
    Sampled;
    ColorAttachment;
}

CreateTexture :: (name: string, data: *void, width: u32, height: u32, usage: TextureUsage) -> Texture, bool {
    renderer := cast(*Renderer, context.omg.renderer_data);
    error := false;

    image_info: VkImageCreateInfo;
    image_info.imageType = ._2D;
    image_info.samples = ._1_BIT;
    image_info.format = .R8G8B8A8_UNORM;
    image_info.tiling = .OPTIMAL;
    image_info.arrayLayers = 1;
    image_info.mipLevels = 1;
    image_info.extent = .{width, height, 1};
    image_info.sharingMode = .EXCLUSIVE;
    image_info.queueFamilyIndexCount = 1;
    image_info.pQueueFamilyIndices = *renderer.general_purpose_queue_index;

    if usage & .TransferDst {
        image_info.usage |= .TRANSFER_DST_BIT;
    }
    if usage & .Sampled {
        image_info.usage |= .SAMPLED_BIT;
    }
    if usage & .ColorAttachment {
        image_info.usage |= .COLOR_ATTACHMENT_BIT;
    }

    alloc_info: VmaAllocationCreateInfo;
    alloc_info.usage = .AUTO;
    alloc_info.flags = .DEDICATED_MEMORY_BIT;
    alloc_info.priority = 1;

    image: VkImage;
    allocation: VmaAllocation;
    if vmaCreateImage(renderer.allocator, *image_info, *alloc_info, *image, *allocation, null) != .SUCCESS {
        return .{}, false;
    }

    defer if error {
        vmaDestroyImage(renderer.allocator, image, allocation);
    }

    view_info: VkImageViewCreateInfo;
    view_info.image = image;
    view_info.format = image_info.format;
    view_info.viewType = ._2D;
    view_info.subresourceRange.aspectMask = .COLOR_BIT;
    view_info.subresourceRange.baseMipLevel = 0;
    view_info.subresourceRange.levelCount = image_info.mipLevels;
    view_info.subresourceRange.baseArrayLayer = 0;
    view_info.subresourceRange.layerCount = image_info.arrayLayers;

    view: VkImageView;
    if vkCreateImageView(renderer.device, *view_info, renderer.allocation_cb, *view) != .SUCCESS {
        error = true;
        return .{}, false;
    }

    texture: Texture;
    texture.image = image;
    texture.view = view;
    texture.allocation = allocation;

    return texture, true;
}

DestroyTexture :: (texture: *Texture) {
    renderer := cast(*Renderer, context.omg.renderer_data);

    vkDestroyImageView(renderer.device, texture.view, renderer.allocation_cb);
    vmaDestroyImage(renderer.allocator, texture.image, texture.allocation);
}

Buffer :: struct {
    buffer: VkBuffer;
    allocation: VmaAllocation;
    size: u64;
}

CreateBuffer :: (name: string, size: u64) -> Buffer, bool {
    renderer := cast(*Renderer, context.omg.renderer_data);
    error := false;

    buffer_info: VkBufferCreateInfo;
    buffer_info.size = size;
    buffer_info.usage = .UNIFORM_BUFFER_BIT | .STORAGE_BUFFER_BIT | .INDEX_BUFFER_BIT | .VERTEX_BUFFER_BIT;
    buffer_info.sharingMode = .EXCLUSIVE;
    buffer_info.queueFamilyIndexCount = 1;
    buffer_info.pQueueFamilyIndices = *renderer.general_purpose_queue_index;

    alloc_info: VmaAllocationCreateInfo;
    alloc_info.usage = .AUTO;
    alloc_info.flags = .HOST_ACCESS_SEQUENTIAL_WRITE_BIT | .MAPPED_BIT;

    buffer: VkBuffer;
    allocation: VmaAllocation;
    if vmaCreateBuffer(renderer.allocator, *buffer_info, *alloc_info, *buffer, *allocation, null) != .SUCCESS {
        error = true;
        return .{}, false;
    }

    buffer: Buffer;
    buffer.buffer = buffer;
    buffer.allocation = allocation;

    return buffer, true;
}

DestroyBuffer :: (buffer: *Buffer) {
    renderer := cast(*Renderer, context.omg.renderer_data);

    vmaDestroyBuffer(renderer.allocator, buffer.buffer, buffer.allocation);
}
