extends MarginContainer

func exit():
	Gamemgr.save_options()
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
