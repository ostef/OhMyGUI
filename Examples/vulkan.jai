#import "Vulkan";

Window :: struct {
    sdl_window: *SDL_Window;

    surface: VkSurfaceKHR;

    swapchain: VkSwapchainKHR;
    swapchain_format: VkFormat;
    swapchain_extent: VkExtent2D;
    swapchain_textures: []struct {
        width, height: u32;
        view: VkImageView;
        image: VkImage;
    };
    swapchain_image_acquired_semaphores: []VkSemaphore;
    swapchain_image_ready_for_present_semaphores: []VkSemaphore;
    frame_swapchain_image_index: u32;
}

Num_Frames_In_Flight :: 2;

g_windows: [..]*Window;
g_renderer: struct {
    instance: VkInstance;

    debug_messenger: VkDebugUtilsMessengerEXT;

    physical_device: VkPhysicalDevice;
    device: VkDevice;

    general_purpose_queue_index: u32;
    present_queue_index: u32;
    general_purpose_queue: VkQueue;
    present_queue: VkQueue;

    frame_in_flight_fences: []VkFence;
    frame_in_flight: int;
    allocator: VmaAllocator;
}

InitRenderer :: () {
    Required_Extensions :: (*u8).[
        "VK_EXT_debug_utils",
    ];

    Wanted_Layers :: (*u8).[
        "VK_LAYER_KHRONOS_validation",
    ];

    #if SDL_MAJOR_VERSION == 3 {
        dummy_window := SDL_CreateWindow("dummy", 10, 10, .VULKAN | .HIDDEN);
    } else {
        dummy_window := SDL_CreateWindow("dummy", SDL_WINDOWPOS_UNDEFINED, SDL_WINDOWPOS_UNDEFINED, 10, 10, SDL_WINDOW_VULKAN | SDL_WINDOW_HIDDEN);
    }
    defer SDL_DestroyWindow(dummy_window);

    result: VkResult;

    // Create instance
    app_info: VkApplicationInfo;
    app_info.pApplicationName = "OhMyGUI";
    app_info.applicationVersion = VK_MAKE_VERSION(0,1,0);
    app_info.pEngineName = "OhMyGUI";
    app_info.engineVersion = VK_MAKE_VERSION(0,1,0);
    app_info.apiVersion = VK_API_VERSION_1_3;

    extensions: [..]*u8;
    extensions.allocator = temp;

    num_extensions: u32;
    sdl_extensions: **u8;

    #if SDL_MAJOR_VERSION == 3 {
        sdl_extensions = SDL_Vulkan_GetInstanceExtensions(*num_extensions);
    } else {
        SDL_Vulkan_GetInstanceExtensions :: (window : *SDL_Window, num_extensions : *u32, extensions : **u8) -> SDL_bool #foreign SDL2;

        SDL_Vulkan_GetInstanceExtensions(dummy_window, *num_extensions, null);

        sdl_extensions = alloc(size_of(*u8) * num_extensions);
        SDL_Vulkan_GetInstanceExtensions(dummy_window, *num_extensions, sdl_extensions);
    }

    if num_extensions > 0 && sdl_extensions {
        for i: 0..num_extensions - 1 {
            array_add(*extensions, sdl_extensions[i]);
        }
    }

    for Required_Extensions {
        array_add(*extensions, it);
    }

    // Make sure validation layers are available
    num_available_layers: u32;
    vkEnumerateInstanceLayerProperties(*num_available_layers, null);

    available_layers := NewArray(num_available_layers, VkLayerProperties ,, temp);
    vkEnumerateInstanceLayerProperties(*num_available_layers, available_layers.data);

    layers: [..]*u8;
    layers.allocator = temp;

    for Wanted_Layers {
        found_layer := false;
        for available: available_layers {
            if to_string(available.layerName.data) == to_string(it) {
                found_layer = true;
                break;
            }
        }

        if !found_layer {
            log("Could not find validation layer '%'", to_string(it), flags=.WARNING);
        } else {
            array_add(*layers, it);
        }
    }

    for layers {
        log("Using layer '%'", to_string(it));
    }

    inst_info: VkInstanceCreateInfo;
    inst_info.pApplicationInfo = *app_info;
    inst_info.enabledLayerCount = xx layers.count;
    inst_info.ppEnabledLayerNames = layers.data;
    inst_info.enabledExtensionCount = xx extensions.count;
    inst_info.ppEnabledExtensionNames = extensions.data;

    debug_info: VkDebugUtilsMessengerCreateInfoEXT;
    debug_info.messageSeverity = .VERBOSE_BIT_EXT | .WARNING_BIT_EXT | .ERROR_BIT_EXT;
    debug_info.messageType = .GENERAL_BIT_EXT | .VALIDATION_BIT_EXT | .PERFORMANCE_BIT_EXT;
    debug_info.pfnUserCallback = VulkanDebugCallback;
    debug_info.pUserData = *context;

    inst_info.pNext = *debug_info;

    for extensions {
        log("Using extension '%'", to_string(it));
    }

    result = vkCreateInstance(*inst_info, null, *g_renderer.instance);
    assert(result == .SUCCESS, "vkCreateInstance failed");

    // Setup debug messenger
    vkCreateDebugUtilsMessengerEXT := cast(PFN_vkCreateDebugUtilsMessengerEXT, vkGetInstanceProcAddr(g_renderer.instance, "vkCreateDebugUtilsMessengerEXT"));
    if vkCreateDebugUtilsMessengerEXT {
        result = vkCreateDebugUtilsMessengerEXT(g_renderer.instance, *debug_info, null, *g_renderer.debug_messenger);
        assert(result == .SUCCESS, "vkCreateDebugUtilsMessengerEXT failed");
    }

    // Create dummy surface
    dummy_surface: VkSurfaceKHR;
    #if SDL_MAJOR_VERSION == 3 {
        // Create a dummy surface
        if !SDL_Vulkan_CreateSurface(dummy_window, g_renderer.instance, null, *dummy_surface) {
            log_error("Could not create dummy window surface");
            exit(1);
        }
    } else {
        SDL_Vulkan_CreateSurface :: (window : *SDL_Window, instance : VkInstance, surface : *VkSurfaceKHR) -> SDL_bool #foreign SDL2;

        if !SDL_Vulkan_CreateSurface(dummy_window, g_renderer.instance, *dummy_surface) {
            log_error("Could not create dummy window surface");
            exit(1);
        }
    }

    defer vkDestroySurfaceKHR(g_renderer.instance, dummy_surface, null);

    // Choose physical device
    num_physical_devices: u32;
    vkEnumeratePhysicalDevices(g_renderer.instance, *num_physical_devices, null);
    assert(num_physical_devices > 0, "No GPU");

    physical_devices := NewArray(num_physical_devices, VkPhysicalDevice ,, temp);
    vkEnumeratePhysicalDevices(g_renderer.instance, *num_physical_devices, physical_devices.data);

    best_score := -1;
    best_device: VkPhysicalDevice;
    for physical_devices {
        score := GetPhysicalDeviceScore(it, dummy_surface);
        if score > 0 && score > best_score {
            best_device = it;
            best_score = score;
        }
    }

    if best_device == VK_NULL_HANDLE {
        log_error("Could not find a suitable device");
        exit(1);
    }

    props: VkPhysicalDeviceProperties;
    vkGetPhysicalDeviceProperties(best_device, *props);

    log("Using device '%'", to_string(props.deviceName.data));
    g_renderer.physical_device = best_device;

    // Create logical device
    queue_family_indices := FindQueueFamilies(g_renderer.physical_device, dummy_surface);
    g_renderer.general_purpose_queue_index = xx queue_family_indices.general_purpose;
    g_renderer.present_queue_index = xx queue_family_indices.present;

    families_to_create := u32.[xx queue_family_indices.general_purpose, xx queue_family_indices.present];
    queue_create_info: [families_to_create.count]VkDeviceQueueCreateInfo;
    queue_priority := 1.0;
    for * queue_create_info {
        it.queueFamilyIndex = families_to_create[it_index];
        it.queueCount = 1;
        it.pQueuePriorities = *queue_priority;
    }

    device_features: VkPhysicalDeviceFeatures;
    device_features.fillModeNonSolid = VK_TRUE;
    device_features.samplerAnisotropy = VK_TRUE;
    // Make out of bounds reads return 0s and out of bounds writes a noop
    device_features.robustBufferAccess = VK_TRUE;
    // Allow passing image2D to functions (not possible otherwise as the standard
    // does not define a way to declare an argument with the image format)
    device_features.shaderStorageImageReadWithoutFormat = VK_TRUE;
    device_features.shaderStorageImageWriteWithoutFormat = VK_TRUE;

    device_info: VkDeviceCreateInfo;
    device_info.pQueueCreateInfos = queue_create_info.data;
    device_info.queueCreateInfoCount = queue_create_info.count;
    device_info.pEnabledFeatures = *device_features;

    device_info.ppEnabledExtensionNames = Required_Device_Extensions.data;
    device_info.enabledExtensionCount = Required_Device_Extensions.count;
    device_info.enabledLayerCount = xx layers.count;
    device_info.ppEnabledLayerNames = layers.data;

    vulkan12_features: VkPhysicalDeviceVulkan12Features;
    vulkan12_features.shaderOutputLayer = VK_TRUE;
    vulkan12_features.descriptorBindingPartiallyBound = VK_TRUE;
    vulkan12_features.hostQueryReset = VK_TRUE;
    device_info.pNext = *vulkan12_features;

    vulkan13_features: VkPhysicalDeviceVulkan13Features;
    vulkan13_features.dynamicRendering = VK_TRUE;
    vulkan13_features.shaderDemoteToHelperInvocation = VK_TRUE;
    vulkan12_features.pNext = *vulkan13_features;

    if vkCreateDevice(g_renderer.physical_device, *device_info, null, *g_renderer.device) != .SUCCESS {
        log_error("Could not create logical device");
        exit(1);
    }

    vkGetDeviceQueue(g_renderer.device, xx queue_family_indices.general_purpose, 0, *g_renderer.general_purpose_queue);
    vkGetDeviceQueue(g_renderer.device, xx queue_family_indices.present, 0, *g_renderer.present_queue);

    g_renderer.frame_in_flight_fences = NewArray(Num_Frames_In_Flight, VkFence);
    for * g_renderer.frame_in_flight_fences {
        create_info: VkFenceCreateInfo;
        create_info.flags = .SIGNALED_BIT;
        vkCreateFence(g_renderer.device, *create_info, null, it);

        // SetDebugName(it.*, TPrint("Fence 'Frame % rendered'", it_index));
    }

    allocator_info: VmaAllocatorCreateInfo;
    allocator_info.physicalDevice = g_renderer.physical_device;
    allocator_info.device = g_renderer.device;
    allocator_info.instance = g_renderer.instance;
    allocator_info.vulkanApiVersion = VK_API_VERSION_1_3;
    if vmaCreateAllocator(*allocator_info, *g_renderer.allocator) != .SUCCESS {
        log_error("Could not create VMA allocator");
        exit(1);
    }

    // OMG_Renderer.Init(.{
    //     physical_device=g_renderer.physical_device,
    //     device=g_renderer.device,
    //     allocator=g_renderer.allocator,
    //     general_purpose_queue_index=g_renderer.general_purpose_queue_index,
    //     num_frames_in_flight=Num_Frames_In_Flight,
    // });

    log("Initialized Vulkan 1.3 renderer");
}

