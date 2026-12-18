shader_type canvas_item;

uniform vec4 sss_color : source_color = vec4(0.85, 0.32, 0.24, 1.0);
uniform float sss_strength : hint_range(0.0, 1.0) = 0.28;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * 2.0;
	vec3 blur = (
		texture(TEXTURE, UV + vec2(px.x, 0.0)).rgb +
		texture(TEXTURE, UV - vec2(px.x, 0.0)).rgb +
		texture(TEXTURE, UV + vec2(0.0, px.y)).rgb +
		texture(TEXTURE, UV - vec2(0.0, px.y)).rgb
	) * 0.25;
	float lum = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	float shadow_mask = 1.0 - smoothstep(0.15, 0.65, lum);
	vec3 sss = blur * sss_color.rgb * shadow_mask * sss_strength;
	COLOR = vec4(clamp(base.rgb + sss, 0.0, 1.0), base.a) * COLOR;
}
