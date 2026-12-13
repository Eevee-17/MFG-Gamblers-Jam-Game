extends Node2D


@export var WAIT_TIME_BEFORE_START: float = 1.0
@export var WAIT_TIME_AFTER_DONE: float = 1.0

var animation


func _ready() -> void:
	animation = get_node("Animation")
	
	await get_tree().create_timer(WAIT_TIME_BEFORE_START).timeout
	animation.play()
	await animation.animation_finished
	await get_tree().create_timer(WAIT_TIME_AFTER_DONE).timeout
	
	get_tree().change_scene_to_file("res://scenes/battle/battle_scene.tscn")
