shader_type canvas_item;

uniform vec2 light_position = vec2(0.2, 0.1);
uniform float intensity : hint_range(0.0, 1.0) = 0.16;
uniform float decay : hint_range(0.5, 1.0) = 0.94;
uniform float density : hint_range(0.1, 2.0) = 0.85;
uniform vec4 ray_color : source_color = vec4(0.68, 0.82, 1.0, 1.0);

void fragment() {
	vec2 delta = (SCREEN_UV - light_position) * density / 18.0;
	vec2 uv = SCREEN_UV;
	float illumination = 1.0;
	float accum = 0.0;
	for (int i = 0; i < 18; i++) {
		uv -= delta;
		float radial = 1.0 - smoothstep(0.0, 0.85, length(uv - light_position));
		float band = 0.5 + 0.5 * sin(atan(uv.y - light_position.y, uv.x - light_position.x) * 9.0 + TIME * 0.25);
		accum += radial * band * illumination;
		illumination *= decay;
	}
	float alpha = clamp((accum / 18.0) * intensity, 0.0, 0.45);
	COLOR = vec4(ray_color.rgb, alpha);
}
