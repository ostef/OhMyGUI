#import "OhMyGUI";
#import "Vulkan";
#import "Basic";

GetRendererFuncs :: inline () -> RendererFunctions {
    return .{
        InitWindow=InitWindow,
        UninitWindow=UninitWindow,
        CreateRGBA8Texture=CreateRGBA8Texture,
        DestroyTexture=DestroyTexture,
    };
}

#scope_file

Renderer :: struct {
    physical_device: VkPhysicalDevice;
    device: VkDevice;
    allocator: *VkAllocationCallbacks;
}

WindowData :: struct {
    render_target_w: u32;
    render_target_h: u32;

    texture: VkImage;
    texture_view: VkImageView;

    blur_intermediate_texture: VkImage;
    blur_intermediate_texture_view: VkImageView;

    clip_boxes_buffer: VkBuffer;
    vertices_buffer: VkBuffer;
    indices_buffer: VkBuffer;
}

Texture :: struct {
    image: VkImage;
    view: VkImageView;
    memory: VkDeviceMemory;
}

#scope_export

Init :: () {
}

Terminate :: () {
}

Render :: (window: *Window, viewport_w: u32, viewport_h: u32) {
}

CreateRGBA8Texture :: (name: string, data: *void, width: u32, height: u32) -> TextureHandle {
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

    renderer := cast(*Renderer, context.omg.renderer_data);
    error := false;

    create_info: VkImageCreateInfo;
    create_info.imageType = ._2D;
    create_info.samples = ._1_BIT;
    create_info.format = .R8G8B8A8_UNORM;
    create_info.tiling = .OPTIMAL;
    create_info.arrayLayers = 1;
    create_info.mipLevels = 1;
    create_info.extent = .{width, height, 1};
    create_info.sharingMode = .EXCLUSIVE;
    create_info.queueFamilyIndexCount = 1;
    create_info.pQueueFamilyIndices = *renderer.general_purpose_queue_index;
    create_info.usage = .TRANSFER_DST_BIT | .SAMPLED_BIT;

    image: VkImage;
    if vkCreateImage(renderer.device, *create_info, renderer.allocator, *image) != .SUCCESS {
        return null;
    }
    defer if error {
        vkDestroyImage(renderer.device, image, renderer.allocator);
    }

    memory_requirements: VkMemoryRequirements;
    vkGetImageMemoryRequirements(renderer.device, image, *memory_requirements);

    alloc_info: VkMemoryAllocateInfo;
    alloc_info.sType = .MEMORY_ALLOCATE_INFO;
    alloc_info.allocationSize = memory_requirements.size;
    alloc_info.memoryTypeIndex = FindMemoryType(renderer.physical_device, .LOCAL_BIT, memory_requirements.memoryTypeBits);

    memory: VkDeviceMemory;
    if vkAllocateMemory(renderer.device, *alloc_info, renderer.allocator, *memory) != .SUCCESS {
        error = true;
        return null;
    }
    defer if error {
        vkFreeMemory(renderer.device, memory, renderer.allocator);
    }

    if vkBindImageMemory(renderer.device, image, memory, 0) != .SUCCESS {
        error = true;
        return null;
    }

    view_info: VkImageViewCreateInfo;
    view_info.image = image;
    view_info.format = .R8G8B8A8_UNORM;
    view_info.viewType = ._2D;
    view_info.subresourceRange.aspectMask = .COLOR_BIT;
    view_info.subresourceRange.baseMipLevel = 0;
    view_info.subresourceRange.levelCount = image_info.mipLevels;
    view_info.subresourceRange.baseArrayLayer = 0;
    view_info.subresourceRange.layerCount = image_info.arrayLayers;

    view: VkImageView;
    if vkCreateImageView(renderer.device, *view_info, renderer.allocator, *view) != .SUCCESS {
        error = true;
        return null;
    }

    texture := New(Texture);
    texture.image = image;
    texture.view = view;
    texture.memory = memory;

    return texture;
}

DestroyTexture :: (texture: TextureHandle) {
    renderer := cast(*Renderer, context.omg.renderer_data);

    vkDestroyImageView(renderer.device, texture.view, renderer.allocator);
    vkDestroyImage(renderer.device, texture.image, renderer.allocator);
    vkFreeMemory(renderer.device, texture.memory, renderer.allocator);

    free(texture);
}
