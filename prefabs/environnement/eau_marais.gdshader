shader_type canvas_item;
varying vec2 position_surface;

void vertex() {
	position_surface = VERTEX;
}

void fragment() {
	vec2 p = floor(position_surface / 4.0) * 4.0;
	float courant = sin(p.y * 0.047 - TIME * 0.6 + sin(p.x * 0.009 + TIME * 0.2) * 1.6);
	float interruption = sin(p.x * 0.04 + sin(p.y * 0.012) * 1.5 + TIME * 0.16);
	float reflet = step(0.78, courant) * step(0.15, interruption);
	float variation = floor((sin(p.x * 0.008 + p.y * 0.01 - TIME * 0.12) * 0.5 + 0.5) * 3.0) / 3.0;
	vec3 eau = mix(vec3(0.045, 0.13, 0.115), vec3(0.075, 0.2, 0.17), variation);
	COLOR = vec4(eau + vec3(0.035, 0.065, 0.05) * reflet, 1.0);
}
