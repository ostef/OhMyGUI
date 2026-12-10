#version 430 core

struct ClipBox {
    vec4 bounds;
    vec4 corner_radiuses;
};

layout(std430) readonly buffer ClipBoxData {
    ClipBox u_clip_boxes[];
};

uniform vec2 u_viewport_size;

uniform vec4 u_rect_bounds;
uniform vec4 u_rect_corner_radiuses;

uniform sampler2D u_texture;

uniform vec2 u_blur_kernel[32];
uniform int u_blur_kernel_size;
uniform vec2 u_blur_direction;

uniform int u_clip_box_index;

out vec4 out_color;

float OpacityFromSDF(float d, float blur) {
    float a = 1 - smoothstep(-blur, blur, d);
    return clamp(a, 0, 1);
}

float RectSDF(vec2 p, vec2 size, vec4 corner_radiuses) {
    corner_radiuses.xy = p.x > 0.0 ? corner_radiuses.yw : corner_radiuses.xz;
    corner_radiuses.x  = p.y > 0.0 ? corner_radiuses.y  : corner_radiuses.x;
    vec2 q = abs(p) - size * 0.5 + corner_radiuses.x;

    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - corner_radiuses.x;
}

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
