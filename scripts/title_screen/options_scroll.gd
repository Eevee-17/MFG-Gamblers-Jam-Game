extends Sprite2D


var master_audio_bus_index
var music_audio_bus_index
var note_audio_bus_index
var sfx_audio_bus_index

var master_volume_slider
var music_volume_slider
var note_volume_slider
var sfx_volume_slider

var sample_note_player
var sample_sfx_player


func _ready() -> void:
	master_audio_bus_index = AudioServer.get_bus_index("Master")
	music_audio_bus_index = AudioServer.get_bus_index("Music")
	note_audio_bus_index = AudioServer.get_bus_index("Note")
	sfx_audio_bus_index = AudioServer.get_bus_index("SFX")
	
	master_volume_slider = get_node("Options/MasterVolume/Slider")
	music_volume_slider = get_node("Options/MusicVolume/Slider")
	note_volume_slider = get_node("Options/NoteVolume/Slider")
	sfx_volume_slider = get_node("Options/SFXVolume/Slider")
	
	master_volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(master_audio_bus_index))
	music_volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(music_audio_bus_index))
	note_volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(note_audio_bus_index))
	sfx_volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(sfx_audio_bus_index))
	
	sample_note_player = get_node("Examples/NoteSamplePlayer")
	sample_sfx_player = get_node("Examples/SFXPlayer")


func closing():
	sample_note_player.playing = false
	sample_sfx_player.playing = false


func _on_master_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(master_audio_bus_index, value)


func _on_music_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(music_audio_bus_index, value)


func _on_note_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(note_audio_bus_index, value)


func _on_sfx_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(sfx_audio_bus_index, value)


func _on_note_example_button_pressed() -> void:
	sample_note_player.playing = !sample_note_player.playing


func _on_sfx_example_button_pressed() -> void:
	sample_sfx_player.playing = true
