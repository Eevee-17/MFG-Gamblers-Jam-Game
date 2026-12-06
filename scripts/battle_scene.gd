extends Node2D


var ELEVEN_FLASH_LENGTH = 0.5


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


func _on_bar_eleven() -> void:
	var flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	get_node("CanvasLayer").add_child(flash)
	
	var flash_tween = create_tween()
	flash_tween.tween_property(flash, "modulate:a", 0.0, ELEVEN_FLASH_LENGTH).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	flash_tween.tween_callback(flash.queue_free)
