shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width : hint_range(0.0, 0.3) = 0.07;
uniform vec4 edge_color : source_color = vec4(1.0, 0.35, 0.13, 1.0);

float noise(vec2 position) {
	return fract(sin(dot(position, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float value = noise(floor(UV * 90.0));
	float edge = step(progress - edge_width, value) * step(value, progress);
	base.rgb = mix(base.rgb, edge_color.rgb, edge);
	base.a *= step(progress, value);
	COLOR = base;
}
