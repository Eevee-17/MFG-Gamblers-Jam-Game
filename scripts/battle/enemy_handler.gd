extends Node2D


var enemies
var battle_scene
var attacking = false
var initial_enemy_count
var enemies_responded_as_done = [false, false, false]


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
		
		await get_tree().create_timer(1.0).timeout
		# TODO: animate enemy attack
		battle_scene.attack_player(enemy.attack()["amount"])
	
	await get_tree().create_timer(1.0).timeout


func damage_all(attack_damage):
	enemies_responded_as_done = [false, false, false]
	enemies = get_enemies_list()
	
	for enemy in enemies:
		enemy.damage(attack_damage)
	
	while (true):
		await get_tree().create_timer(0.1).timeout
		var enemies_responded = 0
		for enemy_response in enemies_responded_as_done:
			if (enemy_response):
				enemies_responded += 1
		if (enemies_responded == len(enemies)):
			break
	
	battle_scene.damage_done_to_enemies(enemies) # TODO: make sure this only gets called after all enemies would have died or been damaged


func is_attacking():
	return attacking


func _on_battle_enemy_1_done_with_damage_or_death() -> void:
	enemies_responded_as_done[0] = true


func _on_battle_enemy_2_done_with_damage_or_death() -> void:
	enemies_responded_as_done[1] = true


func _on_battle_enemy_3_done_with_damage_or_death() -> void:
	enemies_responded_as_done[2] = true
