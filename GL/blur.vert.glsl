#version 330 core

const vec2 Positions[] = vec2[](
    vec2(0, 1), vec2(1, 1), vec2(1, 0),
    vec2(0, 1), vec2(1, 0), vec2(0, 0)
);

uniform vec4 u_rect_bounds;
uniform vec2 u_viewport_size;

void main() {
    vec2 rect_size = u_rect_bounds.zw - u_rect_bounds.xy;
    vec2 position = Positions[gl_VertexID] * rect_size + u_rect_bounds.xy;

    gl_Position.xy = (position / u_viewport_size) * 2 - vec2(1);
    gl_Position.y *= -1;
    gl_Position.z = 0;
    gl_Position.w = 1;
}