GetPhysicalDeviceScore :: (device: VkPhysicalDevice, surface: VkSurfaceKHR) -> int {
    props: VkPhysicalDeviceProperties;
    vkGetPhysicalDeviceProperties(device, *props);

    features: VkPhysicalDeviceFeatures;
    vkGetPhysicalDeviceFeatures(device, *features);

    // For systems with multiple discrete GPU, we could look at individual features to account for the score

    score := 1;
    if props.deviceType == .DISCRETE_GPU {
        score += 1000;
    }
    if props.deviceType == .INTEGRATED_GPU {
        score += 10;
    }

    queue_families := FindQueueFamilies(device, surface);
    if queue_families.general_purpose < 0 {
        score = 0;
    }
    if queue_families.present < 0 {
        score = 0;
    }

    if !CheckDeviceExtensionSupport(device) {
        score = 0;
    } else {
        swapchain_support := QuerySwapchainSupportDetails(device, surface);
        if swapchain_support.formats.count == 0 || swapchain_support.present_modes.count == 0 {
            score = 0;
        }
    }

    types := string.[
        "other",
        "integrated GPU",
        "discrete GPU",
        "virtual GPU",
        "CPU",
    ];

    log("Found device % '%', score: %", types[props.deviceType], to_string(props.deviceName.data), score);

    return score;
}

