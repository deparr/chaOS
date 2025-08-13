shader_type canvas_item;

void fragment() {
    vec4 color1 = vec4(1.0, 0.3, 1.0, 1.0);
    vec4 color2 = vec4(0.2, 1.0, 0.5, 1.0);
    COLOR = mix(color1, color2, vec4(UV, abs(sin(TIME / 2.0)), 1.0));
}

