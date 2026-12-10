extends Node2D


var music


func _ready() -> void:
	music = get_node("Music")
	music.playing = true


func _on_start_button_pressed() -> void:
	pass


func _on_options_button_pressed() -> void:
	pass


func _on_credits_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/credits_page.tscn")


func _on_exit_button_pressed() -> void:
	get_tree().quit()
