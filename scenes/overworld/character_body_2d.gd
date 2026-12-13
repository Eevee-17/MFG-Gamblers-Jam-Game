extends CharacterBody2D

const SPEED = 0
@export var JUMP_VELOCITY = -600.0

@export var max_slide_time = 5.0

@export var gravity_scale: float = 1.8
@export var slam_speed: float = 2000.0
@export var slam_action: StringName = &"shift"
@export var normal_texture: Texture2D
@export var slide_texture: Texture2D
@export var slide_offset_y: float = 190.0
@export var slide_hitbox_size: Vector2 = Vector2(200, 250)
@export var slide_hitbox_offset_y: float = 80

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var base_sprite_y: float = 0.0
var base_hitbox_y: float = 0.0
var base_hitbox_size: Vector2 = Vector2.ZERO
var is_sliding: bool = false
var is_slamming: bool = false
var _applied_slide_state: bool = false
var _shift_was_pressed: bool = false
var disable_actions: bool = false

func _ready() -> void:
	if sprite:
		base_sprite_y = sprite.position.y
		if normal_texture:
			sprite.texture = normal_texture

	if collision and collision.shape:
		collision.shape = collision.shape.duplicate()
		base_hitbox_y = collision.position.y
		if collision.shape is RectangleShape2D:
			base_hitbox_size = collision.shape.size

	_apply_slide_visuals(false)


func _process(delta: float) -> void:
	if Input.is_action_pressed("slide") and !disable_actions:
		is_sliding = true
	else:
		is_sliding = false
	#if Input.is_action_just_pressed("slide") and !disable_actions:
	#	is_sliding = true
	if (Input.is_action_just_released("slide") or disable_actions):
		is_sliding = false


func _physics_process(delta: float) -> void:
	var shift_down := Input.is_key_pressed(KEY_SHIFT)
	var slam_just_pressed := false
	if InputMap.has_action(slam_action):
		slam_just_pressed = Input.is_action_just_pressed(slam_action)
	else:
		slam_just_pressed = shift_down and not _shift_was_pressed
	_shift_was_pressed = shift_down

	if is_on_floor():
		is_slamming = false
	elif slam_just_pressed: # FIXME: right now, trees can spawn above rocks, so jumping and sliding at the same time is needed. Fixed as slide then jump for now
		is_slamming = true
		#is_sliding = false
		velocity.y = slam_speed

	if is_slamming:
		velocity.y = max(velocity.y, slam_speed)
	elif not is_on_floor():
		velocity += get_gravity() * gravity_scale * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and !disable_actions:
		#is_sliding = false
		is_slamming = false
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if is_sliding != _applied_slide_state:
		_apply_slide_visuals(is_sliding)

	move_and_slide()

func _apply_slide_visuals(sliding: bool) -> void:
	_applied_slide_state = sliding

	if sprite:
		if sliding:
			if slide_texture:
				sprite.texture = slide_texture
			sprite.position.y = base_sprite_y + slide_offset_y
		else:
			if normal_texture:
				sprite.texture = normal_texture
			sprite.position.y = base_sprite_y

	if collision and collision.shape:
		if sliding:
			collision.position.y = base_hitbox_y + slide_hitbox_offset_y
			if collision.shape is RectangleShape2D:
				collision.shape.size = slide_hitbox_size
		else:
			collision.position.y = base_hitbox_y
			if collision.shape is RectangleShape2D and base_hitbox_size != Vector2.ZERO:
				collision.shape.size = base_hitbox_size


func _on_sprite_2d_stopped_scrolling() -> void:
	disable_actions = true


func _on_sprite_2d_2_stopped_scrolling() -> void:
	disable_actions = true
