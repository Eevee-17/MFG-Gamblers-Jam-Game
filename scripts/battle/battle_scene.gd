extends Node2D


enum State {
	SELECT_ACTION,
	SELECT_ATTACK,
	NOTE_SELECT,
	CRANK_IT_ATTACK,
	PLAYER_ATTACKING,
	ENEMY_ATTACKING,
	PLAYER_FINISHING_BATTLE,
}
enum Attack {
	PLUCK,
	POWER_CHORD,
	VIBRATO,
	SLIDE,
	CRANK_IT,
}


var ELEVEN_FLASH_LENGTH = 0.5
var PLAYER_RUN_PATH_SPEED = 1.0

var state
var finish_battle = false
var selected_attack
var action_station
var action_buttons
var note_select
var enemy_handler
var enemies
var player
var player_path_follower
var bar
var crank_it_button
var music


func change_state(s):
	state = s
	
	match state:
		State.SELECT_ACTION:
			note_select.hide()
			crank_it_button.hide()
			
			action_buttons[0].show()
			action_buttons[1].show()
			action_buttons[2].show()
			action_buttons[3].show()
			action_buttons[4].show()
			action_buttons[0].text = "Attacks"
			action_buttons[1].text = "Special"
			action_buttons[2].text = "Crank"
			action_buttons[3].text = "Defend"
			action_buttons[4].text = "Quit"
		State.SELECT_ATTACK:
			action_buttons[0].text = "PLUCK"
			action_buttons[1].text = "POWER CHORD"
			action_buttons[2].text = "BEND"
			action_buttons[3].text = "SLIDE"
			action_buttons[4].text = "Back"
			
			if (bar.get_level() == 11):
				crank_it_button.show()
		State.NOTE_SELECT:
			note_select.enable()
			note_select.show()
			crank_it_button.hide()
			
			action_buttons[0].hide()
			action_buttons[1].hide()
			action_buttons[2].hide()
			action_buttons[3].hide()
			action_buttons[4].hide()
		State.CRANK_IT_ATTACK:
			crank_it_button.hide()
			
			action_buttons[0].hide()
			action_buttons[1].hide()
			action_buttons[2].hide()
			action_buttons[3].hide()
			action_buttons[4].hide()
		State.PLAYER_ATTACKING:
			note_select.disable()
			note_select.hide()
		State.ENEMY_ATTACKING:
			pass
		State.PLAYER_FINISHING_BATTLE:
			pass


func _ready() -> void:
	action_station = get_node("AttackStation/ActionStation")
	action_buttons = action_station.get_children()
	note_select = get_node("AttackStation/NoteSelect")
	enemy_handler = get_node("Enemies")
	enemies = enemy_handler.get_enemies_list()
	player = get_node("PlayerRunPath/PathFollow2D/BattlePlayer")
	player_path_follower = player.get_parent()
	bar = get_node("Bar")
	crank_it_button = get_node("AttackStation/ActionStation/CrankItButton")
	music = get_node("Music")
	music.playing = true
	
	change_state(State.SELECT_ACTION)


func _process(delta: float) -> void:
	if (finish_battle):
		var player_path_progress = player_path_follower.progress_ratio + PLAYER_RUN_PATH_SPEED * delta
		if (player_path_progress >= 1.0):
			get_tree().quit()
		else:
			player_path_follower.progress_ratio = player_path_progress
	
	# TODO: remove this debug stuff
	if (Input.is_action_just_pressed("ui_up")):
		bar.increase_level(1)
	if (Input.is_action_just_pressed("ui_down")):
		bar.decrease_level(1)


func damage_done_to_enemy(enemy):
	if (enemy.is_dead()):
		bar.increase_level(1)
	
	enemies = enemy_handler.get_enemies_list()
	if (state != State.CRANK_IT_ATTACK):
		if (len(enemies) == 0):
			change_state(State.PLAYER_FINISHING_BATTLE)
			print("all enemies killed")
			finish_battle = true
			player.get_node("HealthBar").hide()
		change_state(State.ENEMY_ATTACKING)
		enemy_handler.enemy_attack()


