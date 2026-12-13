extends Sprite2D


@export var enemy_sprites: Array[Texture2D]

@export var background_panel: Sprite2D
@export var giant_scale: float = 2
@export var grow_duration: float = 1.5
@export var x_offset: float = -350.0

var _has_grown: bool = false
var _grow_tween: Tween

func _ready() -> void:
	_has_grown = false
	visible = false
	scale = Vector2(0.001, 0.001)

	if background_panel and background_panel.has_signal("stopped_scrolling"):
		if not background_panel.stopped_scrolling.is_connected(_on_background_stopped):
			background_panel.stopped_scrolling.connect(_on_background_stopped)

	var parent_node := get_parent()
	if parent_node:
		for name in ["Sprite2D", "Sprite2D2"]:
			var panel := parent_node.get_node_or_null(name)
			if panel and panel.has_signal("stopped_scrolling") and not panel.stopped_scrolling.is_connected(_on_background_stopped):
				panel.stopped_scrolling.connect(_on_background_stopped)
	
	# set enemy type based on battle. (NOTE: when chaning here, also change in the enemy handler too for now)
	match GlobalState.level: # other levels default to 0 hi-clat guy
		1:
			self.texture = enemy_sprites[0]
		3:
			self.texture = enemy_sprites[1]
		5:
			self.texture = enemy_sprites[0]
		7:
			self.texture = enemy_sprites[2]
		9:
			self.texture = enemy_sprites[2]

func _on_background_stopped() -> void:
	global_position = _get_visible_center_world() + Vector2(x_offset, 0.0)
	if _has_grown:
		return
	_has_grown = true

	global_position = _get_visible_center_world()
	scale = Vector2(0.001, 0.001)
	visible = true

	if _grow_tween and _grow_tween.is_valid():
		_grow_tween.kill()

	_grow_tween = create_tween()
	_grow_tween.set_trans(Tween.TRANS_QUAD)
	_grow_tween.set_ease(Tween.EASE_OUT)
	_grow_tween.tween_property(self, "scale", Vector2.ONE * giant_scale, grow_duration)

func _get_visible_center_world() -> Vector2:
	var vp_center_screen := get_viewport_rect().size * 0.5
	return get_canvas_transform().affine_inverse() * vp_center_screen