QueueFamilyIndices :: struct {
    general_purpose: int = -1;
    present: int = -1;
}

FindQueueFamilies :: (device: VkPhysicalDevice, surface: VkSurfaceKHR) -> QueueFamilyIndices {
    indices: QueueFamilyIndices;

    queue_family_count: u32;
    vkGetPhysicalDeviceQueueFamilyProperties(device, *queue_family_count, null);

    queue_families := NewArray(queue_family_count, VkQueueFamilyProperties ,, temp);
    vkGetPhysicalDeviceQueueFamilyProperties(device, *queue_family_count, queue_families.data);

    for queue_families {
        // log("Family %, count=%", it.queueFlags, it.queueCount);

        if it.queueFlags & (.GRAPHICS_BIT | .TRANSFER_BIT | .COMPUTE_BIT) == (.GRAPHICS_BIT | .TRANSFER_BIT | .COMPUTE_BIT) {
            indices.general_purpose = it_index;
        }

        present_supported: VkBool32;
        vkGetPhysicalDeviceSurfaceSupportKHR(device, xx it_index, surface, *present_supported);

        if present_supported {
            indices.present = it_index;
        }
    }

    return indices;
}

Required_Device_Extensions :: (*u8).[
    VK_KHR_SWAPCHAIN_EXTENSION_NAME,
];

