extends Node2D


func _ready() -> void:
	get_node("Label").text = "LEVEL " + str(GlobalState.level) + "/10"
