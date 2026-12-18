shader_type canvas_item;

uniform float strength : hint_range(0.0, 0.15) = 0.035;
uniform float speed : hint_range(0.0, 3.0) = 1.2;

void vertex() {
	float height = 1.0 - UV.y;
	VERTEX.x += sin(TIME * speed + VERTEX.y * 0.05) * height * strength * 80.0;
}
