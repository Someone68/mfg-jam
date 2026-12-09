extends Control

@export var options_menu: PackedScene

func _on_select_menu_button_pressed(button: PanelButton) -> void:
	match button.name:
		"Start":
			Gamemgr.start()
		"Options":
			add_child(options_menu.instantiate())
			$MarginContainer.hide()
		"Quit":
			get_tree().quit()
