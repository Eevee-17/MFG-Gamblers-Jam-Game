extends Button


var icon_unpressed
var icon_pressed


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	icon_unpressed = self.icon
	icon_pressed = ImageTexture.create_from_image(Image.load_from_file("res://assets/ui/CA-action_button_pressed.png"))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_down() -> void:
	self.icon = icon_pressed


func _on_button_up() -> void:
	self.icon = icon_unpressed
