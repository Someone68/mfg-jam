extends MarginContainer

func exit():
	$"../MarginContainer".show()
	queue_free()

func _on_select_menu_button_pressed(button: PanelButton) -> void:
	match button.name:
		"Fullscreen":
			pass
		"Back":
			exit()
