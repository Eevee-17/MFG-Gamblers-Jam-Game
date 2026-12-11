shader_type canvas_item;

uniform vec3 color_adjustment;
uniform bool make_color_adjustment;

void fragment() {
	if (make_color_adjustment) {
		COLOR.rgb *= color_adjustment;
	}
}
