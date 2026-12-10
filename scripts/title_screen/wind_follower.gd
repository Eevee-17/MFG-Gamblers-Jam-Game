extends PathFollow2D

@export var sprites: SpriteFrames
@export var frame: int

var wind_particles


func _ready() -> void:
	wind_particles = get_node("WindParticles")
	wind_particles.sprite_frames = sprites
	set_frame(frame)


func set_frame(f):
	wind_particles.frame = f
