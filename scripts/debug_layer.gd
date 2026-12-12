extends CanvasLayer

enum ResetType { NONE, PROCESS, PHYSICS }

func write_debug(id: int, string: String, reset_type: ResetType = ResetType.NONE) -> void:
	if !OS.is_debug_build():
		return
	var label: Label
	if $VBoxContainer.get_node_or_null(str(id)) is Label:
		label = $VBoxContainer.get_node_or_null(str(id))
		label.text = string
	else:
		label = Label.new()
		label.name = str(id)
		label.text = string
		$VBoxContainer.add_child(label)
	if reset_type == ResetType.PHYSICS:
		await get_tree().physics_frame
		label.text = ""
	elif reset_type == ResetType.PROCESS:
		await get_tree().process_frame
		label.text = ""

func get_debug(id: int) -> String:
	if !OS.is_debug_build():
		return ""
	if $VBoxContainer.get_node_or_null(str(id)) is Label:
		return $VBoxContainer.get_node_or_null(str(id)).text
	return ""
