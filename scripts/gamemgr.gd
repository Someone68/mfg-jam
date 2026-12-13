extends Node

var level := 111

func _ready() -> void:
	load_options()

func start() -> void:
	go_to_level(level)

func go_to_level(next_level: int) -> void:
	level = next_level
	get_tree().change_scene_to_file.call_deferred("res://scenes/level.tscn")


# config saving stuff
const CONFIG_PATH := "user://options.cfg"

func save_options() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("Options", "fullscreen", _is_fullscreened())
	var result := cfg.save(CONFIG_PATH)
	if result != OK:
		push_error("ConfigFile save options to ", CONFIG_PATH, " failed with error code ",  str(result))

func load_options() -> void:
	var cfg := ConfigFile.new()
	var result := cfg.load(CONFIG_PATH)
	if result != OK:
		if result != Error.ERR_FILE_NOT_FOUND:
			push_error("ConfigFile load options from ", CONFIG_PATH, " failed wth error code ", str(result))
		return
	
	if cfg.get_value("Options", "fullscreen", false) == true:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _is_fullscreened() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
