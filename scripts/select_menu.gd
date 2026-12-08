extends BoxContainer
class_name SelectMenu

signal button_pressed(button: PanelButton)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if owner.has_method(&"exit"):
			owner.exit()

func _ready() -> void:
	for child in get_children():
		if child is PanelButton:
			child.pressed.connect(button_pressed.emit.bind(child))
