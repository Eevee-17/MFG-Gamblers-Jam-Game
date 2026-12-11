extends Node2D


var FADE_TIME = 0.2
var EXIT_FADE_TIME = 0.5
var WAIT_BEFORE_CUTSCENE = 0.0
var TIME_BEFORE_HINT = 10.0

var cutscene_frame = 0
var cutscene_text_in_frame = 0
var cutscene_text
var cutscene_art
var click_hint
var time_since_last_click
var disable_click = false

var CUTSCENE_TEXT = [
	[ # start
		[
			"For eternity, there have been tales told about a magical treasure in the vast wilds of Rifforia.",
		],
		[
			"The Legendary Shredder: the guitar that could make you a rockstar within seconds of playing.",
			"Shiny and truly magical, passing limits that no guitar could ever achieve.",
		],
		[
			"In a little village nearby, there is a young wisp, Cithara, an enthusiastic musician, always wanting to venture into the wild world.",
			"Despite having abandoned the love for guitar long ago, Cithara picks the old thing back up - destined to rediscover the love for music and become a rockstar.",
		],
		[
			"And so, Cithara took the guitar and ventured out into the wild, determined to claim that sacred treasure.",
		],
	],
	[ # fake end
		[
			"Cithara did it; the treasure had been revealed!",
			"Running to the treasure, the shiny, most golden guitar ever laid eyes upon...",
		],
		[
			"Cithara reaches out, eyes glistening as...",
		],
	],
	[ # end
		[
			"And so, what remained were the bits and pieces scattered into the wind. The legendary shredder was nothing but a ruse.",
			"The treasure seemed too good to be true; the tale had been faulty.",
		],
		[
			"Cithara takes a look at the guitar in hand, and there, a faint glow starts to appear!",
			"The magic, the true magic, was in the guitar all along; it just needed to be shown light through love and determination.",
		],
		[
			"Cithara Silverrock, for glory and rock!",
		],
	],
]


func _ready() -> void:
	cutscene_text = get_node("CutsceneText")
	cutscene_art = get_node("CutsceneArt")
	click_hint = get_node("ClickHint")
	click_hint.modulate.a = 0.0
	
	time_since_last_click = 0
	
	# reset cutscene
	cutscene_text.text = ""
	cutscene_art.modulate.a = 0.0
	var fade_in_tween = create_tween()
	fade_in_tween.set_trans(Tween.TRANS_SINE)
	fade_in_tween.set_ease(Tween.EASE_OUT)
	fade_in_tween.tween_property(cutscene_art, "modulate:a", 1.0, FADE_TIME)
	
	await get_tree().create_timer(WAIT_BEFORE_CUTSCENE).timeout
	
	display_scene()


func _process(delta: float) -> void:
	time_since_last_click += delta
	
	if (Input.is_action_just_pressed("LeftClick") and !disable_click):
		next_frame()
		time_since_last_click = 0
		
		var fade_out_tween = create_tween()
		fade_out_tween.set_trans(Tween.TRANS_SINE)
		fade_out_tween.set_ease(Tween.EASE_OUT)
		fade_out_tween.tween_property(click_hint, "modulate:a", 0.0, FADE_TIME)
	
	if (time_since_last_click > TIME_BEFORE_HINT and click_hint.modulate.a == 0.0):
		var fade_in_tween = create_tween()
		fade_in_tween.set_trans(Tween.TRANS_SINE)
		fade_in_tween.set_ease(Tween.EASE_OUT)
		fade_in_tween.tween_property(click_hint, "modulate:a", 1.0, FADE_TIME)


func display_scene():
	disable_click = true
	cutscene_art.animation = str(GlobalState.cutscene_num)
	
	var fade_out_tween = create_tween()
	fade_out_tween.set_trans(Tween.TRANS_SINE)
	fade_out_tween.set_ease(Tween.EASE_OUT)
	fade_out_tween.tween_property(cutscene_text, "modulate:a", 0.0, FADE_TIME)
	fade_out_tween.tween_callback(func():
		cutscene_text.text = CUTSCENE_TEXT[GlobalState.cutscene_num][cutscene_frame][cutscene_text_in_frame]
		
		var fade_in_tween = create_tween()
		fade_in_tween.set_trans(Tween.TRANS_SINE)
		fade_in_tween.set_ease(Tween.EASE_OUT)
		fade_in_tween.tween_property(cutscene_text, "modulate:a", 1.0, FADE_TIME)
		
		disable_click = false
	)
	
	if (cutscene_art.frame != cutscene_frame):
		fade_out_tween = create_tween()
		fade_out_tween.set_trans(Tween.TRANS_SINE)
		fade_out_tween.set_ease(Tween.EASE_OUT)
		fade_out_tween.tween_property(cutscene_art, "modulate:a", 0.0, FADE_TIME)
		fade_out_tween.tween_callback(func():
			cutscene_art.frame = cutscene_frame
			
			var fade_in_tween = create_tween()
			fade_in_tween.set_trans(Tween.TRANS_SINE)
			fade_in_tween.set_ease(Tween.EASE_OUT)
			fade_in_tween.tween_property(cutscene_art, "modulate:a", 1.0, FADE_TIME)
		)


func next_frame():
	cutscene_text_in_frame += 1
	if (cutscene_text_in_frame >= len(CUTSCENE_TEXT[GlobalState.cutscene_num][cutscene_frame])):
		cutscene_text_in_frame = 0
		cutscene_frame += 1
	if (cutscene_frame >= len(CUTSCENE_TEXT[GlobalState.cutscene_num])):
		cutscene_frame = 0
		end_cutscene()
	else:
		display_scene()


func end_cutscene():
	disable_click = true
	
	GlobalState.cutscene_num += 1
	cutscene_text_in_frame = 0
	cutscene_frame = 0
	
	var fade_out_tween = create_tween().set_parallel(true)
	fade_out_tween.set_trans(Tween.TRANS_SINE)
	fade_out_tween.set_ease(Tween.EASE_OUT)
	fade_out_tween.tween_property(cutscene_text, "modulate:a", 0.0, EXIT_FADE_TIME)
	fade_out_tween.tween_property(cutscene_art, "modulate:a", 0.0, EXIT_FADE_TIME)
	fade_out_tween.chain().tween_callback(func():
		disable_click = false
		get_tree().change_scene_to_file(GlobalState.CUTSCENE_EXIT_SCENE_PATHS[GlobalState.cutscene_num - 1])
	)
