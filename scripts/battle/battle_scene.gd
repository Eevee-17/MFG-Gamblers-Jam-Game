extends Node2D


enum State {
	SELECT_ACTION,
	SELECT_ATTACK,
	SELECT_ENEMIES,
	NOTE_SELECT,
	SHRED_IT_ATTACK,
	CRANK,
	PLAYER_ATTACKING,
	ENEMY_ATTACKING,
	PLAYER_FINISHING_BATTLE,
}
enum Attack {
	PLUCK,
	POWER_CHORD,
	VIBRATO,
	SLIDE,
	SHRED_IT,
}


@export var ELEVEN_FLASH_LENGTH = 0.5
@export var BUTTON_FADE_LENGTH = 0.15
@export var PLAYER_RUN_PATH_SPEED = 1.0
@export var SHRED_IT_TIME = 11.0
@export var SHRED_IT_MAX_DAMAGE = 300.0

@export var PLAYER_DEATH_FLASH_TIME = 0.05
@export var PLAYER_DEATH_HOLD_TIME = 1.0
@export var BOSS_DEATH_FLASH_TIME = 0.05
@export var BOSS_DEATH_HOLD_TIME = 1.0

@export var note_sample: AudioStream
@export var boss_death_sound: AudioStream

@export var silhouette_shader_material: ShaderMaterial

@export var shred_indicator_scene: PackedScene

var SAMPLE_PITCH_SCALES = [
	0.52, # E2
	0.69, # A2
	0.90, # D3
	1.19, # G3
	1.51, # B3
	2.00, # E4
]

var state
var finish_battle = false
var player_dead = false
var selected_attack
var ui
var action_buttons
var note_select
var enemy_handler
var enemies
var player
var player_path_follower
var bar
var shred_it_button
var shred_it_text
var music
var boss_music
var tips_music
var enemies_selected
var overlay_layer
var attack_animation_followers
var bar_max_sound
var crank
var alert_background
var unlock_attack_alert
var unlocked_power_chord_shown = false

var shred_it_damage = 0


func change_state(s):
	state = s
	
	match state:
		State.SELECT_ACTION:
			note_select.hide()
			crank.hide()
			fade_out_button(shred_it_button, 0)
			
			fade_in_button(action_buttons[0], BUTTON_FADE_LENGTH)
			fade_in_button(action_buttons[1], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[2], 0.0)#fade_in_button(action_buttons[2], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[3], 0.0)#fade_in_button(action_buttons[3], BUTTON_FADE_LENGTH)
			fade_in_button(action_buttons[4], BUTTON_FADE_LENGTH)
			action_buttons[0].text = "Attacks"
			action_buttons[1].text = "Crank"
			#action_buttons[2].text = "Special"
			#action_buttons[3].text = "Defend"
			action_buttons[4].text = "Quit to Title"
			
			music.bus = "Master"
			
			player.show_idle()
		State.SELECT_ATTACK:
			# TODO: implement attacks BEND and SLIDE
			fade_out_button(action_buttons[2], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[3], BUTTON_FADE_LENGTH)
			
			action_buttons[0].text = "PLUCK"
			if (GlobalState.level >= 6):
				action_buttons[1].text = "POWER CHORD"
				
				if (GlobalState.level == 6 and !unlocked_power_chord_shown):
					unlocked_power_chord_shown = true
					alert_background.show()
					unlock_attack_alert.show()
					play_music(false)
					tips_music.playing = true
			else:
				fade_out_button(action_buttons[1], BUTTON_FADE_LENGTH)
			#action_buttons[2].text = "BEND"
			#action_buttons[3].text = "SLIDE"
			action_buttons[4].text = "Back"
			
			if (GlobalState.bar_level == 11):
				fade_in_button(shred_it_button, BUTTON_FADE_LENGTH)
		State.SELECT_ENEMIES:
			fade_out_button(shred_it_button, BUTTON_FADE_LENGTH)
			
			fade_out_button(action_buttons[0], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[1], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[2], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[3], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[4], BUTTON_FADE_LENGTH)
			
			enemy_handler.select_enemies()
		State.NOTE_SELECT:
			note_select.enable()
			note_select.show()
			
			music.bus = "Muffle"
		State.SHRED_IT_ATTACK:
			fade_out_button(shred_it_button, BUTTON_FADE_LENGTH)
			
			fade_out_button(action_buttons[0], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[1], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[2], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[3], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[4], BUTTON_FADE_LENGTH)
			
			music.bus = "Muffle"
			
			player.show_attack()
		State.CRANK:
			fade_out_button(action_buttons[0], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[1], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[2], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[3], BUTTON_FADE_LENGTH)
			fade_out_button(action_buttons[4], BUTTON_FADE_LENGTH)
			
			crank.enable()
			crank.show()
		State.PLAYER_ATTACKING:
			note_select.disable()
			note_select.hide()
			
			music.bus = "Master"
			
			player.show_attack()
		State.ENEMY_ATTACKING:
			music.bus = "Master"
			
			player.show_idle()
		State.PLAYER_FINISHING_BATTLE:
			pass


