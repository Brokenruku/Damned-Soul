shader_type canvas_item;

uniform float density : hint_range(0.0, 1.0) = 0.2;
uniform float speed : hint_range(0.0, 2.0) = 0.08;
uniform vec4 color : source_color = vec4(0.18, 0.34, 0.34, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i + vec2(0.0, 0.0)), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.05;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = SCREEN_UV * vec2(3.2, 2.0);
	float t = TIME * speed;
	float n1 = fbm(uv + vec2(t, -t * 0.4));
	float n2 = fbm(uv * 1.6 - vec2(t * 0.6, t * 0.2));
	float fog = smoothstep(0.32, 0.88, (n1 + n2) * 0.5);
	COLOR = vec4(color.rgb, fog * density);
}
