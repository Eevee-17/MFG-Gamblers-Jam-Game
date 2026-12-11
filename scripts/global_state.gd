extends Node



var CUTSCENE_EXIT_SCENE_PATHS = [
	"res://scenes/title_screen/title_screen.tscn",
	"res://scenes/title_screen/title_screen.tscn",
	"res://scenes/title_screen/title_screen.tscn",
]

var cutscene_num


func _ready() -> void:
	reset()


func reset():
	cutscene_num = 0
