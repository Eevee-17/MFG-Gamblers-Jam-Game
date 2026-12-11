extends Node2D


@export var crank_ding_sound: AudioStream
@export var CRANK_BAR_MOVE_TIME: float = 0.4
@export var CRANK_BAR_DOWN_TIME: float = 0.2
@export var SPIN_COUNT_RANGE: Array[int] = [10, 20]
@export var SPIN_TEXT_TIME: float = 0.1
@export var CRANK_TEXT_OFFSET: float = 40.0

var crank
var crank_button
var crank_texts
var crank_text_bottom
var count_scrolls = 0
var scroll_num = 0


func _ready() -> void:
	crank = get_node("Crank")
	crank_button = crank.get_node("CrankButton")
	crank_button.disabled = false
	
	crank_texts = get_node("CrankActions").get_children()
	crank_text_bottom = crank_texts[-1].position.y + CRANK_TEXT_OFFSET


func enable():
	crank_button.disabled = false


func scroll_text():
	var scroll_tween = create_tween().set_parallel(true)
	scroll_tween.set_trans(Tween.TRANS_LINEAR)
	scroll_tween.set_ease(Tween.EASE_OUT)
	for crank_text in crank_texts:
		scroll_tween.tween_property(crank_text, "position", Vector2(0.0, crank_text.position.y + CRANK_TEXT_OFFSET), SPIN_TEXT_TIME)
	scroll_tween.chain().tween_callback(func():
		var ding = AudioStreamPlayer.new()
		ding.stream = crank_ding_sound
		add_child(ding)
		ding.play()
		ding.finished.connect(ding.queue_free)
		
		for crank_text in crank_texts:
			if (crank_text.position.y >= CRANK_TEXT_OFFSET * (len(crank_texts))):
				crank_text.position.y = 0.0
		
		count_scrolls += 1
		if (count_scrolls < scroll_num):
			scroll_text()
		else:
			var selected_text = null
			for crank_text in crank_texts:
				if (crank_text.position.y >= CRANK_TEXT_OFFSET * 2):
					selected_text = crank_text
			#battle_scene.crank_selected(crank_text)
	)


func _on_crank_button_pressed() -> void:
	crank_button.disabled = true
	
	var rot_down_tween = create_tween()
	rot_down_tween.set_trans(Tween.TRANS_SPRING)
	rot_down_tween.set_ease(Tween.EASE_IN)
	rot_down_tween.tween_property(crank, "rotation", -0.5 * PI, CRANK_BAR_MOVE_TIME)
	rot_down_tween.tween_callback(func():
		count_scrolls = 0
		scroll_num = randi_range(SPIN_COUNT_RANGE[0], SPIN_COUNT_RANGE[1])
		scroll_text()
		await get_tree().create_timer(CRANK_BAR_DOWN_TIME).timeout
		
		var rot_up_tween = create_tween()
		rot_up_tween.set_trans(Tween.TRANS_SINE)
		rot_up_tween.set_ease(Tween.EASE_IN_OUT)
		rot_up_tween.tween_property(crank, "rotation", 0.0, CRANK_BAR_MOVE_TIME)
	)
