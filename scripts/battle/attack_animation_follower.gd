extends PathFollow2D


@export var animation_movement_speed: float = 2.0

var attack_sprite
var animating = false
var is_enemy_attack = false


func _ready() -> void:
	attack_sprite = get_node("AttackSprite")
	animating = false
	is_enemy_attack = false
	self.progress_ratio = 0
	hide()


func _process(delta: float) -> void:
	if (animating):
		var new_progress_ratio
		
		if (is_enemy_attack):
			new_progress_ratio = self.progress_ratio - animation_movement_speed * delta
			if (new_progress_ratio <= 0.0):
				new_progress_ratio = 0.0
				animating = false
				hide()
		else:
			new_progress_ratio = self.progress_ratio + animation_movement_speed * delta
			if (new_progress_ratio >= 1.0):
				new_progress_ratio = 1.0
				animating = false
				hide()
		
		self.progress_ratio = new_progress_ratio


func go(from_enemy):
	is_enemy_attack = from_enemy
	attack_sprite.flip_h = is_enemy_attack
	if (is_enemy_attack):
		set_normal()
		self.progress_ratio = 1.0
	else:
		self.progress_ratio = 0.0
	
	show()
	animating = true
	
	while (animating):
		await get_tree().create_timer(0.1).timeout


func set_weak():
	attack_sprite.frame = 0


func set_normal():
	attack_sprite.frame = 1


func set_strong():
	attack_sprite.frame = 2
