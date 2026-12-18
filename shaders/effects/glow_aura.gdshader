shader_type canvas_item;

uniform vec4 aura_color : source_color = vec4(0.68, 0.45, 0.95, 1.0);
uniform float pulse_speed : hint_range(0.5, 6.0) = 2.2;
uniform float intensity : hint_range(0.0, 1.5) = 0.45;

void fragment() {
	float pulse = 0.5 + 0.5 * sin(TIME * pulse_speed);
	vec3 glow = aura_color.rgb * intensity * (0.65 + 0.35 * pulse);
	COLOR = vec4(COLOR.rgb + glow, COLOR.a);
}
