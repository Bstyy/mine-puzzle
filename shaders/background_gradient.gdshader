shader_type canvas_item;

void fragment() {
    vec3 top_color = vec3(0.031, 0.055, 0.125);
    vec3 bottom_color = vec3(0.129, 0.102, 0.263);

    float gradient = UV.y;
    vec3 color = mix(top_color, bottom_color, gradient);

    COLOR = vec4(color, 1.0);
}