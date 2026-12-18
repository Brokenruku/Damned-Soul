shader_type canvas_item;

uniform vec4 color : source_color = vec4(0.72, 0.92, 1.0, 0.8);
uniform float thickness : hint_range(1.0, 4.0) = 1.0;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * thickness;
	float alpha = 0.0;
	alpha = max(alpha, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
	alpha = max(alpha, texture(TEXTURE, UV - vec2(px.x, 0.0)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
	alpha = max(alpha, texture(TEXTURE, UV - vec2(0.0, px.y)).a);
	COLOR = mix(vec4(color.rgb, alpha * color.a), base, base.a);
}
