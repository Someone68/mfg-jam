extends Control


func _on_select_menu_button_pressed(button: PanelButton) -> void:
	match button.name:
		"Start":
			Gamemgr.start()
