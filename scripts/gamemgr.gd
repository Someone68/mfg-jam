extends Node

var level := 111

func start() -> void:
	go_to_level(level)

func go_to_level(next_level: int) -> void:
	level = next_level
	var path := "res://scenes/levels/level" + str(level) + ".tscn"
	if FileAccess.file_exists(path):
		get_tree().change_scene_to_file(path)
	elif FileAccess.file_exists("res://scenes/main.tscn"):
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		push_warning("No level found at '" + path + "', using 'res://scenes/main.tscn'")
	else:
		assert(false, "No level found at '" + path + "' and 'res://scenes/main.tscn' not found")
