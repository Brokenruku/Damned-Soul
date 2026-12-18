shader_type canvas_item;

uniform vec4 line_color : source_color = vec4(0.95, 0.73, 0.42, 0.75);
uniform float width : hint_range(1.0, 4.0) = 1.0;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float alpha = 0.0;
	vec2 px = TEXTURE_PIXEL_SIZE * width;
	alpha = max(alpha, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
	alpha = max(alpha, texture(TEXTURE, UV - vec2(px.x, 0.0)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
	alpha = max(alpha, texture(TEXTURE, UV - vec2(0.0, px.y)).a);
	COLOR = mix(vec4(line_color.rgb, alpha * line_color.a), base, base.a);
}
