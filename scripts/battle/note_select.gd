extends Sprite2D

signal finish(attack_damage: float, success: float)

var TIME_BETWEEN_NOTES = 0.8
var FAIL_MULTIPLIER = 0.4
var ATTACK_NOTES = {
	"fingers": "E3 B4 E3 B4 G3", #"F3 G3 B4 A4 G3 F3 E3",
}
var ATTACK_NOTE_DAMAGE_RANGES = {
	"fingers": [7, 12],
}

var current_running = null
var attack_damage = 0.0
var track_success = 0.0


func enable():
	get_children().map(func(receiver): receiver.enable())


func disable():
	get_children().map(func(receiver): receiver.disable())


func run_fingers():
	current_running = "fingers"
	attack_damage = 0.0
	track_success = 0.0
	
	var notes = ATTACK_NOTES.get(current_running).split(" ")
	
	for note in notes:
		await get_tree().create_timer(TIME_BETWEEN_NOTES).timeout
		get_node(note + "/BattleNotes").spawn_note()
	
	# FIXME: wait for all notes to be played
	while (get_node(notes[-1] + "/BattleNotes").get_child_count() != 0):
		await get_tree().create_timer(0.2).timeout
	
	await get_tree().create_timer(0.5).timeout
	finish.emit(attack_damage, track_success / len(notes)) # raw success
	#finish.emit(note_success_tracker / len(notes)) # percentage of success
	current_running = null


func successful_note():
	if (current_running):
		attack_damage += randf_range(ATTACK_NOTE_DAMAGE_RANGES.get(current_running)[0],
										ATTACK_NOTE_DAMAGE_RANGES.get(current_running)[1])
		track_success += 1


func failed_note():
	if (current_running):
		attack_damage -= FAIL_MULTIPLIER * randf_range(ATTACK_NOTE_DAMAGE_RANGES.get(current_running)[0],
														ATTACK_NOTE_DAMAGE_RANGES.get(current_running)[1])
		track_success -= FAIL_MULTIPLIER
