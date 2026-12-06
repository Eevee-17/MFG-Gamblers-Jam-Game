extends Control


@export var action: String
@export var pitch_scale: float = 1.0 # F4 1.34, E4 1.27, D4 1.13, C4 1.0, B4 0.95, A4 0.85, G3 0.75, F3 0.67, E3 0.63

var key_highlight
var sample_player
var enabled = false

var note_in_range = {
	"note": null,
	"played": false,
}

var note_select


func _ready() -> void:
	key_highlight = get_node("KeyHighlight")
	sample_player = get_node("SamplePlayer")
	note_select = get_parent()

	sample_player.pitch_scale = pitch_scale
	disable()


func _process(delta: float) -> void:
	if (Input.is_action_just_pressed(action)):
		key_highlight.show()
		if (enabled):
			sample_player.playing = true
			if (note_in_range["note"] != null and note_in_range["played"] == false):
				note_in_range["played"] = true
				note_select.successful_note()
				#print("hit note yay")
				note_in_range["note"].queue_free()
			else:
				note_select.failed_note()
				#print("missed note :(")
	if (Input.is_action_just_released(action)):
		key_highlight.hide()
		sample_player.playing = false


func enable():
	enabled = true


func disable():
	enabled = false
	key_highlight.hide()
	sample_player.playing = false


func note_entering_range(note):
	note_in_range["note"] = note
	note_in_range["played"] = false

func note_exiting_range(note):
	note_in_range["note"] = null
	note_in_range["played"] = false
