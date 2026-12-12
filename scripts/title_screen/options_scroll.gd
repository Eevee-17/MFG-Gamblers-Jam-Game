extends Sprite2D


var master_audio_bus_index
var note_audio_bus_index

var master_volume_slider
var note_volume_slider

var sample_note_player


func _ready() -> void:
	master_audio_bus_index = AudioServer.get_bus_index("Master")
	note_audio_bus_index = AudioServer.get_bus_index("Note")
	
	master_volume_slider = get_node("Options/MasterVolume/Slider")
	note_volume_slider = get_node("Options/NoteVolume/Slider")
	
	master_volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(master_audio_bus_index))
	note_volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(note_audio_bus_index))
	
	sample_note_player = get_node("Examples/NoteSamplePlayer")


func closing():
	sample_note_player.playing = false


func _on_master_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(master_audio_bus_index, value)


func _on_note_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(note_audio_bus_index, value)


func _on_note_example_button_pressed() -> void:
	sample_note_player.playing = !sample_note_player.playing
