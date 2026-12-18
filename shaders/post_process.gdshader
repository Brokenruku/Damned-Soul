shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.2;
uniform float grain_amount : hint_range(0.0, 0.15) = 0.012;
uniform float chromatic_aberration : hint_range(0.0, 0.02) = 0.001;
uniform float brightness : hint_range(0.5, 1.5) = 1.0;
uniform float contrast : hint_range(0.5, 1.5) = 1.04;
uniform float saturation : hint_range(0.0, 2.0) = 0.92;
uniform float bloom_threshold : hint_range(0.0, 1.0) = 0.65;
uniform float bloom_intensity : hint_range(0.0, 1.0) = 0.12;

float brightness_value(vec3 value) {
	return max(value.r, max(value.g, value.b));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 base = texture(screen_texture, uv).rgb;
	vec2 offset = (uv - 0.5) * chromatic_aberration;
	base.r = texture(screen_texture, uv + offset).r;
	base.b = texture(screen_texture, uv - offset).b;
	vec3 bloom = vec3(0.0);
	vec2 px = SCREEN_PIXEL_SIZE * 3.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec3 value = texture(screen_texture, uv + vec2(float(x), float(y)) * px).rgb;
			float amount = max(0.0, brightness_value(value) - bloom_threshold);
			bloom += value * amount / 9.0;
		}
	}
	base += bloom * bloom_intensity;
	base = (base - 0.5) * contrast + 0.5;
	base *= brightness;
	float gray = dot(base, vec3(0.299, 0.587, 0.114));
	base = mix(vec3(gray), base, saturation);
	vec2 edge = uv - 0.5;
	float vignette = smoothstep(0.18, 0.72, length(edge));
	base *= 1.0 - vignette * vignette_strength;
	float noise = fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.9898, 78.233))) * 43758.5453);
	base += (noise - 0.5) * grain_amount;
	COLOR = vec4(clamp(base, 0.0, 1.0), 1.0);
}
