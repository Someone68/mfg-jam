extends Label
class_name PanelButton

signal pressed

func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		pressed.emit()
