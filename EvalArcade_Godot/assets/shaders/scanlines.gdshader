shader_type canvas_item;

void fragment() {
	float row = fract(UV.y * 360.0);
	float a = step(0.55, row) * 0.16;
	COLOR = vec4(0.0, 0.0, 0.03, a);
}
