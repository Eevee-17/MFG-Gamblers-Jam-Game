extends Sprite2D

signal finish(attack_damage: float, success: float)

var FAIL_MULTIPLIER = 0.4

var TIME_BETWEEN_NOTES = {
	"pluck": 1.0,
	"power_chord": 1.5,
}
var ATTACK_NOTESETS = {
	"pluck": ["E3 B4 E3 B4 G3",
				"F4 G3 G3 B4 E3",
				"D4 E3 B4 E3 G3"], # includes letter keys: "F3 G3 B4 A4 G3 F3 E3",
	"power_chord": ["E3-G3-B4 G3-B4-F4 G3-B4-D4",
					"G3-B4-F4 E3-G3-D4 E3-G3-B4"], # includes letter keys: "F3-A4-D4 E3-G3-B4 F3-G3-C4 E3-G3-C4"
}
var ATTACK_NOTE_DAMAGE_RANGES = {
	"pluck": [7, 12],
	"power_chord": [4, 9],
}

var current_running = null
var attack_damage = 0.0
var track_success = 0.0


func enable():
	get_children().map(func(receiver): receiver.enable())


func disable():
	get_children().map(func(receiver): receiver.disable())


func run_pluck():
	current_running = "pluck"
	attack_damage = 0.0
	track_success = 0.0
	
	play_notes()


func run_power_chord():
	current_running = "power_chord"
	attack_damage = 0.0
	track_success = 0.0
	
	play_notes()



func play_notes():
	var notesets = ATTACK_NOTESETS.get(current_running)
	var noteset = notesets[randi_range(0, len(notesets) - 1)]
	var notes = noteset.split(" ")
	var chords = Array(notes).map(func(chord_notes): return chord_notes.split("-"))
	var total_notes = 0
	
	for chord in chords:
		await get_tree().create_timer(TIME_BETWEEN_NOTES.get(current_running)).timeout
		for note in chord:
			get_node(note + "/BattleNotes").spawn_note()
			total_notes += 1

	while (get_node(chords[-1][-1] + "/BattleNotes").get_child_count() != 0): # FIXME: check all chord notes
		await get_tree().create_timer(0.2).timeout
	
	await get_tree().create_timer(0.5).timeout
	
	finish.emit(max(attack_damage, 0.0), float(track_success) / total_notes)
	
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
