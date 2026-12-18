shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 water_deep : source_color = vec4(0.035, 0.11, 0.105, 0.88);
uniform vec4 water_shallow : source_color = vec4(0.08, 0.22, 0.19, 0.78);
uniform float refraction_strength : hint_range(0.0, 0.03) = 0.006;
uniform float wave_speed : hint_range(0.0, 2.0) = 0.45;
uniform vec2 light_dir = vec2(-0.6, -0.8);
uniform vec4 specular_color : source_color = vec4(0.75, 0.92, 1.0, 1.0);

varying vec2 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 p = floor(world_pos / 4.0) * 4.0 * 0.02;
	float t = TIME * wave_speed;
	float n1 = noise(p * 1.4 + vec2(t * 0.7, -t * 0.35));
	float n2 = noise(p * 2.6 + vec2(-t * 0.5, t * 0.6) + n1 * 0.8);
	float ripple = sin(p.y * 2.2 + n2 * 4.5 - t * 1.4);
	vec2 normal_xy = vec2(n1 - n2, ripple * 0.45);

	vec2 ref_uv = clamp(SCREEN_UV + normal_xy * refraction_strength, vec2(0.001), vec2(0.999));
	vec3 refracted = texture(screen_texture, ref_uv).rgb;

	vec2 refl_uv = clamp(vec2(SCREEN_UV.x + normal_xy.x * 0.003, 1.0 - SCREEN_UV.y), vec2(0.001), vec2(0.999));
	vec3 reflected = texture(screen_texture, refl_uv).rgb * 0.14;

	float variation = clamp(n2 * 0.7 + ripple * 0.15, 0.0, 1.0);
	vec3 base_water = mix(water_deep.rgb, water_shallow.rgb, variation);
	vec3 water_col = mix(refracted, base_water, 0.72) + reflected;

	float fresnel = pow(1.0 - abs(normal_xy.y) * 0.3, 3.0) * 0.16;
	vec2 n_norm = normalize(vec2(normal_xy.x * 0.6, 1.0));
	float spec = pow(max(dot(n_norm, normalize(light_dir)), 0.0), 16.0) * 0.35;

	vec3 final_col = water_col + specular_color.rgb * (spec + fresnel * 0.35);
	COLOR = vec4(clamp(final_col, 0.0, 1.0), mix(water_deep.a, water_shallow.a, variation));
}
