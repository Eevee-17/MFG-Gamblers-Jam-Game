shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float stripe_count : hint_range(2.0, 64.0) = 16.0;
uniform vec4 stripe_color : source_color = vec4(0.05, 0.05, 0.05, 1.0);

void fragment() {
	float band = floor(UV.y * stripe_count);
	bool from_left = mod(band, 2.0) < 0.5;

	float edge_dist = from_left ? UV.x : (1.0 - UV.x);

	float wipe = progress * 1.01;

	if (edge_dist <= wipe) {
		COLOR = stripe_color;
	} else {
		discard;
	}
}