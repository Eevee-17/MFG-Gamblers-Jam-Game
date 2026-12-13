extends Node2D


@export var damage_popup_scene: PackedScene
@export var low_hp_percent: float = 0.25

@export var max_health = 200.0

var current_health
var hp_bar
var battle_scene
var player_sprite
var hit_background


func _ready() -> void:
	player_sprite = get_node("PlayerSprite")
	hit_background = get_node("HitBackgound")
	hp_bar = get_node("HealthBar")
	if (GlobalState.player_hp < 0):
		current_health = max_health
	else:
		current_health = GlobalState.player_hp
	hp_bar.update(current_health, max_health)
	battle_scene = get_parent().get_parent().get_parent()
	
	hp_bar.set_player_font()
	hp_bar.show()
	
	hit_background.hide()
	show_idle()


func show_idle():
	#hit_background.hide()
	
	if (GlobalState.bar_level == 11):
		player_sprite.play("max_idle")
	elif (current_health <= max_health * low_hp_percent):
		player_sprite.play("low_hp_idle")
	elif (current_health <= 0.0):
		show_hit()
	else:
		player_sprite.play("idle")


func show_attack():
	#hit_background.hide()
	
	if (GlobalState.bar_level == 11):
		player_sprite.play("max_attack")
	elif (current_health <= max_health * low_hp_percent):
		player_sprite.play("low_hp_attack")
	else:
		player_sprite.play("attack")


func show_hit():
	#if (current_health > 0.0):
	#	hit_background.show()
	
	if (GlobalState.bar_level == 11):
		player_sprite.play("max_hit")
	elif (current_health <= max_health * low_hp_percent):
		player_sprite.play("low_hp_hit")
	else:
		player_sprite.play("hit")


func show_running():
	#hit_background.hide()
	
	player_sprite.play("running")


func damage(attack_damage):
	show_hit()
	
	var damage_popup = damage_popup_scene.instantiate()
	damage_popup.set_player_font()
	damage_popup.set_amount(-attack_damage)
	add_child(damage_popup)
	
	current_health = min(current_health - attack_damage, max_health)
	hp_bar.update(current_health, max_health)
	
	if (current_health <= 0):
		current_health = 0
		hp_bar.update(0, max_health)
		die()


func heal(heal_amount):
	var damage_popup = damage_popup_scene.instantiate()
	damage_popup.set_player_font()
	damage_popup.set_amount(heal_amount)
	add_child(damage_popup)
	
	current_health = min(current_health + heal_amount, max_health)
	hp_bar.update(current_health, max_health)


func die():
	battle_scene.player_died()