func _ready() -> void:
	ui = get_node("UI")
	action_buttons = ui.get_node("ActionStation").get_children()
	note_select = get_node("UI/NoteSelect")
	enemy_handler = get_node("Enemies")
	enemies = enemy_handler.get_enemies_list()
	player = get_node("PlayerRunPath/PathFollow2D/BattlePlayer")
	player_path_follower = player.get_parent()
	bar = ui.get_node("Bar")
	shred_it_button = ui.get_node("ActionStation/ShredItButton")
	shred_it_text = ui.get_node("ShredItText")
	shred_it_text.hide()
	music = get_node("Music")
	boss_music = get_node("BossMusic")
	tips_music = get_node("TipsMusic")
	play_music(true)
	overlay_layer = get_node("OverlayLayer")
	player_dead = false
	attack_animation_followers = get_node("AttackAnimations").get_children().map(func(attack_path): return attack_path.get_child(0))
	bar_max_sound = get_node("BarMaxSound")
	crank = get_node("UI/Crank")
	alert_background = get_node("OverlayLayer/AlertBackground")
	unlock_attack_alert = alert_background.get_node("UnlockedAttack")
	alert_background.hide()
	unlock_attack_alert.hide()
	
	change_state(State.SELECT_ACTION)


func _process(delta: float) -> void:
	if (finish_battle): # wrap up the battle once the player wins
		if (player.animation != "running"):
			print("run")
			player.play("running")
		
		var player_path_progress = player_path_follower.progress_ratio + PLAYER_RUN_PATH_SPEED * delta
		if (player_path_progress >= 1.0):
			get_node("TransitionLayer/Fade").fade_out_end()
		else:
			player_path_follower.progress_ratio = player_path_progress
	
	#if (Input.is_action_just_pressed("ui_up")):
	#	bar.increase_level(1)
	#if (Input.is_action_just_pressed("ui_down")):
	#	bar.decrease_level(1)


func _unhandled_key_input(event: InputEvent) -> void:
	if (state == State.SHRED_IT_ATTACK and event.is_pressed() and !event.is_echo()):
		shred_it_damage += 1
		
		# create note of random pitch and play it
		var note = AudioStreamPlayer.new()
		note.volume_db = 4.0
		note.bus = "Note"
		note.stream = note_sample
		note.pitch_scale = SAMPLE_PITCH_SCALES[randi_range(0, len(SAMPLE_PITCH_SCALES) - 1)]
		add_child(note)
		note.play()
		get_tree().create_timer(note_sample.get_length()).timeout.connect(func():
			note.stop()
			note.queue_free()
		)
		
		var shred_it_indicator = shred_indicator_scene.instantiate()
		shred_it_text.add_child(shred_it_indicator)


func fade_in_button(button, time):
	button.disabled = false
	
	var fade_tween = create_tween()
	fade_tween.set_trans(Tween.TRANS_SINE)
	fade_tween.set_ease(Tween.EASE_OUT)
	fade_tween.tween_property(button, "modulate:a", 1.0, time)


func fade_out_button(button, time):
	button.disabled = true
	
	var fade_tween = create_tween()
	fade_tween.set_trans(Tween.TRANS_SINE)
	fade_tween.set_ease(Tween.EASE_OUT)
	fade_tween.tween_property(button, "modulate:a", 0.0, time)


