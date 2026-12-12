@tool
extends Label
class_name PanelButton

signal pressed

enum AxisStretchMode {
	STRETCH = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH,
	TILE = StyleBoxTexture.AXIS_STRETCH_MODE_TILE,
	TILE_FIT = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
}

@export var horizontal_axis_stretch: AxisStretchMode = AxisStretchMode.TILE_FIT:
	set(value):
		horizontal_axis_stretch = value
		($Panel.get_theme_stylebox(&"panel") as StyleBoxTexture).axis_stretch_horizontal = horizontal_axis_stretch as StyleBoxTexture.AxisStretchMode
@export var vertical_axis_stretch: AxisStretchMode = AxisStretchMode.TILE_FIT:
	set(value):
		vertical_axis_stretch = value
		($Panel.get_theme_stylebox(&"panel") as StyleBoxTexture).axis_stretch_vertical = vertical_axis_stretch as StyleBoxTexture.AxisStretchMode
@export var vertical_margin: int = 0:
	set(value):
		vertical_margin = max(value, 0)
		if is_inside_tree():
			_update_margin()

func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		_update_margin()

func _update_margin() -> void:
	$".".custom_minimum_size.y = $".".get_minimum_size().y + vertical_margin if vertical_margin > 0 else 0

func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		pressed.emit()
