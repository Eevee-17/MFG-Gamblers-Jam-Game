extends AnimatedSprite2D

signal done_with_damage_or_death
signal boss_death


enum AttackType {
	ATTACK = 0,
	INCREASE_SELF_STAT = 1,
	DECREASE_PLAYER_STAT = 2,
}


@export var enemy_i: int
@export var is_boss: bool = false

@export var damage_popup_scene: PackedScene

@export var enemy_attack_sounds: Array[AudioStream]
@export var boss_attack_sound: AudioStream

var RUN_PATH_SPEED = 1.0
var WAIT_AFTER_DEATH = 0.75
var HOLD_HIT_ANIMATION_TIME = 0.8
var MAX_HEALTH_RANGES = {
	"0": [50, 100],
	"1": [80, 150],
	"2": [150, 200],
	"boss": [700, 700],
}
var ATTACK_RANGES = {
	"0": [10, 15],
	"1": [5, 20],
	"2": [15, 25],
	"boss": [15, 25],
}

var max_health
var current_health
var enemy_type_id
var hp_bar
var select_button
var select_flame
var battle_scene
var enemy_handler
var run_path_follower
var attack_sound
var dead_timer = 0.0
var run_death = false
var prepped_attack = {
	"type": AttackType.ATTACK,
	"amount": 0,
}


func _ready() -> void:
	run_path_follower = get_parent()
	enemy_handler = run_path_follower.get_parent().get_parent()
	battle_scene = enemy_handler.get_parent()
	hp_bar = get_node("HealthBar")
	select_button = get_node("SelectButton")
	select_flame = get_node("SelectButtonFlame")
	attack_sound = get_node("AttackSound")
	
	change_enemy_type(0)
	
	hp_bar.set_enemy_font()
	hp_bar.show()
	
	select_flame.hide()
	battle_scene.fade_out_button(select_button, 0)
	select_button.reset_selected()


func change_enemy_type(id):
	if (!is_boss):
		enemy_type_id = str(id)
	else:
		enemy_type_id = "boss"
	
	self.play(enemy_type_id + "_idle")
	max_health = randi_range(MAX_HEALTH_RANGES[enemy_type_id][0], MAX_HEALTH_RANGES[enemy_type_id][1])
	current_health = max_health
	hp_bar.update(current_health, max_health)
	prepped_attack = prepare_attack()
	
	if (is_boss):
		attack_sound.stream = boss_attack_sound
	else:
		attack_sound.stream = enemy_attack_sounds[id]


func _process(delta: float) -> void:
	if (is_dead()):
		dead_timer += delta
		if (dead_timer > WAIT_AFTER_DEATH):
			var path_progress = run_path_follower.progress_ratio + RUN_PATH_SPEED * delta
			if (path_progress >= 1.0):
				enemy_handler.remove_child(run_path_follower.get_parent())
				done_with_damage_or_death.emit()
				queue_free()
			else:
				run_path_follower.progress_ratio = path_progress


func damage(attack_damage):
	self.play(enemy_type_id + "_hit")
	
	var damage_popup = damage_popup_scene.instantiate()
	damage_popup.set_enemy_font()
	damage_popup.set_amount(-attack_damage)
	add_child(damage_popup)
	
	current_health = min(current_health - attack_damage, max_health)
	hp_bar.update(current_health, max_health)
	
	if (current_health <= 0):
		hp_bar.update(0, max_health)
		await get_tree().create_timer(WAIT_AFTER_DEATH).timeout
		die()
	else:
		done_with_damage_or_death.emit()
		
		await get_tree().create_timer(HOLD_HIT_ANIMATION_TIME).timeout
		if (self.animation == enemy_type_id + "_hit"):
			self.play(enemy_type_id + "_idle")


func heal(heal_amount):
	var damage_popup = damage_popup_scene.instantiate()
	damage_popup.set_enemy_font()
	damage_popup.set_amount(heal_amount)
	add_child(damage_popup)
	
	current_health = min(current_health + heal_amount, max_health)
	hp_bar.update(current_health, max_health)


func die():
	print("enemy dead: ", self)
	hp_bar.hide()
	
	if (!is_boss):
		self.flip_h = true
		run_death = true
	else:
		boss_death.emit()


func is_dead():
	return run_death


func prepare_attack():
	# TODO: support other attack types
	var new_attack = {
		"type": AttackType.ATTACK,
		"amount": 0,
	}
	
	match new_attack["type"]:
		AttackType.ATTACK:
			new_attack["amount"] = randf_range(ATTACK_RANGES[enemy_type_id][0], ATTACK_RANGES[enemy_type_id][1])
		AttackType.INCREASE_SELF_STAT:
			new_attack["amount"] = 0
		AttackType.DECREASE_PLAYER_STAT:
			new_attack["amount"] = 0
	
	return new_attack


func attack():
	self.play(enemy_type_id + "_attack")
	attack_sound.play()
	
	var use_attack = prepped_attack
	prepped_attack = prepare_attack()
	return use_attack


func attack_done():
	self.play(enemy_type_id + "_idle")


func is_selected():
	return select_button.is_selected()


func reset_selected():
	select_button.reset_selected()


func ready_select():
	reset_selected()
	battle_scene.fade_in_button(select_button, battle_scene.BUTTON_FADE_LENGTH)

func done_selecting():
	select_flame.hide()
	battle_scene.fade_out_button(select_button, battle_scene.BUTTON_FADE_LENGTH)
	select_button.reset_selected()


func force_selected():
	select_button.force_selected()
	select_flame.hide()
	battle_scene.fade_out_button(select_button, 0)


func get_enemy_i():
	return enemy_i
