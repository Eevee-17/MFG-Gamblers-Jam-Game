extends Sprite2D


@export var damage_popup_scene: PackedScene

var max_health = 200.0
var current_health
var hp_bar
var battle_scene


func _ready() -> void:
	hp_bar = get_node("HealthBar")
	if (GlobalState.player_hp < 0):
		current_health = max_health
	else:
		current_health = GlobalState.player_hp
	hp_bar.update(current_health, max_health)
	battle_scene = get_parent().get_parent().get_parent()
	
	hp_bar.set_player_font()
	hp_bar.show()


func damage(attack_damage):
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
