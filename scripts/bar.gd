extends AnimatedSprite2D


signal eleven


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.frame = 0
	for i in range(12):
		get_child(i).hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func increase_level():
	if (self.frame < 11):
		get_child(self.frame).hide()
		self.frame += 1
		get_child(self.frame).show()
	if (self.frame == 11):
		eleven.emit()
		self.material.set_shader_parameter("x_amplitude", 2.0)


func decrease_level():
	if (self.frame == 11):
		self.material.set_shader_parameter("x_amplitude", 0.0)
	if (self.frame > 0):
		get_child(self.frame).hide()
		self.frame -= 1
		get_child(self.frame).show()


func set_level(lvl):
	if (lvl >= 0 and lvl <= 11):
		get_child(self.frame).hide()
		self.frame = lvl
		get_child(self.frame).show()
	if (self.frame == 11):
		eleven.emit()
		self.material.set_shader_parameter("x_amplitude", 2.0)
	else:
		self.material.set_shader_parameter("x_amplitude", 0.0)
