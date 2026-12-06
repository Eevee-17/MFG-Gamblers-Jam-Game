extends Sprite2D


var MOVEMENT_SPEED = 60.0
var MOVE_PAST_IF_NOT_HIT = 20.0


func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	self.position.x -= MOVEMENT_SPEED * delta
	if (self.position.x < -MOVE_PAST_IF_NOT_HIT):
		self.queue_free()
