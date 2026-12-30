#include "common.glsl"

const vec2 Positions[] = vec2[](
    vec2(0, 1), vec2(1, 1), vec2(1, 0),
    vec2(0, 1), vec2(1, 0), vec2(0, 0)
);

layout(push_constants, std430) uniform Constants {
    vec2 u_viewport_size;
    vec4 u_rect_bounds;
    vec4 u_rect_corner_radiuses;
    int u_clip_box_index;
};
layout(set=0, binding=0, std430) uniform BlurParams {
    int u_blur_kernel_size;
    vec2 u_blur_direction;
    vec2 u_blur_kernel[32];
};

void main() {
    vec2 rect_size = u_rect_bounds.zw - u_rect_bounds.xy;
    vec2 position = Positions[gl_VertexID] * rect_size + u_rect_bounds.xy;

    gl_Position.xy = (position / u_viewport_size) * 2 - vec2(1);
    gl_Position.y *= -1;
    gl_Position.z = 0;
    gl_Position.w = 1;
}
