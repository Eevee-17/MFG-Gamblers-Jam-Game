extends Node



var CUTSCENE_EXIT_SCENE_PATHS = [
	"res://scenes/overworld/overworld.tscn",
	"res://scenes/debug_menu.tscn",
	"res://scenes/debug_menu.tscn",
]

var cutscene_num
var bar_level
var player_hp
var level


func _ready() -> void:
	reset()


func reset():
	cutscene_num = 0
	bar_level = 0
	player_hp = -1
	level = 0


func next_level():
	level += 1
	print("level ", level)
	
	var scene = ""
	match level:
		1:
			scene = "res://scenes/cutscene.tscn"
		2:
			pass
		3:
			pass
		4:
			pass
		5:
			pass
		6:
			pass
		7:
			pass
		8:
			pass
		9:
			pass
		10:
			pass
		11:
			pass
	
	get_tree().change_scene_to_file(scene)
