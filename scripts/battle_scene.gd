extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# TODO: remove debug
	if (Input.is_action_just_pressed("ui_up")):
		get_node("Bar").increase_level()
	if (Input.is_action_just_pressed("ui_down")):
		get_node("Bar").decrease_level()
