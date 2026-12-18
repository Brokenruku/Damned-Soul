shader_type canvas_item;

uniform float strength : hint_range(0.0, 0.15) = 0.032;
uniform float speed : hint_range(0.0, 3.0) = 1.15;
uniform float seed : hint_range(0.0, 100.0) = 0.0;

varying float sway_phase;

void vertex() {
	vec2 world_p = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	float height = 1.0 - UV.y;
	sway_phase = world_p.x * 0.02 + world_p.y * 0.015 + seed;
	VERTEX.x += sin(TIME * speed + sway_phase) * height * strength * 70.0;
}