func damage_done_to_enemies(enemy_list):
	enemies = enemy_handler.get_enemies_list()
	if (len(enemies) == 0):
		change_state(State.PLAYER_FINISHING_BATTLE)
		print("all enemies killed")
		finish_battle = true
		player.get_node("HealthBar").hide()
	change_state(State.ENEMY_ATTACKING)
	enemy_handler.enemy_attack()


func damage_done_to_player():
	if (!enemy_handler.is_attacking()):
		change_state(State.SELECT_ACTION)


func attack_player(attack_damage):
	player.damage(attack_damage)


func _on_bar_eleven() -> void:
	var flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	get_node("CanvasLayer").add_child(flash)
	
	var flash_tween = create_tween()
	flash_tween.tween_property(flash, "modulate:a", 0.0, ELEVEN_FLASH_LENGTH)
	flash_tween.set_trans(Tween.TRANS_SINE)
	flash_tween.set_ease(Tween.EASE_OUT)
	flash_tween.tween_callback(flash.queue_free)


func _on_battle_action_button_1_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			change_state(State.SELECT_ATTACK)
		State.SELECT_ATTACK:
			selected_attack = Attack.PLUCK
			change_state(State.NOTE_SELECT)
			note_select.run_pluck()
		State.NOTE_SELECT:
			pass
		State.CRANK_IT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass
		State.PLAYER_FINISHING_BATTLE:
			pass


func _on_battle_action_button_2_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			pass
		State.SELECT_ATTACK:
			selected_attack = Attack.POWER_CHORD
			change_state(State.NOTE_SELECT)
			note_select.run_power_chord()
		State.NOTE_SELECT:
			pass
		State.CRANK_IT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass
		State.PLAYER_FINISHING_BATTLE:
			pass


func _on_battle_action_button_3_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			pass
		State.SELECT_ATTACK:
			selected_attack = Attack.VIBRATO
			change_state(State.NOTE_SELECT)
		State.NOTE_SELECT:
			pass
		State.CRANK_IT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass
		State.PLAYER_FINISHING_BATTLE:
			pass


func _on_battle_action_button_4_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			pass
		State.SELECT_ATTACK:
			selected_attack = Attack.SLIDE
			change_state(State.NOTE_SELECT)
		State.NOTE_SELECT:
			pass
		State.CRANK_IT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass
		State.PLAYER_FINISHING_BATTLE:
			pass


func _on_battle_action_button_5_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			get_tree().quit()
		State.SELECT_ATTACK:
			change_state(State.SELECT_ACTION)
		State.NOTE_SELECT:
			pass
		State.CRANK_IT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass
		State.PLAYER_FINISHING_BATTLE:
			pass


func _on_crank_it_button_pressed() -> void:
	selected_attack = Attack.CRANK_IT
	change_state(State.CRANK_IT_ATTACK)
	bar.set_level(0)
	
	var attack_damage = 300 # TODO: "You have 10 seconds to spam as many keys as you can. The more keys you press, the more damage you do!" (though max at 300)
	#var attack_damage = 0
	enemy_handler.damage_all(attack_damage)


func _on_note_select_finish(attack_damage: float, success: float) -> void:
	change_state(State.PLAYER_ATTACKING)
	print("attack damage: ", attack_damage, "; success: ", success)
	
	# TODO: animate attack done
	enemies[0].damage(attack_damage) # TODO: multiple enemy support, but this means that we might need to have the player select an emeny to attack, or just do AOE
	
	if (success <= 0):
		bar.decrease_level(2)
	elif (success < 0.5):
		bar.decrease_level(1)
	elif (success < 1.0):
		bar.increase_level(1)
	elif (success >= 1.0):
		bar.increase_level(2)
