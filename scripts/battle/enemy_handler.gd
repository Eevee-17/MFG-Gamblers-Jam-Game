extends Node2D


var enemies
var battle_scene
var attacking = false
var initial_enemy_count


func _ready() -> void:
	initial_enemy_count = randi_range(1, 3)
	if (initial_enemy_count <= 2):
		var removed_child = get_child(randi_range(0,2))
		remove_child(removed_child)
		removed_child.queue_free()
	if (initial_enemy_count <= 1):
		var removed_child = get_child(randi_range(0,1))
		remove_child(removed_child)
		removed_child.queue_free()
	
	enemies = get_enemies_list()
	battle_scene = get_parent()
	
	for enemy in enemies:
		enemy.frame = randi_range(0, 3)
		enemy.change_enemy_type()



func get_enemies_list():
	return get_children().map(func(path): return path.get_child(0).get_child(0))


func enemy_attack():
	attacking = true
	enemies = get_enemies_list()
	
	for enemy_i in range(len(enemies)):
		var enemy = enemies[enemy_i]
		if (enemy_i == len(enemies) - 1):
			attacking = false
		# TODO: animate enemy attack
		await battle_scene.attack_player(enemy.attack()["amount"])


func is_attacking():
	return attacking
