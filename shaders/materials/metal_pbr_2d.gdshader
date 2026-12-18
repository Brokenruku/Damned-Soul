shader_type canvas_item;

uniform float metallic : hint_range(0.0, 1.0) = 0.8;
uniform float anisotropy : hint_range(0.0, 1.0) = 0.35;
uniform vec4 spec_tint : source_color = vec4(0.85, 0.92, 1.0, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float streak = 0.5 + 0.5 * sin(UV.y * 45.0 + UV.x * 8.0);
	vec3 metal = tex.rgb * (1.0 - metallic * 0.35) + spec_tint.rgb * pow(lum, 2.0) * (0.4 + streak * anisotropy);
	COLOR = vec4(clamp(metal, 0.0, 1.0), tex.a) * COLOR;
}
