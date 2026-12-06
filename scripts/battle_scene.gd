extends Node2D


enum State {
	SELECT_ACTION,
	SELECT_ATTACK,
	PLAYER_ATTACKING,
	ENEMY_ATTACKING,
}


var ELEVEN_FLASH_LENGTH = 0.5

var state
var action_station
var action_buttons


func change_state(s):
	state = s
	
	match state:
		State.SELECT_ACTION:
			action_buttons[0].text = "Attack"
			action_buttons[1].text = ""
			action_buttons[2].text = "Item"
			action_buttons[3].text = "Defend"
			action_buttons[4].text = ""
		State.SELECT_ATTACK:
			action_buttons[0].text = "FINGERS"
			action_buttons[1].text = "POWER CHORD"
			action_buttons[2].text = "VIBRATO"
			action_buttons[3].text = "SLIDE"
			action_buttons[4].text = "Back"
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	action_station = get_node("AttackStation/ActionStation")
	action_buttons = action_station.get_children()
	
	change_state(State.SELECT_ACTION)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# TODO: remove debug
	if (Input.is_action_just_pressed("ui_up")):
		get_node("Bar").increase_level()
	if (Input.is_action_just_pressed("ui_down")):
		get_node("Bar").decrease_level()


func _on_bar_eleven() -> void:
	var flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	get_node("CanvasLayer").add_child(flash)
	
	var flash_tween = create_tween()
	flash_tween.tween_property(flash, "modulate:a", 0.0, ELEVEN_FLASH_LENGTH)
	flash_tween.set_trans(Tween.TRANS_SINE)
	flash_tween.set_ease(Tween.EASE_OUT)
	flash_tween.tween_callback(flash.queue_free)


func _on_battle_action_button_1_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			change_state(State.SELECT_ATTACK)
		State.SELECT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass


func _on_battle_action_button_2_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			pass
		State.SELECT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass


func _on_battle_action_button_3_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			pass
		State.SELECT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass


func _on_battle_action_button_4_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			pass
		State.SELECT_ATTACK:
			pass
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass


func _on_battle_action_button_5_pressed() -> void:
	match state:
		State.SELECT_ACTION:
			pass
		State.SELECT_ATTACK:
			change_state(State.SELECT_ACTION)
		State.PLAYER_ATTACKING:
			pass
		State.ENEMY_ATTACKING:
			pass
