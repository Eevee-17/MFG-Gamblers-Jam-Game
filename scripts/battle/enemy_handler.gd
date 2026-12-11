extends Node2D


var SELECTING_BUTTON_MOVE_TIME = 0.5
var WAIT_TIME_AFTER_ENEMY_ATTACKS = 0.5


var enemies
var battle_scene
var finish_selecting_button
var attacking = false
var initial_enemy_count
var enemies_responded_as_done = [false, false, false]
var select_enemies_button_bottom_y
var select_enemies_button_top_y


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
	finish_selecting_button = get_node("FinishSelectingButton")
	
	for enemy in enemies:
		enemy.change_enemy_type(randi_range(0, 3))
	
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
	
	for enemy_i in range(len(enemies)):
		var enemy = enemies[enemy_i]
		if (enemy_i == len(enemies) - 1):
			attacking = false
		
		await tree.create_timer(1.0).timeout
		battle_scene.attack_player(enemy, enemy.attack()["amount"])
	
	await tree.create_timer(WAIT_TIME_AFTER_ENEMY_ATTACKS).timeout
	
	battle_scene.damage_done_to_player()


func damage_many(enemies_selected, attack_damage, dont_split_damage := false):
	enemies_responded_as_done = [false, false, false]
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
