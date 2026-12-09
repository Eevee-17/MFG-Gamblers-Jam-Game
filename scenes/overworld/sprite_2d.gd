extends Sprite2D

@export var speed: float = 600.0
@export var sprite_width: float = 1920
@export var screen_width: float = 1920
@export_range(0.0, 1.0, 0.01) var stop_chance: float = 0.25 # % chance per wrap
@export var min_wraps_before_stop: int = 3 # no stopping on the first 3 wraps

static var is_stopped: bool = false
static var wrap_count: int = 0

var other_panel

func _ready() -> void:
	is_stopped = false
	wrap_count = 0
	var panel_1 = get_parent().get_node("Sprite2D")
	var panel_2 = get_parent().get_node("Sprite2D2")
	if panel_1 == self:
		other_panel = panel_2
	else:
		other_panel = panel_1

func _process(delta: float) -> void:
	if is_stopped:
		return

	position.x -= speed * delta

	if position.x + sprite_width <= 0.0:
		position.x = other_panel.position.x + screen_width - speed * delta
		wrap_count += 1
		if wrap_count > min_wraps_before_stop:
			_roll_stop()

func _roll_stop() -> void:
	if not is_stopped and randf() < stop_chance:
		is_stopped = true
