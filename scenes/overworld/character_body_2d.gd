extends CharacterBody2D

const SPEED = 0
const JUMP_VELOCITY = -500.0

@export var normal_texture: Texture2D
@export var slide_texture: Texture2D
@export var slide_offset_y: float = 190.0 

@onready var sprite: Sprite2D = $Sprite2D

var base_sprite_y: float = 0.0
var is_sliding: bool = false

func _ready() -> void:
	if sprite:
		base_sprite_y = sprite.position.y
		if normal_texture:
			sprite.texture = normal_texture

func _physics_process(delta: float) -> void:

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		is_sliding = false
		velocity.y = JUMP_VELOCITY

	is_sliding = is_on_floor() and Input.is_action_pressed("slide")

	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if sprite:
		if is_sliding:
			if slide_texture:
				sprite.texture = slide_texture
			sprite.position.y = base_sprite_y + slide_offset_y
		else:
			if normal_texture:
				sprite.texture = normal_texture
			sprite.position.y = base_sprite_y

	move_and_slide()
