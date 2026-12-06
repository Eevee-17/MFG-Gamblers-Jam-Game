extends Button


var icon_unpressed
var icon_pressed


func _ready() -> void:
	icon_unpressed = self.icon
	icon_pressed = load("res://assets/ui/CA-action_button_pressed.png")


func _process(delta: float) -> void:
	pass


func _on_button_down() -> void:
	self.icon = icon_pressed


func _on_button_up() -> void:
	self.icon = icon_unpressed
