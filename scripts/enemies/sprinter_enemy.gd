extends Enemy

@export var speed_data: Array[Dictionary] = [
	{
		"speed": 110,
		"radius": 75
	},
	{
		"speed": 75,
		"radius": 100
	}
]

func _physics_process(_delta: float) -> void:
	current_speed = default_speed
	for dict in speed_data:
		if dict["speed"] > current_speed and $Hitbox.global_position.distance_to(player.get_node(^"Hitbox").global_position) < dict["radius"]:
			current_speed = dict["speed"]
	super(_delta)
