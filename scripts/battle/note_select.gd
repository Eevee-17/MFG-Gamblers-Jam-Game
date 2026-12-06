extends Sprite2D

signal finish(success: float)

var TIME_BETWEEN_NOTES = 1.5
var FINGER_NOTES = "F3 G3 B4 A4 G3 F3 E3"

var note_success_tracker = 0.0


func enable():
	get_children().map(func(receiver): receiver.enable())


func disable():
	get_children().map(func(receiver): receiver.disable())


func run_fingers():
	note_success_tracker = 0.0
	
	var notes = FINGER_NOTES.split(" ")
	
	for note in notes:
		await get_tree().create_timer(TIME_BETWEEN_NOTES).timeout
		get_node(note + "/BattleNotes").spawn_note()
	
	# FIXME: wait for all notes to be played
	while (get_node(notes[-1] + "/BattleNotes").get_child_count() != 0):
		await get_tree().create_timer(0.2).timeout
	
	await get_tree().create_timer(0.5).timeout
	finish.emit(note_success_tracker / len(notes))


func successful_note():
	note_success_tracker += 1.0


func failed_note():
	note_success_tracker -= 0.5
