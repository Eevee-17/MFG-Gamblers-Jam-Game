extends Node2D


var SELECTING_BUTTON_MOVE_TIME = 0.5


var enemies
var battle_scene
var finish_selecting_button
var attacking = false
var initial_enemy_count
var enemies_responded_as_done = [false, false, false, false]
var select_enemies_button_bottom_y
var select_enemies_button_top_y


func _ready() -> void:
	battle_scene = get_parent()
	finish_selecting_button = get_node("FinishSelectingButton")

	# determine which enemies should exist based on level
	var enemy_paths_to_handle = get_children()
	match GlobalState.level: # if level isn't defined here, it gets the full three enemies
		2:
			remove_child(enemy_paths_to_handle[1])
			enemy_paths_to_handle[1].queue_free()
			
			remove_child(enemy_paths_to_handle[2])
			enemy_paths_to_handle[2].queue_free()
			
			remove_child(enemy_paths_to_handle[3])
			enemy_paths_to_handle[3].queue_free()
		4:
			remove_child(enemy_paths_to_handle[2])
			enemy_paths_to_handle[2].queue_free()
			
			remove_child(enemy_paths_to_handle[3])
			enemy_paths_to_handle[3].queue_free()
		6:
			remove_child(enemy_paths_to_handle[2])
			enemy_paths_to_handle[2].queue_free()
			
			remove_child(enemy_paths_to_handle[3])
			enemy_paths_to_handle[3].queue_free()
		8:
			remove_child(enemy_paths_to_handle[1])
			enemy_paths_to_handle[1].queue_free()
			
			remove_child(enemy_paths_to_handle[3])
			enemy_paths_to_handle[3].queue_free()
		10:
			remove_child(enemy_paths_to_handle[3])
			enemy_paths_to_handle[3].queue_free()
		11:
			remove_child(enemy_paths_to_handle[0])
			enemy_paths_to_handle[0].queue_free()
			
			remove_child(enemy_paths_to_handle[1])
			enemy_paths_to_handle[1].queue_free()
			
			remove_child(enemy_paths_to_handle[2])
			enemy_paths_to_handle[2].queue_free()
	
	enemies = get_enemies_list()
	
	# determine enemy types based on level (NOTE: when chaning here, also change in overworld jump-out thing too for now)
	match GlobalState.level: # if level isn't defined here, it gets the full three enemies
		2:
			enemies[0].change_enemy_type(0)
		4:
			enemies[0].change_enemy_type(1)
			enemies[1].change_enemy_type(0)
		6:
			enemies[0].change_enemy_type(0)
			enemies[1].change_enemy_type(2)
		8:
			enemies[0].change_enemy_type(2)
			enemies[1].change_enemy_type(1)
		10:
			enemies[0].change_enemy_type(2)
			enemies[1].change_enemy_type(1)
			enemies[2].change_enemy_type(2)
	
	select_enemies_button_bottom_y = finish_selecting_button.position.y
	select_enemies_button_top_y = -finish_selecting_button.icon.get_height()
	
	move_scroll(true)


func move_scroll(to_top):
	finish_selecting_button.disabled = to_top
	
	var y_pos
	
	if (to_top):
		y_pos = select_enemies_button_top_y
	else:
		y_pos = select_enemies_button_bottom_y
	
	var boing_tween = create_tween()
	boing_tween.tween_property(finish_selecting_button, "position", Vector2(finish_selecting_button.position.x, y_pos), SELECTING_BUTTON_MOVE_TIME)
	boing_tween.set_trans(Tween.TRANS_BOUNCE)



func get_enemies_list():
	return get_children().slice(0, -1).map(func(path): return path.get_child(0).get_child(0))


func select_enemies():
	enemies = get_enemies_list()
	
	for enemy in enemies:
		enemy.ready_select()
	
	if (len(enemies) == 1):
		enemies[0].force_selected()
		_on_finish_selecting_button_pressed()
	else:
		move_scroll(false)


func enemy_attack():
	var tree = get_tree()
	attacking = true
	enemies = get_enemies_list()
	
	await tree.create_timer(1.0).timeout
	
	for enemy_i in range(len(enemies)):
		var enemy = enemies[enemy_i]
		if (enemy_i == len(enemies) - 1):
			attacking = false
		
		battle_scene.attack_player(enemy, enemy.attack()["amount"])
		await tree.create_timer(1.0).timeout
		enemy.attack_done()
	
	battle_scene.damage_done_to_player()


func damage_many(enemies_selected, attack_damage, dont_split_damage := false):
	enemies_responded_as_done = [false, false, false, false]
	enemies = get_enemies_list()
	
	var selected_count = 0
	for selected in enemies_selected:
		if (selected):
			selected_count += 1
	
	var adjusted_attack_damage
	if (dont_split_damage):
		adjusted_attack_damage = attack_damage
	else:
		adjusted_attack_damage = attack_damage / selected_count
	
	for enemy_i in range(len(enemies)):
		var enemy = enemies[enemy_i]
		if (enemies_selected[enemy_i]):
			enemy.damage(adjusted_attack_damage)
	
	while (true):
		await get_tree().create_timer(0.1).timeout
		var enemies_responded = 0
		for enemy_response in enemies_responded_as_done:
			if (enemy_response):
				enemies_responded += 1
		
		if (enemies_responded == selected_count):
			break
	
	battle_scene.damage_done_to_enemies(enemies) # TODO: make sure this only gets called after all enemies would have died or been damaged


func heal_one(heal_amount):
	enemies = get_enemies_list()
	
	enemies[0].heal(heal_amount)
	
	battle_scene.damage_done_to_enemies(enemies)


func get_if_enemies_existing():
	enemies = get_enemies_list()
	
	var existing = [false, false, false]
	for enemy_i in range(len(enemies)):
		existing[enemy_i] = true
	
	return existing


func is_attacking():
	return attacking


func _on_battle_enemy_1_done_with_damage_or_death() -> void:
	enemies_responded_as_done[0] = true


func _on_battle_enemy_2_done_with_damage_or_death() -> void:
	enemies_responded_as_done[1] = true


func _on_battle_enemy_3_done_with_damage_or_death() -> void:
	enemies_responded_as_done[2] = true


func _on_finish_selecting_button_pressed() -> void:
	var enemies_selected = [false, false, false]
	var count_enemies_selected = 0
	
	for enemy_i in range(len(enemies)):
		var enemy = enemies[enemy_i]
		if (enemy.is_selected()):
			enemies_selected[enemy_i] = true
			count_enemies_selected += 1
	
	if (count_enemies_selected == 0):
		# TODO: say that the player needs to select at least one enemy
		return
	
	enemies.map(func(enemy): enemy.done_selecting())
	move_scroll(true)
	
	battle_scene.done_selecting_enemies(enemies_selected)


func _on_boss_done_with_damage_or_death() -> void:
	enemies_responded_as_done[3] = true
