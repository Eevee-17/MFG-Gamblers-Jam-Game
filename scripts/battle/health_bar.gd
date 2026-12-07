extends Node2D


var hp_label


func _ready() -> void:
	hp_label = get_node("HP")


func update(hp):
	hp_label.text = str(int(ceil(hp)))
