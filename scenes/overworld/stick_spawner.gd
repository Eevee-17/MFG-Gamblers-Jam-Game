extends Node2D

@export var prop_textures: Array[Texture2D] = []
@export var scroll_speed: float = 1350.0
@export_range(0.0, 1.0, 0.05) var spawn_chance: float = 0.45
@export var check_interval: float = 1.5
@export var bottom_y: float = 255.0
@export var spawn_margin_x: float = 120.0

var _timer: float = 0.0
var _active_props: Array[Node2D] = []

func _process(delta: float) -> void:
	_timer += delta
	if _timer >= check_interval:
		_timer = 0.0
		if _has_valid_textures() and randf() <= spawn_chance:
			_spawn_prop()

	var left_edge_x := _get_screen_left_x()
	for i in range(_active_props.size() - 1, -1, -1):
		var prop := _active_props[i]
		if not is_instance_valid(prop):
			_active_props.remove_at(i)
			continue

		prop.global_position.x -= scroll_speed * delta

		if prop.global_position.x < left_edge_x - spawn_margin_x:
			prop.queue_free()
			_active_props.remove_at(i)

func _has_valid_textures() -> bool:
	for tex in prop_textures:
		if tex != null:
			return true
	return false

func _spawn_prop() -> void:
	var valid_textures := prop_textures.filter(func(tex: Texture2D) -> bool: return tex != null)
	if valid_textures.is_empty():
		return

	var prop := Sprite2D.new()
	prop.texture = valid_textures.pick_random()
	add_child(prop)
	prop.global_position = Vector2(_get_screen_right_x() + spawn_margin_x, bottom_y)
	_active_props.append(prop)

func _get_screen_right_x() -> float:
	var canvas_inv := get_viewport().get_canvas_transform().affine_inverse()
	var visible_rect := get_viewport().get_visible_rect()
	var top_right_screen := Vector2(visible_rect.end.x, visible_rect.position.y)
	return (canvas_inv * top_right_screen).x

func _get_screen_left_x() -> float:
	var canvas_inv := get_viewport().get_canvas_transform().affine_inverse()
	var visible_rect := get_viewport().get_visible_rect()
	var top_left_screen := visible_rect.position
	return (canvas_inv * top_left_screen).x
