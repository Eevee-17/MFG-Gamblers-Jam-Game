extends Node2D


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_title_screen_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen/title_screen.tscn")
