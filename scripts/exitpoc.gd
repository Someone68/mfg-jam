extends Room

@onready var player: Area2D
@export var enemies: Array[Dictionary] = [{
	"scene": preload("res://scenes/enemies/melee_enemy.tscn"),
	"count": 2
}, {
	"scene": preload("res://scenes/enemies/sprinter_enemy.tscn"),
	"count": 1
}, {
	"scene": preload("res://scenes/enemies/ranged_enemy.tscn"),
	"count": 2 }]
@export var spawn_areas: Array[Vector2] =[
	Vector2(130, 110),
	Vector2(130, 80),
	Vector2(130, 50),
	Vector2(170, 50)
]

func _process(_delta: float) -> void:
	if !is_instance_valid(player):
		player = get_tree().get_first_node_in_group(&"player")
	if $WallsClosed.visible:
		if get_tree().get_node_count_in_group(&"ENENMEMEUEMUESIIES") == 0:
			$Elevator.show()

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area == player and not $WallsClosed.visible:
		$WallsClosed.show()
		$WallsClosed.collision_enabled = true
		spawn_enemies()

func spawn_enemies() -> void:
	var enemies_left := enemies.duplicate(true)
	var spawn_areas_left := spawn_areas.duplicate()
	while true:
		if enemies_left.is_empty() or spawn_areas_left.is_empty():
			return
		var type: Dictionary = enemies_left.pick_random()
		var _enemy := type.scene.instantiate() as Enemy
		_enemy.add_to_group(&"ENENMEMEUEMUESIIES")
		var _point: Vector2 = spawn_areas_left.pick_random()
		get_tree().current_scene.add_child(_enemy)
		_enemy.global_position = to_global(_point)
		
		type.count -= 1
		if type.count <= 0:
			enemies_left.erase(type)
		spawn_areas_left.erase(_point)
