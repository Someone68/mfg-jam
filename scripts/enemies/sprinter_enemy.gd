extends Enemy

@export var fast_radius := 75
@export var fast_speed := 110

func _physics_process(_delta: float) -> void:
	var dist: int = $Hitbox.global_position.distance_to(player.get_node("Hitbox").global_position)
	if DebugLayer.get_debug(0) == "" or dist < int(DebugLayer.get_debug(0)):
		DebugLayer.write_debug(0, str(dist), DebugLayer.ResetType.PHYSICS)
		DebugLayer.write_debug(1, str(current_speed))
	if $Hitbox.global_position.distance_to(player.get_node("Hitbox").global_position) < fast_radius:
		current_speed = fast_speed
	else:
		current_speed = default_speed
	super(_delta)
