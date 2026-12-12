extends Control

@export var options_menu: PackedScene

func exit():
	get_tree().paused = false
	$"../../Player".just_exited = true
	queue_free()
	get_parent().queue_free()

func _on_select_menu_button_pressed(button: PanelButton) -> void:
	match button.name:
		"BackToGame":
			exit()
		"Options":
			add_child(options_menu.instantiate())
			$MarginContainer.hide()
		"QuitToTitle":
			get_tree().paused = false
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _is_fullscreened() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
