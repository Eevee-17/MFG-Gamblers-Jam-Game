extends Node2D


var enemies
var battle_scene
var attacking = false


func _ready() -> void:
	enemies = get_children()
	battle_scene = get_parent()


func _process(delta: float) -> void:
	pass


func enemy_attack():
	attacking = true
	for enemy_i in range(len(enemies)):
		var enemy = enemies[enemy_i]
		if (enemy_i == len(enemies) - 1):
			attacking = false
		await battle_scene.attack_player(enemy.attack())


func is_attacking():
	return attacking
