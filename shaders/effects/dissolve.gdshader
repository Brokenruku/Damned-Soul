shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width : hint_range(0.0, 0.3) = 0.08;
uniform vec4 edge_color : source_color = vec4(0.55, 0.9, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float n = hash(floor(UV * 64.0));
	float edge = step(progress - edge_width, n) * step(n, progress);
	base.rgb = mix(base.rgb, edge_color.rgb, edge);
	base.a *= step(progress, n);
	COLOR = base;
}
