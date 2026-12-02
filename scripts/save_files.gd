extends Node

const SAVE_FILE = "user://save_file.json"

var memory: Dictionary = {}

func _ready():
	_load_file()

func set_memory(key: String, thing: Dictionary):
	memory[key] = thing
	_save_file()

func get_memory(key: String) -> Dictionary:
	if not memory.has(key):
		return {}
	return memory[key]

func _save_file():
	var file = FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	var stringified = JSON.stringify(memory)
	file.store_string(stringified)
	file.close()

func _load_file():
	if not FileAccess.file_exists(SAVE_FILE):
		return
	var stringified = FileAccess.get_file_as_string(SAVE_FILE)
	memory = JSON.parse_string(stringified)
