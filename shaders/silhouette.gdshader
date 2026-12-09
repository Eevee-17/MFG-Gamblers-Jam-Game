shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform bool swap_bw;

void fragment() {
	vec4 black = vec4(0.0, 0.0, 0.0, 1.0);
	vec4 white = vec4(1.0, 1.0, 1.0, 1.0);
	
	vec4 tex_color = texture(screen_texture, SCREEN_UV);
	if (tex_color == vec4(0.0, 1.0, 0.0, 1.0)) {
		if (swap_bw) {
			COLOR = white;
		} else {
			COLOR = black;
		}
	} else {
		if (swap_bw) {
			COLOR = black;
		} else {
			COLOR = white;
		}
	}
}
