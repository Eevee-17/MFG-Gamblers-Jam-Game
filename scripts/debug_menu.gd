extends Node2D


func _on_battle_scene_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/battle/battle_scene.tscn")


func _on_overworld_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/overworld/overworld.tscn")


func _on_title_screen_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen/title_screen.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_game_over_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")


func _on_cutscene_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/cutscene.tscn")
