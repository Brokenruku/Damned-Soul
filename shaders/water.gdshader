shader_type canvas_item;

uniform float strength : hint_range(0.0, 0.1) = 0.025;
uniform float speed : hint_range(0.0, 3.0) = 0.7;
uniform vec4 water_color : source_color = vec4(0.14, 0.24, 0.3, 0.35);

void fragment() {
	vec2 p = floor(UV * 40.0) / 40.0;
	float wave = sin(p.y * 40.0 + sin(p.x * 14.0 + TIME * speed) * 2.0);
	float edge = smoothstep(0.5, 0.2, abs(p.x - 0.5)) * smoothstep(0.5, 0.15, abs(p.y - 0.5));
	COLOR = vec4(water_color.rgb + wave * strength, water_color.a * edge);
}
