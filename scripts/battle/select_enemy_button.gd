extends Button


@export var icon_unselected_unpressed: AnimatedTexture
@export var icon_unselected_hover: AnimatedTexture
@export var icon_unselected_pressed: AnimatedTexture
@export var icon_selected_unpressed: AnimatedTexture
@export var icon_selected_hover: AnimatedTexture
@export var icon_selected_pressed: AnimatedTexture

@export var UNSELECTED_TEXT = "Select Enemy"
@export var SELECTED_TEXT = "Enemy Selected"

var is_button_down = false
var selected = false
var flame


func _ready() -> void:
	flame = get_parent().get_node("SelectButtonFlame")
	flame.hide()


func is_selected():
	return selected


func reset_selected():
	selected = false
	self.text = UNSELECTED_TEXT
	_on_mouse_exited()


func force_selected():
	selected = true
	self.text = SELECTED_TEXT


func _on_button_down() -> void:
	is_button_down = true
	if (is_selected()):
		self.icon = icon_selected_pressed
	else:
		self.icon = icon_unselected_pressed


func _on_button_up() -> void:
	is_button_down = false
	if (is_selected()):
		self.icon = icon_selected_unpressed
	else:
		self.icon = icon_unselected_unpressed


func _on_mouse_entered() -> void:
	if (!is_button_down):
		if (is_selected()):
			self.icon = icon_selected_hover
		else:
			self.icon = icon_unselected_hover


func _on_mouse_exited() -> void:
	if (!is_button_down):
		if (is_selected()):
			self.icon = icon_selected_unpressed
		else:
			self.icon = icon_unselected_unpressed



func _on_pressed() -> void:
	selected = !selected
	if (is_selected()):
		self.text = SELECTED_TEXT
		flame.show()
	else:
		self.text = UNSELECTED_TEXT
		flame.hide()
