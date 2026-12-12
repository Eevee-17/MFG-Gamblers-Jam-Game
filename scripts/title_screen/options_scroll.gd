extends Sprite2D


var master_audio_bus_index
var master_volume_slider


func _ready() -> void:
	master_audio_bus_index = AudioServer.get_bus_index("Master")
	
	master_volume_slider = get_node("Options/MasterVolume/Slider")
	
	master_volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(master_audio_bus_index))


func _on_master_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(master_audio_bus_index, value)
