extends Node2D


func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	pass


func _on_battle_scene_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/battle/battle_scene.tscn")


func _on_overworld_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/overworld/overworld.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