func play_music(play):
	if (GlobalState.level != 11):
		music.playing = play
	else:
		boss_music.playing = play


func damage_done_to_enemies(enemy_list):
	enemies = enemy_handler.get_enemies_list()
	if (len(enemies) == 0):
		change_state(State.PLAYER_FINISHING_BATTLE)
		print("all enemies killed")
		finish_battle = true
		GlobalState.player_hp = player.current_health
		player.get_node("HealthBar").hide()
	change_state(State.ENEMY_ATTACKING)
	enemy_handler.enemy_attack()


func damage_done_to_player():
	if (!enemy_handler.is_attacking() and state == State.ENEMY_ATTACKING):
		await get_tree().create_timer(1.0).timeout
		change_state(State.SELECT_ACTION)


func attack_player(enemy, attack_damage):
	await attack_animation_followers[enemy.get_enemy_i()].go(true)
	player.damage(attack_damage)


func player_died():
	if (player_dead):
		return
	
	player_dead = true
	
	var tree = get_tree()
	while (enemy_handler.is_attacking()):
		await tree.create_timer(1.0).timeout
	
	await tree.create_timer(1.0).timeout
	
	var mask_background = ColorRect.new()
	mask_background.set_anchors_preset(Control.PRESET_FULL_RECT)
	mask_background.color = Color(0.0, 1.0, 0.0, 1.0)
	
	var post_canvas = CanvasLayer.new()
	post_canvas.layer = 10
	var post = ColorRect.new()
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.material = silhouette_shader_material
	post_canvas.add_child(post)
	
	overlay_layer.add_child(mask_background)
	var player_run_path = player_path_follower.get_parent()
	player_run_path.get_parent().remove_child(player_run_path)
	overlay_layer.add_child(player_run_path)
	overlay_layer.add_child(post_canvas)
	
	for child in player.get_children():
		player.remove_child(child)
		child.queue_free()
	
	play_music(false)
	
	silhouette_shader_material.set_shader_parameter("swap_bw", true)
	await tree.create_timer(PLAYER_DEATH_FLASH_TIME).timeout
	silhouette_shader_material.set_shader_parameter("swap_bw", false)
	await tree.create_timer(PLAYER_DEATH_HOLD_TIME).timeout
	
	tree.change_scene_to_file("res://scenes/game_over.tscn")


func done_selecting_enemies(new_enemies_selected):
	enemies_selected = new_enemies_selected
	change_state(State.NOTE_SELECT)
	
	match selected_attack:
		Attack.PLUCK:
			note_select.run_pluck()
		Attack.POWER_CHORD:
			note_select.run_power_chord()
		Attack.VIBRATO:
			pass
		Attack.SLIDE:
			pass


func crank_selected(crank_text):
	crank.hide()
	
	if (crank_text.attack_damage != 0.0):
		if (crank_text.attack_self):
			player.damage(crank_text.attack_damage)
			change_state(State.ENEMY_ATTACKING)
			enemy_handler.enemy_attack()
		else:
			enemies_selected = [true, false, false]
			enemy_handler.damage_many(enemies_selected, crank_text.attack_damage)
	elif (crank_text.heal_amount != 0.0):
		if (crank_text.heal_self):
			player.heal(crank_text.heal_amount)
			change_state(State.ENEMY_ATTACKING)
			enemy_handler.enemy_attack()
		else:
			enemy_handler.heal_one(crank_text.heal_amount)
	elif (crank_text.bar_fill != 0):
		bar.increase_level(5)
		change_state(State.ENEMY_ATTACKING)
		enemy_handler.enemy_attack()


