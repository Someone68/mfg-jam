extends MarginContainer

func exit():
	$"../MarginContainer".show()
	queue_free()

func _on_select_menu_button_pressed(button: PanelButton) -> void:
	match button.name:
		"Fullscreen":
			if _is_fullscreened():
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				%SelectMenu/Fullscreen.text = "fullscreen: off"
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
				%SelectMenu/Fullscreen.text = "fullscreen: on"
		"Back":
			exit()

func _is_fullscreened() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
