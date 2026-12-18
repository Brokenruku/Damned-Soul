shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.30;
uniform float vignette_softness : hint_range(0.1, 1.0) = 0.52;
uniform float grain_amount : hint_range(0.0, 0.2) = 0.025;
uniform float grain_size : hint_range(1.0, 3.0) = 1.2;
uniform float chromatic_aberration : hint_range(0.0, 0.01) = 0.0012;
uniform float barrel_distortion : hint_range(0.0, 0.1) = 0.008;
uniform float brightness : hint_range(0.8, 1.2) = 1.02;
uniform float contrast : hint_range(0.8, 1.3) = 1.06;
uniform float saturation : hint_range(0.0, 1.5) = 0.96;
uniform vec3 lift_color : source_color = vec3(0.96, 1.0, 1.04);
uniform vec3 gamma_color : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 gain_color : source_color = vec3(1.03, 1.01, 0.98);
uniform float sharpen_amount : hint_range(0.0, 0.5) = 0.08;

vec2 distort_uv(vec2 uv, float k) {
	vec2 centered = uv - 0.5;
	float r2 = dot(centered, centered);
	return 0.5 + centered * (1.0 + k * r2);
}

void fragment() {
	vec2 uv = clamp(distort_uv(SCREEN_UV, barrel_distortion), vec2(0.001), vec2(0.999));
	vec2 ab = (uv - 0.5) * chromatic_aberration;
	vec3 col;
	col.r = texture(screen_texture, clamp(uv + ab, vec2(0.0), vec2(1.0))).r;
	col.g = texture(screen_texture, uv).g;
	col.b = texture(screen_texture, clamp(uv - ab, vec2(0.0), vec2(1.0))).b;

	if (sharpen_amount > 0.0) {
		vec2 px = SCREEN_PIXEL_SIZE;
		vec3 blur = (
			texture(screen_texture, uv + vec2(px.x, 0.0)).rgb +
			texture(screen_texture, uv - vec2(px.x, 0.0)).rgb +
			texture(screen_texture, uv + vec2(0.0, px.y)).rgb +
			texture(screen_texture, uv - vec2(0.0, px.y)).rgb
		) * 0.25;
		col += (col - blur) * sharpen_amount;
	}

	col = max(col, vec3(0.0));
	col = col * gain_color + (lift_color - 1.0) * 0.06;
	col = pow(max(col, vec3(0.0001)), 1.0 / max(gamma_color, vec3(0.1)));
	col = (col - 0.5) * contrast + 0.5;
	col *= brightness;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(lum), col, saturation);

	float dist = length(uv - 0.5);
	float vig = smoothstep(0.25, 0.25 + vignette_softness, dist);
	col *= 1.0 - vig * vignette_strength;

	vec2 grain_coord = floor(FRAGCOORD.xy / grain_size);
	float noise = fract(sin(dot(grain_coord + fract(TIME) * 17.0, vec2(12.9898, 78.233))) * 43758.5453);
	col += (noise - 0.5) * grain_amount;

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
