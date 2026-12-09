extends MarginContainer

const CONFIG_PATH := "user://options.cfg"

func exit():
	save_options()
	$"../MarginContainer".show()
	queue_free()

func _process(_delta: float) -> void:
	if _is_fullscreened():
		%SelectMenu/Fullscreen.text = "fullscreen: on"
	else:
		%SelectMenu/Fullscreen.text = "fullscreen: off"

func _on_select_menu_button_pressed(button: PanelButton) -> void:
	match button.name:
		"Fullscreen":
			if _is_fullscreened():
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		"Back":
			exit()

func _is_fullscreened() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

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
		push_error("ConfigFile load options from ", CONFIG_PATH, " failed wth error code ", str(result))
		return
	
	DisplayServer.window_set_mode(cfg.get_value("Options", "fullscreen", false))
