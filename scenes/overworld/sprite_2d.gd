extends Sprite2D

@export var speed: float = 600.0
@export var sprite_width: float = 1920
@export var screen_width: float = 1920


var other_panel


func _ready() -> void:
	var panel_1 = get_parent().get_node("Sprite2D")
	var panel_2 = get_parent().get_node("Sprite2D2")
	if (panel_1 == self):
		other_panel = panel_2
	else:
		other_panel = panel_1


func _process(delta: float) -> void:
	position.x -= speed * delta

	if position.x + sprite_width <= 0.0:
		position.x = other_panel.position.x + screen_width - speed * delta
