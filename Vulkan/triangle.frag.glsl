#include "common.glsl"

layout(push_constant, std140) uniform Constants {
    vec2 u_viewport_size;
};

layout(set=0, binding=1, std430) readonly buffer ClipBoxData {
    ClipBox u_clip_boxes[];
};

layout(set=1, binding=0) uniform sampler2D u_texture;

layout(location=0) in vec2 tex_coords;
layout(location=1) in vec4 color;
layout(location=2) flat in int clip_box_index;
layout(location=3) in float sdf_texture_blur;
layout(location=4) in float sdf_texture_range;

layout(location=0) out vec4 out_color;

void main() {
    vec2 p = gl_FragCoord.xy;
    p.y = u_viewport_size.y - p.y;

    float aa = length(vec2(dFdx(p.x), dFdy(p.y))) * 0.5;

    vec4 sampled = texture(u_texture, tex_coords);

    if (sdf_texture_blur < 1.0f) {
        out_color = color * sampled;
    } else {
        float blur = max(sdf_texture_blur - 1.0f, 0.0f);
        float d = mix(sdf_texture_range, -sdf_texture_range, sampled.r);
        float a = OpacityFromSDF(d, aa + blur);
        out_color = color;
        out_color.a *= a;
    }

    if (clip_box_index >= 0) {
        ClipBox clip = u_clip_boxes[clip_box_index];
        vec2 position = (clip.bounds.xy + clip.bounds.zw) * 0.5;
        vec2 size = clip.bounds.zw - clip.bounds.xy;

        float d = RectSDF(p - position, size, clip.corner_radiuses);

        float a = OpacityFromSDF(d, aa);

        out_color.a *= a;
    }
}
