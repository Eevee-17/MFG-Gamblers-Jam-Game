extends Node2D


@export var WIND_SPEED: float
@export var WIND_PATH_SPEED_MULTIPLIERS: Array[float]
var paths


func _ready() -> void:
	paths = get_children().map(func(path): return path.get_children())


func _process(delta: float) -> void:
	for path_i in range(len(paths)):
		var path = paths[path_i]
		var path_speed_multiplier = WIND_PATH_SPEED_MULTIPLIERS[path_i]
		var adjusted_wind_speed = WIND_SPEED * path_speed_multiplier
		
		path.map(func(path_follower): path_follower.progress += adjusted_wind_speed * delta)
