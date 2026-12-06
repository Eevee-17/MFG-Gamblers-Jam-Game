shader_type canvas_item;

uniform float x_amplitude = 0.0;
uniform float x_frequency = 0.0;
uniform float x_time_offset = 0.0;
uniform float y_amplitude = 0.0;
uniform float y_frequency = 0.0;
uniform float y_time_offset = 0.0;

void vertex() {
	VERTEX.x = VERTEX.x - x_amplitude * sin(x_frequency * TIME + x_time_offset);
	VERTEX.y = VERTEX.y - y_amplitude * sin(y_frequency * TIME + y_time_offset);
}
