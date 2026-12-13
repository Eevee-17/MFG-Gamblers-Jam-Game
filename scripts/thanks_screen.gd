extends Node2D


@export var FADE_IN_TIME: float = 1.0
@export var HOLD_TIME: float = 4.0
@export var FADE_OUT_TIME: float = 1.0

var image


func _ready() -> void:
	image = get_node("Image")
	image.modulate.a = 0.0
	
	var fade_in_tween = create_tween()
	fade_in_tween.set_trans(Tween.TRANS_SINE)
	fade_in_tween.set_ease(Tween.EASE_IN_OUT)
	fade_in_tween.tween_property(image, "modulate:a", 1.0, FADE_IN_TIME)
	
	await fade_in_tween.finished
	
	await get_tree().create_timer(HOLD_TIME).timeout
	
	var fade_out_tween = create_tween()
	fade_out_tween.set_trans(Tween.TRANS_SINE)
	fade_out_tween.set_ease(Tween.EASE_IN_OUT)
	fade_out_tween.tween_property(image, "modulate:a", 0.0, FADE_IN_TIME)
	fade_out_tween.tween_callback(func():
		get_tree().change_scene_to_file("res://scenes/title_screen/title_screen.tscn")
	)
