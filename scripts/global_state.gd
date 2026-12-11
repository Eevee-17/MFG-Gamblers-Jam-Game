extends Node



var CUTSCENE_EXIT_SCENE_PATHS = [
	"res://scenes/debug_menu.tscn",
	"res://scenes/debug_menu.tscn",
	"res://scenes/debug_menu.tscn",
]

var cutscene_num
var bar_level


func _ready() -> void:
	reset()


func reset():
	cutscene_num = 0
	bar_level = 0
