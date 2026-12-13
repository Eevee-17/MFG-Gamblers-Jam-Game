extends Node2D


@export var CREDITS_TRANSITION_TIME: float = 0.2
@export var OPTIONS_TRANSITION_TIME: float = 0.2

var music
var popup_layer
var popup_background
var credits_scroll
var credits_scroll_bottom_y
var credits_scroll_top_y
var options_scroll
var options_scroll_bottom_y
var options_scroll_top_y


func _ready() -> void:
	music = get_node("Music")
	music.playing = true
	
	popup_layer = get_node("PopupLayer")
	popup_background = popup_layer.get_node("PopupBackground")
	
	popup_layer.show()
	
	credits_scroll = popup_layer.get_node("CreditsScroll")
	credits_scroll_bottom_y = credits_scroll.position.y
	credits_scroll_top_y = credits_scroll_bottom_y - credits_scroll.texture.get_height()
	
	options_scroll = popup_layer.get_node("OptionsScroll")
	options_scroll_bottom_y = options_scroll.position.y
	options_scroll_top_y = options_scroll_bottom_y - options_scroll.texture.get_height()
	
	move_credits_scroll(true, 0)
	move_options_scroll(true, 0)


func move_credits_scroll(to_top, time):
	var y_pos
	
	if (to_top):
		y_pos = credits_scroll_top_y
	else:
		y_pos = credits_scroll_bottom_y
	
	var boing_tween = create_tween()
	boing_tween.tween_property(credits_scroll, "position", Vector2(credits_scroll.position.x, y_pos), time)
	boing_tween.set_trans(Tween.TRANS_SPRING)
	
	fade_popup_layer(to_top, time)


func move_options_scroll(to_top, time):
	var y_pos
	
	if (to_top):
		y_pos = options_scroll_top_y
	else:
		y_pos = options_scroll_bottom_y
	
	var boing_tween = create_tween()
	boing_tween.tween_property(options_scroll, "position", Vector2(options_scroll.position.x, y_pos), time)
	boing_tween.set_trans(Tween.TRANS_SPRING)
	
	fade_popup_layer(to_top, time)


func fade_popup_layer(close, time):
	var background_alpha
	
	if (close):
		background_alpha = 0.0
	else:
		popup_layer.show()
		background_alpha = 1.0
	
	var fade_tween = create_tween()
	fade_tween.tween_property(popup_background, "modulate:a", background_alpha, time)
	fade_tween.set_trans(Tween.TRANS_SPRING)
	if (close):
		fade_tween.tween_callback(popup_layer.hide)


func _on_start_button_pressed() -> void:
	GlobalState.reset()
	GlobalState.next_level()


func _on_options_button_pressed() -> void:
	move_options_scroll(false, OPTIONS_TRANSITION_TIME)


func _on_credits_button_pressed() -> void:
	move_credits_scroll(false, CREDITS_TRANSITION_TIME)


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_credits_back_button_pressed() -> void:
	move_credits_scroll(true, CREDITS_TRANSITION_TIME)


func _on_options_back_button_pressed() -> void:
	options_scroll.closing()
	move_options_scroll(true, OPTIONS_TRANSITION_TIME)
