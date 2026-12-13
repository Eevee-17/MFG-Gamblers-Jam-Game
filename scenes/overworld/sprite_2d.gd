extends Sprite2D

signal stopped_scrolling

@export var speed: float = 1350.0
@export var sprite_width: float = 1920
@export var screen_width: float = 1920
@export_range(0.0, 1.0, 0.01) var stop_chance: float = 0.25
@export var min_wraps_before_stop: int = 10
@export var max_wraps_before_stop: int = 20
@export var run_bush: Node2D
@export var bush_speed: float = 1350.0
@export var transition_rect: ColorRect
@export var transition_duration: float = 1.5
@export var transition_delay: float = 0.5
@export var transition_sound: AudioStream
@onready var sfx_player: AudioStreamPlayer = $PokeTrans

static var is_stopped: bool = false
static var wrap_count: int = 0
static var has_final_panel: bool = false
static var transition_started: bool = false

var other_panel
var is_this_final_panel: bool = false

func _ready() -> void:
	is_stopped = false
	wrap_count = 0
	has_final_panel = false
	transition_started = false
	is_this_final_panel = false

	if transition_rect:
		transition_rect.visible = false
		var mat := transition_rect.material as ShaderMaterial
		if mat:
			mat.set_shader_parameter("progress", 0.0)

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

func _trigger_stripe_transition() -> void:
	if transition_started or transition_rect == null:
		return
	transition_started = true

	var mat := transition_rect.material as ShaderMaterial
	if mat == null:
		return

	mat.set_shader_parameter("progress", 0.0)
	transition_rect.visible = false

	if transition_delay > 0.0:
		await get_tree().create_timer(transition_delay).timeout

	transition_rect.visible = true

	if sfx_player and transition_sound:
		sfx_player.stream = transition_sound
		sfx_player.play()

	var tween := create_tween()
	tween.tween_method(
		func(val: float) -> void: mat.set_shader_parameter("progress", val),
		0.0,
		1.0,
		transition_duration
	)
	await tween.finished

	GlobalState.next_level()

func _process(delta: float) -> void:
	if is_stopped:
		$RUN.stop()
		_trigger_stripe_transition()
		return

	var step := speed * delta
	position.x -= step

	if run_bush and run_bush.visible:
		run_bush.position.x -= bush_speed * delta

	if is_this_final_panel:
		var target_center_x := _get_visible_center_x_local()
		var current_x := run_bush.position.x if run_bush else (position.x + sprite_width * 0.5)
		if current_x <= target_center_x:
			is_stopped = true
			stopped_scrolling.emit()
			_trigger_stripe_transition()
			return

	if position.x + sprite_width <= 0.0:
		position.x = other_panel.position.x + screen_width - step
		wrap_count += 1

		if not has_final_panel and ((wrap_count > min_wraps_before_stop and randf() < stop_chance) or wrap_count > max_wraps_before_stop):
			has_final_panel = true
			is_this_final_panel = true
			if run_bush:
				run_bush.position.x = position.x + sprite_width * 0.5
				run_bush.visible = true

func _exit_tree() -> void:
	is_stopped = false
	has_final_panel = false
	transition_started = false
