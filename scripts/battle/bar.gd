extends AnimatedSprite2D


signal eleven


func _ready() -> void:
	self.frame = 0
	for i in range(12):
		get_child(i).hide()


func _process(delta: float) -> void:
	pass


func increase_level(increase_amount):
	var prev_level = self.frame
	if (self.frame < 11):
		get_child(self.frame).hide()
		if (self.frame + increase_amount >= 11):
			if (self.frame == 10):
				self.frame = 11
			else:
				self.frame = 10
		else:
			self.frame += increase_amount
		get_child(self.frame).show()
	if (prev_level != 11 and self.frame == 11):
		eleven.emit()
		self.material.set_shader_parameter("x_amplitude", 2.0)


func decrease_level(decrease_amount):
	if (self.frame == 11):
		self.material.set_shader_parameter("x_amplitude", 0.0)
	if (self.frame > 0):
		get_child(self.frame).hide()
		if (self.frame - decrease_amount <= 0):
			self.frame = 0
		else:
			self.frame -= decrease_amount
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


func get_level():
	return self.frame