CheckDeviceExtensionSupport :: (device: VkPhysicalDevice) -> bool {
    num_extensions: u32;
    vkEnumerateDeviceExtensionProperties(device, null, *num_extensions, null);

    available_extensions := NewArray(num_extensions, VkExtensionProperties ,, temp);
    vkEnumerateDeviceExtensionProperties(device, null, *num_extensions, available_extensions.data);

    for Required_Device_Extensions {
        found := false;
        for avail: available_extensions {
            if to_string(avail.extensionName.data) == to_string(it) {
                found = true;
                break;
            }
        }

        if !found {
            return false;
        }
    }

    return true;
}

TerminateRenderer :: () {
}

VulkanDebugCallback :: (
    severity: VkDebugUtilsMessageSeverityFlagBitsEXT,
    type: VkDebugUtilsMessageTypeFlagsEXT,
    callback_data: *VkDebugUtilsMessengerCallbackDataEXT,
    user_data: *void
) -> VkBool32 #c_call {
    ctx := cast(*#Context, user_data).*;
    push_context,defer_pop ctx;

    if severity & .ERROR_BIT_EXT {
        log_error("%", to_string(callback_data.pMessage));
        assert(false, "Vulkan error");
    } else if severity & .WARNING_BIT_EXT {
        log("%", to_string(callback_data.pMessage), flags=.WARNING);
    }

    return VK_FALSE;
}

CreateWindow :: (title: string, str_id: string, width: s32, height: s32, enable_custom_window_decorations: bool) -> *Window {
    window := New(Window);
    array_add(*g_windows, window);

    #if SDL_MAJOR_VERSION == 3 {
        window.sdl_window = SDL_CreateWindow(to_c_string(title ,, temp), width, height, .VULKAN | .HIDDEN | .RESIZABLE);

        if !SDL_Vulkan_CreateSurface(window.sdl_window, g_renderer.instance, null, *window.surface) {
            log_error("Could not create window surface");
            return null;
        }
    } else {
        window.sdl_window = SDL_CreateWindow(to_c_string(title ,, temp), SDL_WINDOWPOS_UNDEFINED, SDL_WINDOWPOS_UNDEFINED, width, height, SDL_WINDOW_VULKAN | SDL_WINDOW_HIDDEN | SDL_WINDOW_RESIZABLE);

        SDL_Vulkan_CreateSurface :: (window : *SDL_Window, instance : VkInstance, surface : *VkSurfaceKHR) -> SDL_bool #foreign SDL2;

        if !SDL_Vulkan_CreateSurface(window.sdl_window, g_renderer.instance, *window.surface) {
            log_error("Could not create window surface");
            return null;
        }
    }


    return window;
}

