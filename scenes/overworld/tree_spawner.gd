extends Node2D

@export var prop_textures: Array[Texture2D] = []
@export var scroll_speed: float = 1350.0
@export_range(0.0, 1.0, 0.05) var spawn_chance: float = .66
@export var check_interval: float = 1.0
@export var bottom_y: float = -300.0
@export var spawn_margin_x: float = 120.0
@export var background_panel: Node
@export var prop_hitbox_size: Vector2 = Vector2(75, 450)
@export var other_spawner: Node2D
@export var min_spawn_gap: float = 350.0

var hit_sound: AudioStreamPlayer

var _timer: float = 0.0
var _active_props: Array[Node2D] = []
var _is_stopped: bool = false

func _ready() -> void:
	_is_stopped = false
	_connect_background_signals()

	var parent_node := get_parent()
	if parent_node:
		hit_sound = parent_node.get_node_or_null("HitSound")

func _connect_background_signals() -> void:
	if background_panel and background_panel.has_signal("stopped_scrolling"):
		if not background_panel.stopped_scrolling.is_connected(_on_background_stopped):
			background_panel.stopped_scrolling.connect(_on_background_stopped)

	var parent_node := get_parent()
	if parent_node:
		for panel_name in ["Sprite2D", "Sprite2D2"]:
			var panel := parent_node.get_node_or_null(panel_name)
			if panel and panel.has_signal("stopped_scrolling") and not panel.stopped_scrolling.is_connected(_on_background_stopped):
				panel.stopped_scrolling.connect(_on_background_stopped)

func _on_background_stopped() -> void:
	_is_stopped = true

func _process(delta: float) -> void:
	for i in range(_active_props.size() - 1, -1, -1):
		if not is_instance_valid(_active_props[i]):
			_active_props.remove_at(i)

	if _is_stopped:
		return

	_timer += delta
	if _timer >= check_interval:
		_timer = 0.0
		if _has_valid_textures() and randf() <= spawn_chance:
			_spawn_prop()

	var left_edge_x := _get_screen_left_x()
	for i in range(_active_props.size() - 1, -1, -1):
		var prop := _active_props[i]
		prop.global_position.x -= scroll_speed * delta

		if prop.global_position.x < left_edge_x - spawn_margin_x:
			prop.queue_free()
			_active_props.remove_at(i)

func _has_valid_textures() -> bool:
	for tex in prop_textures:
		if tex != null:
			return true
	return false

func _is_spawn_position_clear(spawn_x: float) -> bool:
	for prop in _active_props:
		if is_instance_valid(prop) and abs(prop.global_position.x - spawn_x) < min_spawn_gap:
			return false

	if other_spawner and "_active_props" in other_spawner:
		for prop in other_spawner._active_props:
			if is_instance_valid(prop) and abs(prop.global_position.x - spawn_x) < min_spawn_gap:
				return false

	return true

func _spawn_prop() -> void:
	var valid_textures := prop_textures.filter(func(tex: Texture2D) -> bool: return tex != null)
	if valid_textures.is_empty():
		return

	var spawn_x := _get_screen_right_x() + spawn_margin_x
	if not _is_spawn_position_clear(spawn_x):
		return

	var chosen_tex: Texture2D = valid_textures.pick_random()

	var prop_root := Area2D.new()
	prop_root.monitoring = true
	prop_root.monitorable = true

	var sprite := Sprite2D.new()
	sprite.texture = chosen_tex
	prop_root.add_child(sprite)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = prop_hitbox_size
	collision.shape = shape
	prop_root.add_child(collision)

	prop_root.body_entered.connect(_on_prop_body_entered.bind(prop_root))

	add_child(prop_root)
	prop_root.global_position = Vector2(spawn_x, bottom_y)
	_active_props.append(prop_root)

func _on_prop_body_entered(body: Node2D, prop_root: Area2D) -> void:
	if _is_stopped:
		return

	if body is CharacterBody2D or body.is_in_group("player"):
		var current_hp = GlobalState.get("player_hp")
		if current_hp != null:
			GlobalState.player_hp = max(0, current_hp - 10)
			print("Player hit ", prop_root.name, " (-10 HP) -> HP: ", GlobalState.player_hp)
			if hit_sound:
				hit_sound.play()
			
			if (GlobalState.player_hp <= 0.0):
				get_tree().change_scene_to_file("res://scenes/game_over.tscn")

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
