extends ColorRect


@export var action: String
@export var pitch_scale: float = 1.0 # F4 1.34, E4 1.27, D4 1.13, C4 1.0, B4 0.95, A4 0.85, G3 0.75, F3 0.67, E3 0.63

var sample_player
var enabled = false


func _ready() -> void:
	sample_player = get_node("SamplePlayer")
	sample_player.pitch_scale = pitch_scale


func _process(delta: float) -> void:
	if (Input.is_action_just_pressed(action)):
		self.show()
		if (enabled):
			sample_player.playing = true
	if (Input.is_action_just_released(action)):
		self.hide()
		sample_player.playing = false

func enable():
	enabled = true

func disable():
	enabled = false
	sample_player.playing = false