DestroyWindow :: (window: *Window) {
}

SwapchainSupportDetails :: struct {
    capabilities: VkSurfaceCapabilitiesKHR;
    formats: []VkSurfaceFormatKHR;
    present_modes: []VkPresentModeKHR;
}

QuerySwapchainSupportDetails :: (device: VkPhysicalDevice, surface: VkSurfaceKHR) -> SwapchainSupportDetails {
    details: SwapchainSupportDetails;

    vkGetPhysicalDeviceSurfaceCapabilitiesKHR(device, surface, *details.capabilities);

    num_formats: u32;
    vkGetPhysicalDeviceSurfaceFormatsKHR(device, surface, *num_formats, null);

    details.formats = NewArray(num_formats, VkSurfaceFormatKHR ,, temp);
    vkGetPhysicalDeviceSurfaceFormatsKHR(device, surface, *num_formats, details.formats.data);

    num_present_modes: u32;
    vkGetPhysicalDeviceSurfacePresentModesKHR(device, surface, *num_present_modes, null);

    details.present_modes = NewArray(num_present_modes, VkPresentModeKHR ,, temp);
    vkGetPhysicalDeviceSurfacePresentModesKHR(device, surface, *num_present_modes, details.present_modes.data);

    return details;
}

ChooseSwapchainSurfaceFormat :: (available: []VkSurfaceFormatKHR) -> int {
    for available {
        if it.format == .B8G8R8A8_UNORM && it.colorSpace == .COLOR_SPACE_SRGB_NONLINEAR_KHR {
            return it_index;
        }
    }

    return -1;
}

ChooseSwapchainPresentMode :: (available: []VkPresentModeKHR) -> VkPresentModeKHR {
    if !array_find(available, .FIFO_RELAXED_KHR) {
        return .FIFO_RELAXED_KHR;
    }

    return .FIFO_KHR;
}

ChooseSwapchainExtent :: (window: *SDL_Window, capabilities: VkSurfaceCapabilitiesKHR) -> VkExtent2D {
    result: VkExtent2D;

    if capabilities.currentExtent.width != 0xffffffff {
        result = capabilities.currentExtent;
    } else {
        w, h: s32;
        SDL_GetWindowSize(window, *w, *h);

        result.width = xx w;
        result.height = xx h;
    }

    result.width = clamp(result.width, capabilities.minImageExtent.width, capabilities.maxImageExtent.width);
    result.height = clamp(result.height, capabilities.minImageExtent.height, capabilities.maxImageExtent.height);

    return result;
}