func _on_bar_eleven() -> void:
	bar_max_sound.play()
	
	# flash screen white
	var flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.add_child(flash)
	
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
			change_state(State.SELECT_ENEMIES)
		State.SELECT_ENEMIES:
			pass
		State.NOTE_SELECT:
			pass
		State.SHRED_IT_ATTACK:
			pass
		State.CRANK:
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
			change_state(State.CRANK)
		State.SELECT_ATTACK:
			selected_attack = Attack.POWER_CHORD
			change_state(State.SELECT_ENEMIES)
		State.SELECT_ENEMIES:
			pass
		State.NOTE_SELECT:
			pass
		State.SHRED_IT_ATTACK:
			pass
		State.CRANK:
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
			change_state(State.SELECT_ENEMIES)
		State.SELECT_ENEMIES:
			pass
		State.NOTE_SELECT:
			pass
		State.SHRED_IT_ATTACK:
			pass
		State.CRANK:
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
			change_state(State.SELECT_ENEMIES)
		State.SELECT_ENEMIES:
			pass
		State.NOTE_SELECT:
			pass
		State.SHRED_IT_ATTACK:
			pass
		State.CRANK:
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
			get_tree().change_scene_to_file("res://scenes/title_screen/title_screen.tscn")
		State.SELECT_ATTACK:
			change_state(State.SELECT_ACTION)
		State.SELECT_ENEMIES:
			pass
		State.NOTE_SELECT:
			pass
		State.SHRED_IT_ATTACK:
			pass
		State.CRANK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass
		State.PLAYER_FINISHING_BATTLE:
			pass


func _on_shred_it_button_pressed() -> void:
	shred_it_damage = 0
	
	selected_attack = Attack.SHRED_IT
	change_state(State.SHRED_IT_ATTACK)
	bar.set_level(0)
	
	shred_it_text.show()
	await get_tree().create_timer(SHRED_IT_TIME).timeout
	shred_it_text.hide()
	
	enemies_selected = enemy_handler.get_if_enemies_existing()
	enemy_handler.damage_many(enemies_selected, min(shred_it_damage, SHRED_IT_MAX_DAMAGE), true)


func _on_note_select_finish(attack_damage: float, success: float) -> void:
	change_state(State.PLAYER_ATTACKING)
	print("attack damage: ", attack_damage, "; success: ", success)
	
	# animate attack
	for enemy_i in range(len(enemies_selected)):
		if (enemies_selected[enemy_i]):
			if (success < 0.5):
				attack_animation_followers[enemy_i].set_weak()
			elif (success < 1.0):
				attack_animation_followers[enemy_i].set_normal()
			elif (success >= 1.0):
				attack_animation_followers[enemy_i].set_strong()
			
			await attack_animation_followers[enemies[enemy_i].get_enemy_i()].go(false)
	
	enemy_handler.damage_many(enemies_selected, attack_damage)
	
	# decrease/increase bar level based on success
	if (success <= 0):
		bar.decrease_level(2)
	elif (success < 0.5):
		bar.decrease_level(1)
	elif (success < 1.0):
		bar.increase_level(1)
	elif (success >= 1.0):
		bar.increase_level(2)


func _on_crank_go_back() -> void:
	change_state(State.SELECT_ACTION)


func _on_unlocked_attack_ok_button_pressed() -> void:
	alert_background.hide()
	unlock_attack_alert.hide()
	play_music(true)
	tips_music.playing = false


func _on_boss_boss_death() -> void:
	var mask_background = ColorRect.new()
	mask_background.set_anchors_preset(Control.PRESET_FULL_RECT)
	mask_background.color = Color(0.0, 1.0, 0.0, 1.0)
	
	var post_canvas = CanvasLayer.new()
	post_canvas.layer = 10
	var post = ColorRect.new()
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.material = silhouette_shader_material
	post_canvas.add_child(post)
	
	overlay_layer.add_child(mask_background)
	var boss_run_path = enemies[-1].get_parent().get_parent()
	boss_run_path.get_parent().remove_child(boss_run_path)
	overlay_layer.add_child(boss_run_path)
	overlay_layer.add_child(post_canvas)
	
	for child in player.get_children():
		player.remove_child(child)
		child.queue_free()
	
	play_music(false)
	
	# play boss death sound
	var death_shriek = AudioStreamPlayer.new()
	death_shriek.volume_db = 4.0
	death_shriek.bus = "SFX"
	death_shriek.stream = boss_death_sound
	add_child(death_shriek)
	
	silhouette_shader_material.set_shader_parameter("swap_bw", true)
	await get_tree().create_timer(BOSS_DEATH_FLASH_TIME).timeout
	silhouette_shader_material.set_shader_parameter("swap_bw", false)
	
	death_shriek.play()
	await death_shriek.finished
	
	GlobalState.next_level()
