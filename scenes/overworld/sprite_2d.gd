extends Sprite2D

@export var speed: float = 600.0
@export var sprite_width: float = 1920
@export var screen_width: float = 1920

func _process(delta: float) -> void:
	position.x -= speed * delta

	if position.x + sprite_width <= 0.0:
		position.x = screen_width + speed * delta
