extends Button


@export var icon_unpressed: Texture2D
@export var icon_hover: Texture2D
@export var icon_pressed: Texture2D

var is_button_down = false


func _on_button_down() -> void:
	is_button_down = true
	self.icon = icon_pressed


func _on_button_up() -> void:
	is_button_down = false
	self.icon = icon_unpressed


func _on_mouse_entered() -> void:
	if (!is_button_down):
		self.icon = icon_hover


func _on_mouse_exited() -> void:
	if (!is_button_down):
		self.icon = icon_unpressed