/*
CreateSwapchain :: (window: *Window) {
    swapchain_support := QuerySwapchainSupportDetails(g_renderer.physical_device, gfx_window.surface);
    caps := swapchain_support.capabilities;

    surface_format_index := ChooseSwapchainSurfaceFormat(swapchain_support.formats);
    if surface_format_index < 0 {
        log_error("No suitable swapchain surface format found");
        exit(1);
    }

    surface_format := swapchain_support.formats[surface_format_index];
    present_mode := ChooseSwapchainPresentMode(swapchain_support.present_modes);
    extent := ChooseSwapchainExtent(window, caps);
    image_count: u32 = 2;
    if caps.maxImageCount > 0 && image_count > caps.maxImageCount {
        image_count = caps.maxImageCount;
    }
    if image_count < caps.minImageCount {
        image_count = caps.minImageCount;
    }

    swapchain_create_info: VkSwapchainCreateInfoKHR;
    swapchain_create_info.surface = gfx_window.surface;
    swapchain_create_info.minImageCount = image_count;
    swapchain_create_info.imageFormat = surface_format.format;
    swapchain_create_info.imageColorSpace = surface_format.colorSpace;
    swapchain_create_info.imageExtent = extent;
    swapchain_create_info.imageArrayLayers = 1;
    swapchain_create_info.imageUsage = .COLOR_ATTACHMENT_BIT | .TRANSFER_DST_BIT;

    swapchain_queue_families: [2]u32 = .[g_renderer.general_purpose_queue_index, g_renderer.present_queue_index];
    if g_renderer.general_purpose_queue_index != g_renderer.present_queue_index {
        // Let Vulkan manage ownership if the queues differ, because we don't want to bother for now
        swapchain_create_info.imageSharingMode = .CONCURRENT;
        swapchain_create_info.queueFamilyIndexCount = 2;
        swapchain_create_info.pQueueFamilyIndices = swapchain_queue_families.data;
    } else {
        swapchain_create_info.imageSharingMode = .EXCLUSIVE;
    }

    swapchain_create_info.preTransform = caps.currentTransform;
    swapchain_create_info.compositeAlpha = .OPAQUE_BIT_KHR;

    swapchain_create_info.presentMode = present_mode;
    swapchain_create_info.clipped = VK_TRUE;

    if vkCreateSwapchainKHR(g_renderer.device, *swapchain_create_info, null, *gfx_window.swapchain) != .SUCCESS {
        log_error("Could not create swapchain");
        exit(1);
    }

    log("Created swapchain: %, %x%", MakeGfxPixelFormat(swapchain_create_info.imageFormat), swapchain_create_info.imageExtent.width, swapchain_create_info.imageExtent.height);

    gfx_window.swapchain_format = MakeGfxPixelFormat(surface_format.format);
    gfx_window.swapchain_extent = extent;

    num_images: u32;
    vkGetSwapchainImagesKHR(g_renderer.device, gfx_window.swapchain, *num_images, null);

    images := NewArray(num_images, VkImage ,, temp);
    vkGetSwapchainImagesKHR(g_renderer.device, gfx_window.swapchain, *num_images, images.data);

    gfx_window.swapchain_textures = NewArray(num_images, GfxTexture, initialize=true);
    for * gfx_window.swapchain_textures {
        it.image = images[it_index];

        create_info: VkImageViewCreateInfo;
        create_info.image = it.image;
        create_info.viewType = ._2D;
        create_info.format = MakeVkFormat(gfx_window.swapchain_format);
        create_info.subresourceRange.aspectMask = .COLOR_BIT;
        create_info.subresourceRange.baseMipLevel = 0;
        create_info.subresourceRange.levelCount = 1;
        create_info.subresourceRange.baseArrayLayer = 0;
        create_info.subresourceRange.layerCount = 1;

        if vkCreateImageView(g_renderer.device, *create_info, null, *it.image_view) != .SUCCESS {
            Panic("Could not create swapchain image view %", it_index);
        }

        it.desc.type = .Texture2D;
        it.desc.pixel_format = gfx_window.swapchain_format;
        it.desc.width = gfx_window.swapchain_extent.width;
        it.desc.height = gfx_window.swapchain_extent.height;
        it.desc.usage = .ColorAttachment;

        // SetDebugName(it.image, TPrint("Image 'Swapchain %'", it_index));
        // SetDebugName(it.image_view, TPrint("Image View 'Swapchain %'", it_index));
    }

    gfx_window.swapchain_image_ready_for_present_semaphores = NewArray(num_images, VkSemaphore);
    for * gfx_window.swapchain_image_ready_for_present_semaphores {
        create_info: VkSemaphoreCreateInfo;
        vkCreateSemaphore(g_renderer.device, *create_info, null, it);

        // SetDebugName(it.*, TPrint("Semaphore 'Swapchain image % ready for present'", it_index));
    }

    gfx_window.swapchain_image_acquired_semaphores = NewArray(Num_Frames_In_Flight, VkSemaphore);
    for * gfx_window.swapchain_image_acquired_semaphores {
        create_info: VkSemaphoreCreateInfo;
        vkCreateSemaphore(g_renderer.device, *create_info, null, it);

        // SetDebugName(it.*, TPrint("Semaphore 'Frame % swapchain image available'", it_index));
    }
}
*/

RenderWindows :: () {
}

#if OS == .LINUX {

#run {
    #import "POSIX";
    #import "Compiler";
    set_build_options_dc(.{append_linker_arguments=.[tprint("-L%/lib", to_string(getenv("VULKAN_SDK")))]});
}

}

