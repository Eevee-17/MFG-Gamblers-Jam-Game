extends AnimatedSprite2D


var RUN_SPEED = 400.0
var MAX_HEALTH_RANGES = {
	"0": [50, 100],
	"1": [80, 150],
	"2": [100, 150],
	"3": [150, 200],
}
var ATTACK_RANGES = {
	"0": [5, 15],
	"1": [5, 20],
	"2": [10, 20],
	"3": [15, 25],
}

var max_health
var current_health
var enemy_type_id
var hp_bar
var run_distance
var battle_scene
# TODO: var prepped_attack # above head


func _ready() -> void:
	battle_scene = get_parent().get_parent()
	run_distance = get_window().size.x + 500
	
	change_enemy_type()


func change_enemy_type():
	enemy_type_id = str(self.frame)
	max_health = randi_range(MAX_HEALTH_RANGES[enemy_type_id][0], MAX_HEALTH_RANGES[enemy_type_id][1])
	current_health = max_health
	hp_bar = get_node("HealthBar")
	hp_bar.update(current_health)


func _process(delta: float) -> void:
	if (current_health <= 0):
		self.position.x += RUN_SPEED * delta
		if (self.position.x > run_distance):
			get_parent().remove_child(self)
			battle_scene.damage_done_to_enemy(self)
			queue_free()


func damage(attack_damage):
	current_health -= attack_damage
	# TODO: damage animation
	hp_bar.update(current_health)
	
	if (current_health <= 0):
		hp_bar.update(0)
		die()
	else:
		battle_scene.damage_done_to_enemy(self)


func die():
	print("enemy dead: ", self)
	self.flip_h = true


func attack():
	return randf_range(ATTACK_RANGES[enemy_type_id][0], ATTACK_RANGES[enemy_type_id][1]) # TODO: might be cool to have indicator of attack before the attack, so logic here should be done elsewhere
