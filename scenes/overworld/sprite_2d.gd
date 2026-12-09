extends Sprite2D

@export var speed: float = 1200.0
@export var sprite_width: float = 1920
@export var screen_width: float = 1920
@export_range(0.0, 1.0, 0.01) var stop_chance: float = 0.25
@export var min_wraps_before_stop: int = 3
@export var run_bush: Node2D

static var is_stopped: bool = false
static var wrap_count: int = 0
static var has_final_panel: bool = false

var other_panel
var is_this_final_panel: bool = false

func _ready() -> void:
	is_stopped = false
	wrap_count = 0
	has_final_panel = false
	is_this_final_panel = false

	if run_bush == null:
		run_bush = get_parent().get_node_or_null("run_bush")

	if run_bush:
		run_bush.visible = false

	var panel_1 = get_parent().get_node("Sprite2D")
	var panel_2 = get_parent().get_node("Sprite2D2")
	if panel_1 == self:
		other_panel = panel_2
	else:
		other_panel = panel_1

func _get_visible_center_x_local() -> float:
	var vp_center_screen := get_viewport_rect().size * 0.5
	var world_center := get_canvas_transform().affine_inverse() * vp_center_screen
	return (get_parent() as Node2D).to_local(world_center).x if get_parent() is Node2D else world_center.x

func _process(delta: float) -> void:
	if is_stopped:
		return

	var step := speed * delta
	position.x -= step

	if run_bush and run_bush.visible:
		run_bush.position.x -= step

	if is_this_final_panel:
		var target_center_x := _get_visible_center_x_local()
		var current_x := run_bush.position.x if run_bush else (position.x + sprite_width * 0.5)
		if current_x <= target_center_x:
			is_stopped = true
			return

	if position.x + sprite_width <= 0.0:
		position.x = other_panel.position.x + screen_width - step
		wrap_count += 1

		if not has_final_panel and wrap_count > min_wraps_before_stop and randf() < stop_chance:
			has_final_panel = true
			is_this_final_panel = true
			if run_bush:
				run_bush.position.x = position.x + sprite_width * 0.5
				run_bush.visible = true

func _exit_tree() -> void:
	has_final_panel = false
