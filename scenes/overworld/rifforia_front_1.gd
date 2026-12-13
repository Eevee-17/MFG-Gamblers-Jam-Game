extends Sprite2D

@export var speed: float = 1800.0
@export var sprite_width: float = 1920.0
@export var screen_width: float = 1920.0
@export var background_panel: Sprite2D

var _stopped_by_bg: bool = false

func _ready() -> void:
	_stopped_by_bg = false

	if background_panel:
		background_panel.stopped_scrolling.connect(_on_background_stopped)

	var parent_node := get_parent()
	if parent_node:
		var p1 := parent_node.get_node_or_null("Sprite2D")
		var p2 := parent_node.get_node_or_null("Sprite2D2")
		for panel in [p1, p2]:
			if panel and panel.has_signal("stopped_scrolling") and not panel.stopped_scrolling.is_connected(_on_background_stopped):
				panel.stopped_scrolling.connect(_on_background_stopped)

func _on_background_stopped() -> void:
	_stopped_by_bg = true

func _process(delta: float) -> void:
	if _stopped_by_bg:
		return

	position.x -= speed * delta

	if centered:
		if position.x + sprite_width * 0.5 < 0.0:
			position.x = screen_width + sprite_width * 0.5
	else:
		if position.x + sprite_width < 0.0:
			position.x = screen_width
