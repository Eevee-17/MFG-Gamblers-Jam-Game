extends PathFollow2D


@export var animation_movement_speed: float = 2.0
@export var HIT_ANIMATION_TIME: float = 0.2
@export var ENEMY_ATTACK_HIT_PITCH: float = 0.8
@export var PLAYER_ATTACK_HIT_PITCH: float = 1.0

var attack_sprite
var animating = false
var is_enemy_attack = false
var hit_sprite
var hit_sound


func _ready() -> void:
	attack_sprite = get_node("AttackSprite")
	hit_sprite = get_node("HitSprite")
	hit_sound = get_node("HitSound")
	animating = false
	is_enemy_attack = false
	self.progress_ratio = 0
	hide()
	hit_sprite.hide()


func _process(delta: float) -> void:
	if (animating):
		var new_progress_ratio
		
		if (is_enemy_attack):
			new_progress_ratio = self.progress_ratio - animation_movement_speed * delta
			if (new_progress_ratio <= 0.0):
				new_progress_ratio = 0.0
				hit_animation()
		else:
			new_progress_ratio = self.progress_ratio + animation_movement_speed * delta
			if (new_progress_ratio >= 1.0):
				new_progress_ratio = 1.0
				hit_animation()
		
		self.progress_ratio = new_progress_ratio



func go(from_enemy):
	is_enemy_attack = from_enemy
	attack_sprite.flip_h = is_enemy_attack
	if (is_enemy_attack):
		set_normal()
		self.progress_ratio = 1.0
		self.material.set_shader_parameter("make_color_adjustment", true)
		hit_sound.pitch_scale = ENEMY_ATTACK_HIT_PITCH
	else:
		self.progress_ratio = 0.0
		self.material.set_shader_parameter("make_color_adjustment", false)
		hit_sound.pitch_scale = PLAYER_ATTACK_HIT_PITCH
	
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


func hit_animation():
	hit_sprite.scale = Vector2.ZERO
	hit_sprite.show()
	attack_sprite.hide()
	if (!hit_sound.playing):
		hit_sound.playing = true
	var explode_tween = create_tween()
	explode_tween.tween_property(hit_sprite, "scale", Vector2.ONE, HIT_ANIMATION_TIME)
	explode_tween.set_trans(Tween.TRANS_SPRING)
	explode_tween.set_ease(Tween.EASE_OUT)
	explode_tween.tween_callback(func():
		animating = false
		hit_sprite.hide()
		hide()
		attack_sprite.show()
	)
