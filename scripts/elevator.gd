extends Area2D

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group(&"player") and visible:
		Gamemgr.go_to_level(Gamemgr.level - 1)
