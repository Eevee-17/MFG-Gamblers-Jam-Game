extends Label


@export var HOLD_TIME: float = 0.5

@export var damage_popup_time: float = 0.1
@export var damage_popup_hold_time: float = 0.9
@export var popup_max_offset: float = 400.0


func _ready() -> void:
	self.scale = Vector2.ZERO
	
	self.position.x = randf_range(-popup_max_offset, popup_max_offset)
	self.position.y = randf_range(-popup_max_offset, popup_max_offset)
	
	var boing_tween = create_tween()
	boing_tween.tween_property(self, "scale", Vector2.ONE, damage_popup_time)
	boing_tween.set_trans(Tween.TRANS_SPRING)
	boing_tween.set_ease(Tween.EASE_IN_OUT)
	boing_tween.tween_callback(func():
		get_tree().create_timer(damage_popup_hold_time).timeout.connect(func(): self.queue_free())
	)
