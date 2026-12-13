extends Node2D


@export var TIME_BETWEEN_FRAMES: float = 0.083
@export var FRAMES: Array[bool]

var animation


func _ready() -> void:
	animation = get_node("Animation")
	
	var animation_frame_i = -1
	for frame in FRAMES:
		if (frame):
			animation_frame_i += 1
			animation.frame = animation_frame_i
		
		await get_tree().create_timer(TIME_BETWEEN_FRAMES).timeout
	
	get_tree().change_scene_to_file("res://scenes/cutscene.tscn")
