extends CanvasLayer

func write_debug(id: int, string: String) -> void:
	if !OS.is_debug_build():
		return
	if $VBoxContainer.get_node_or_null(str(id)) is Label:
		$VBoxContainer.get_node_or_null(str(id)).text = string
		return
	var label := Label.new()
	label.name = str(id)
	label.text = string
	$VBoxContainer.add_child(label)
