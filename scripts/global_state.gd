extends Node



var CUTSCENE_EXIT_SCENE_PATHS = [
	"res://scenes/tips_screen.tscn",
	"res://scenes/battle/battle_scene.tscn", # FIXME: should go to boss battle scene? Maybe we can just use the battle scene and spawn the boss instead?
	"res://scenes/thanks_screen.tscn", # TODO: what should we give after game is completed?
]

var cutscene_num
var bar_level
var player_hp
var level
var tip_to_play


func _ready() -> void:
	reset()


func reset():
	cutscene_num = 0
	bar_level = 0
	player_hp = -1
	level = 0
	tip_to_play = "overworld"


func next_level():
	level += 1
	print("level ", level)
	
	var scene = ""
	match level:
		# note: level 0 is for logic only, not a real level
		1:
			scene = "res://scenes/cutscene.tscn"
		2:
			scene = "res://scenes/tips_screen.tscn"
			tip_to_play = "battle"
		3:
			bump_player_hp()
			scene = "res://scenes/overworld/overworld.tscn"
		4:
			scene = "res://scenes/battle/battle_scene.tscn"
		5:
			bump_player_hp()
			scene = "res://scenes/overworld/overworld.tscn"
		6:
			scene = "res://scenes/battle/battle_scene.tscn"
		7:
			bump_player_hp()
			scene = "res://scenes/overworld/overworld.tscn"
		8:
			scene = "res://scenes/battle/battle_scene.tscn"
		9:
			bump_player_hp()
			scene = "res://scenes/overworld/overworld.tscn"
		10:
			scene = "res://scenes/battle/battle_scene.tscn"
		11:
			scene = "res://scenes/cutscene.tscn"
		12: # note: level 12 is for logic only, not a real level
			scene = "res://scenes/cutscene.tscn"
	
	get_tree().change_scene_to_file(scene)


func bump_player_hp(): # heal the player if low-ish hp
	if (player_hp < 150 and level > 2):
		player_hp = 150
