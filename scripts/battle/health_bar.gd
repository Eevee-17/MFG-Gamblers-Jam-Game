extends Node2D


@export var player_font: FontFile
@export var enemy_font: FontFile

var hp_label


func _ready() -> void:
	hp_label = get_node("HP")


func set_player_font():
	hp_label.add_theme_font_override("font", player_font)


func set_enemy_font():
	hp_label.add_theme_font_override("font", enemy_font)


func update(hp, max_hp):
	hp_label.text = "h" + str(int(ceil(hp))) + "/" + str(int(ceil(max_hp)))
