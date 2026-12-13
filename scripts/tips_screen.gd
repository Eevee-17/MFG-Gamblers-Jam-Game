extends Node2D


@export var FADE_TIME: float = 0.2

var tips
var is_fading = false


func _ready() -> void:
	tips = get_node("Tips")
	tips.modulate.a = 0.0
	tips.play(GlobalState.tip_to_play)
	
	var fade_out_tween = create_tween()
	fade_out_tween.tween_property(tips, "modulate:a", 1.0, FADE_TIME)


func _process(delta: float) -> void:
	if (Input.is_action_just_pressed("LeftClick") and !is_fading):
		is_fading = true
		
		var fade_out_tween = create_tween()
		fade_out_tween.tween_property(tips, "modulate:a", 0.0, FADE_TIME)
		fade_out_tween.tween_callback(func():
			if (GlobalState.tip_to_play == "overworld"):
				get_tree().change_scene_to_file("res://scenes/overworld/overworld.tscn")
			elif (GlobalState.tip_to_play == "battle"):
				get_tree().change_scene_to_file("res://scenes/battle/battle_scene.tscn")
			else:
				get_tree().change_scene_to_file("res://scenes/title_screen/title_screen.tscn")
		)
