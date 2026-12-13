extends Node2D

@export var player_font: FontFile
@export var enemy_font: FontFile
@export var fallback_max_hp: int = 200

@onready var hp_label: Label = $HP

var _last_hp = null
var _last_max_hp = null

func _ready() -> void:
	if GlobalState.get("level") == 1:
		GlobalState.player_hp = 200
	_refresh_from_global_state(true)

func _process(_delta: float) -> void:
	_refresh_from_global_state(false)

func _refresh_from_global_state(force: bool = false) -> void:
	var current_hp = GlobalState.get("player_hp")
	if current_hp == null:
		return

	var max_hp = GlobalState.get("player_max_hp")
	if max_hp == null:
		max_hp = GlobalState.get("max_hp")
	if max_hp == null:
		max_hp = fallback_max_hp

	if force or current_hp != _last_hp or max_hp != _last_max_hp:
		_last_hp = current_hp
		_last_max_hp = max_hp
		update(current_hp, max_hp)

func set_player_font() -> void:
	if hp_label and player_font:
		hp_label.add_theme_font_override("font", player_font)

func set_enemy_font() -> void:
	if hp_label and enemy_font:
		hp_label.add_theme_font_override("font", enemy_font)

func update(hp, max_hp) -> void:
	if hp_label == null:
		return
	hp_label.text = "h" + str(int(ceil(hp))) + "/" + str(int(ceil(max_hp)))
