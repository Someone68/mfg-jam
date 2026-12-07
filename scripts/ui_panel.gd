@tool
extends Label
class_name PanelButton

signal pressed

@export var no_tile_fit := false:
	set(value):
		no_tile_fit = value
		($Panel.get_theme_stylebox(&"panel") as StyleBoxTexture).axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE if no_tile_fit else StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT

func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		pressed.emit()
