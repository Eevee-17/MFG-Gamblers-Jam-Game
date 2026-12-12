extends AnimatedSprite2D


signal eleven


var setup_complete = false


func _ready() -> void:
	for i in range(12):
		get_child(i).hide()
	
	set_level(GlobalState.bar_level)
	
	setup_complete = true


func increase_level(increase_amount):
	var prev_level = GlobalState.bar_level
	if (GlobalState.bar_level < 11):
		get_child(GlobalState.bar_level).hide()
		if (GlobalState.bar_level + increase_amount >= 11):
			if (GlobalState.bar_level == 10):
				GlobalState.bar_level = 11
			else:
				GlobalState.bar_level = 10
		else:
			GlobalState.bar_level += increase_amount
		get_child(GlobalState.bar_level).show()
	
	self.frame = GlobalState.bar_level
	if (prev_level != 11 and GlobalState.bar_level == 11):
		eleven.emit()
		self.material.set_shader_parameter("x_amplitude", 2.0)


func decrease_level(decrease_amount):
	if (GlobalState.bar_level == 11):
		self.material.set_shader_parameter("x_amplitude", 0.0)
	if (GlobalState.bar_level > 0):
		get_child(GlobalState.bar_level).hide()
		if (GlobalState.bar_level - decrease_amount <= 0):
			GlobalState.bar_level = 0
		else:
			GlobalState.bar_level -= decrease_amount
		get_child(GlobalState.bar_level).show()
	
	self.frame = GlobalState.bar_level


func set_level(lvl):
	if (lvl >= 0 and lvl <= 11):
		get_child(GlobalState.bar_level).hide()
		GlobalState.bar_level = lvl
		get_child(GlobalState.bar_level).show()
	if (GlobalState.bar_level == 11):
		if (setup_complete):
			eleven.emit()
		self.material.set_shader_parameter("x_amplitude", 2.0)
	else:
		self.material.set_shader_parameter("x_amplitude", 0.0)
	
	self.frame = GlobalState.bar_level
