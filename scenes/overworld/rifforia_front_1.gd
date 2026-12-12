extends Sprite2D

@export var speed: float = 1650.0
@export var sprite_width: float = 1920.0
@export var screen_width: float = 1920.0
@export_range(0.0, 1.0, 0.01) var stop_chance: float = 0

static var is_stopped: bool = false

func _process(delta: float) -> void:
	if is_stopped:
		return

	position.x -= speed * delta

	if centered:
		if position.x + sprite_width * 0.5 < 0.0:
			position.x = screen_width + sprite_width * 0.5
			_roll_stop()
	else:
		if position.x + sprite_width < 0.0:
			position.x = screen_width
			_roll_stop()

func _roll_stop() -> void:
	if not is_stopped and randf() < stop_chance:
		is_stopped = true
