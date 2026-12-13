extends Control

@export var options_menu: PackedScene

func _on_select_menu_button_pressed(button: PanelButton) -> void:
	match button.name:
		"Play Again":
			Gamemgr.start()
		"Options":
			add_child(options_menu.instantiate())
			$MarginContainer.hide()
		"Main Menu":
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _ready():
	MusicManager.change_music(preload("res://sounds/MFG_GJ2-final-v2.mp3"))
	for b in $MarginContainer/VBoxContainer/VBoxContainer.get_children():
		b.pressed.connect(_on_select_menu_button_pressed.bind(b))
