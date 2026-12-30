#include "common.glsl"

layout(push_constants, std430) uniform Constants {
    vec2 u_viewport_size;
    vec4 u_rect_bounds;
    vec4 u_rect_corner_radiuses;

    vec2 u_blur_kernel[32];
    int u_blur_kernel_size;
    vec2 u_blur_direction;

    int u_clip_box_index;
};

layout(std430) readonly buffer ClipBoxData {
    ClipBox u_clip_boxes[];
};

layout(set=0, binding=0) uniform sampler2D u_texture;

layout(location=0) out vec4 out_color;

void main() {
    vec2 p = gl_FragCoord.xy;
    p.y = u_viewport_size.y - p.y;

    float aa = length(vec2(dFdx(p.x), dFdy(p.y))) * 0.5;

    vec2 tex_coords = gl_FragCoord.xy / u_viewport_size;

    vec3 color = u_blur_kernel[0].x * texture(u_texture, tex_coords).rgb;
    for (int i = 1; i < u_blur_kernel_size; i += 1) {
        float weight = u_blur_kernel[i].x;
        float offset = u_blur_kernel[i].y;

        color += weight * texture(u_texture, tex_coords - offset * u_blur_direction).rgb;
        color += weight * texture(u_texture, tex_coords + offset * u_blur_direction).rgb;
    }

    vec2 rect_position = (u_rect_bounds.xy + u_rect_bounds.zw) * 0.5;
    vec2 rect_size = u_rect_bounds.zw - u_rect_bounds.xy;
    float d = RectSDF(p - rect_position, rect_size, u_rect_corner_radiuses);

    float a = OpacityFromSDF(d, aa);

    out_color = vec4(color, a);

    if (u_clip_box_index >= 0) {
        ClipBox clip = u_clip_boxes[u_clip_box_index];
        vec2 position = (clip.bounds.xy + clip.bounds.zw) * 0.5;
        vec2 size = clip.bounds.zw - clip.bounds.xy;

        float d = RectSDF(p - position, size, clip.corner_radiuses);

        float a = OpacityFromSDF(d, aa);

        out_color.a *= a;
    }
}
