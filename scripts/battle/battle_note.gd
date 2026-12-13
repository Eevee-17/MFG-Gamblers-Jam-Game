extends Sprite2D


var MOVEMENT_SPEED = 200.0
var MOVE_PAST_IF_NOT_HIT = 100.0
var MARGIN_FOR_HIT_ERROR = 60.0

var receiver
var in_range = false


func _ready() -> void:
	receiver = self.get_parent().get_parent()


func _process(delta: float) -> void:
	self.position.x -= MOVEMENT_SPEED * delta
	if (self.position.x < -MOVE_PAST_IF_NOT_HIT):
		self.queue_free()
	if (self.position.x >= -MARGIN_FOR_HIT_ERROR
			and self.position.x <= MARGIN_FOR_HIT_ERROR
			and !in_range):
		in_range = true
		receiver.note_entering_range(self)
	elif (in_range and self.position.x < -MARGIN_FOR_HIT_ERROR):
		in_range = false
		receiver.note_exiting_range(self)
