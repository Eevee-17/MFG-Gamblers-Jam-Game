extends Node2D


@export var note_spawner_offset: float

var note
var note_script


func _ready() -> void:
	note = load("res://assets/ui/attack/PA-note.png")
	note_script = load("res://scripts/battle/battle_note.gd")


func _process(delta: float) -> void:
	pass


func spawn_note():
	var note_node = Sprite2D.new()
	note_node.position.x = note_spawner_offset
	note_node.texture = note
	note_node.set_script(note_script)
	add_child(note_node)
