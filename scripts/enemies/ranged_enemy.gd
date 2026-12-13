class_name RangedEnemy extends Enemy

@export var bullet := preload("res://scenes/bullet.tscn")
@export var range_data: Array[Dictionary] = [
	{
		"speed": 25,
		"radius": 100,
		"dir": -1
	},
	{
		"speed": 0,
		"radius": 200,
		"dir": 0
	}
]
var collided := false

# override physics process
func _physics_process(_delta: float) -> void:
	if OS.is_debug_build():
		var dist: int = $Hitbox.global_position.distance_to(player.get_node("Hitbox").global_position)
		if DebugLayer.get_debug(0) == "" or dist < int(DebugLayer.get_debug(0)):
			DebugLayer.write_debug(0, str(dist), DebugLayer.ResetType.PHYSICS)
			DebugLayer.write_debug(1, str(current_speed), DebugLayer.ResetType.PHYSICS)
	
	if $Hitbox.overlaps_area(player.get_node("Hitbox")):
		damage_player(damage)
	
	collided = false
	current_speed = default_speed
	ray.target_position = ray.to_local(player.get_node("Hitbox/CollisionShape2D").global_position)
	collided = check_ray()
	if collided:
		nav.target_position = player.global_position
		_calc_speed()
		shoot()
	if nav.is_navigation_finished():
		return
	velocity = - (global_position - nav.get_next_path_position()).normalized() * current_speed
	if collided and current_speed < 0:
		var old_pos := global_position
		move_and_slide()
		ray.force_raycast_update()
		if not check_ray():
			global_position = old_pos
	else:
		move_and_slide()

func check_ray() -> bool:
	if ray.is_colliding():
		var hit := ray.get_collider()
		return hit != null and (hit == player or hit.get_parent() == player)
	return false

func _calc_speed() -> void:
	var current_radius := -1
	for dict in range_data:
		if (current_radius == -1 or dict.radius < current_radius) and $Hitbox.global_position.distance_to(player.get_node("Hitbox").global_position) < dict.radius:
			current_speed = dict.speed * dict.dir
			current_radius = dict.radius

func shoot() -> void:
	if $AttackCooldown.is_stopped():
		$AttackCooldown.start()
		var b = bullet.instantiate()
		b.global_position = global_position
		b.velocity = (ray.to_global(ray.target_position) - ray.global_position).normalized() * 900.0
		b.damage = damage
		b.wall_mask = 1 | 8
		get_tree().current_scene.add_child(b)
