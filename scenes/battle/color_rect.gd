extends ColorRect

@export var fade_in_duration: float = 1.2

func _ready() -> void:
	visible = true
	color.a = 1.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var tween := create_tween()
	tween.tween_property(self, "color:a", 0.0, fade_in_duration)
	await tween.finished
	visible = false
