extends Node2D


@export var CREDITS_TRANSITION_TIME = 0.2

var music
var credits_layer
var credits_background
var credits_scroll
var credits_scroll_bottom_y
var credits_scroll_top_y


func _ready() -> void:
	music = get_node("Music")
	music.playing = true
	
	credits_layer = get_node("CreditsLayer")
	credits_background = credits_layer.get_node("CreditsBackground")
	credits_scroll = credits_layer.get_node("CreditsScroll")
	credits_scroll_bottom_y = credits_scroll.position.y
	credits_scroll_top_y = credits_scroll_bottom_y - credits_scroll.texture.get_height()
	
	move_scroll(true, 0)


func move_scroll(to_top, time):
	var y_pos
	var background_alpha
	
	if (to_top):
		y_pos = credits_scroll_top_y
		background_alpha = 0.0
	else:
		credits_layer.show()
		y_pos = credits_scroll_bottom_y
		background_alpha = 1.0
	
	var boing_tween = create_tween()
	boing_tween.tween_property(credits_scroll, "position", Vector2(credits_scroll.position.x, y_pos), time)
	boing_tween.set_trans(Tween.TRANS_SPRING)
	
	var fade_tween = create_tween()
	fade_tween.tween_property(credits_background, "modulate:a", background_alpha, time)
	fade_tween.set_trans(Tween.TRANS_SPRING)
	if (to_top):
		fade_tween.tween_callback(credits_layer.hide)


func _on_start_button_pressed() -> void:
	pass


func _on_options_button_pressed() -> void:
	pass


func _on_credits_button_pressed() -> void:
	move_scroll(false, CREDITS_TRANSITION_TIME)
	#get_tree().change_scene_to_file("res://scenes/credits_page.tscn")


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_credits_back_button_pressed() -> void:
	move_scroll(true, CREDITS_TRANSITION_TIME)
