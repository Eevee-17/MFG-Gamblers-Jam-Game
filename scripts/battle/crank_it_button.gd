extends Button


@export var icon_unpressed: Texture2D
@export var icon_pressed: Texture2D


func _on_button_down() -> void:
	self.icon = icon_pressed


func _on_button_up() -> void:
	self.icon = icon_unpressed
