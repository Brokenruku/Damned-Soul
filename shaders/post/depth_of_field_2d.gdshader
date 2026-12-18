shader_type canvas_item;

uniform float blur_radius : hint_range(0.0, 6.0) = 2.0;

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE * blur_radius;
	vec4 col = vec4(0.0);
	col += texture(TEXTURE, UV + vec2(-px.x, -px.y)) * 0.0625;
	col += texture(TEXTURE, UV + vec2(0.0, -px.y)) * 0.125;
	col += texture(TEXTURE, UV + vec2(px.x, -px.y)) * 0.0625;
	col += texture(TEXTURE, UV + vec2(-px.x, 0.0)) * 0.125;
	col += texture(TEXTURE, UV) * 0.25;
	col += texture(TEXTURE, UV + vec2(px.x, 0.0)) * 0.125;
	col += texture(TEXTURE, UV + vec2(-px.x, px.y)) * 0.0625;
	col += texture(TEXTURE, UV + vec2(0.0, px.y)) * 0.125;
	col += texture(TEXTURE, UV + vec2(px.x, px.y)) * 0.0625;
	COLOR = col * COLOR;
}
