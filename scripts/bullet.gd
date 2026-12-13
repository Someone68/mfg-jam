class_name Bullet extends Area2D

var damage: int
var lifetime := 4.0
var velocity := Vector2.ZERO
var traveled := 0.0
@export var tracer_length := 20.0
@export var player : Player
@export_flags_2d_physics var wall_mask := 1 | 4
var stopped := false
var origin = null
@export var height := 0.0
var origin_height := 0.0
const WALL_LAYER := 1

func _physics_process(delta: float):
	lifetime -= delta
	if lifetime <= 0:
		queue_free()
		return

	if not stopped:
		var step := velocity * delta
		var hit := {}
		if origin != null:
			if origin.distance_to(global_position) > 0.5:
				hit = cast(origin, global_position, origin_height, height)
			origin = null
		if hit.is_empty():
			hit = cast(global_position, global_position + step)
		if hit:
			step = hit.position - global_position
			stopped = true
			hit_target(hit.collider)
		global_position += step
		traveled += step.length()
		MusicManager.play_sfx(preload("res://sounds/sfx/pistol-reload.mp3"))
	else:
		tracer_length -= velocity.length() * delta
		if tracer_length <= 0:
			queue_free()
			return
	
	queue_redraw()

func cast(from: Vector2, to: Vector2, from_height := height, to_height := height) -> Dictionary:
	var space := get_world_2d().direct_space_state
	var best_hit := {}
	if wall_mask & WALL_LAYER:
		var ground_from := from + Vector2(0, from_height)
		var ground_to := to + Vector2(0, to_height)
		var query := PhysicsRayQueryParameters2D.create(ground_from, ground_to, WALL_LAYER)
		query.hit_from_inside = true
		var hit := space.intersect_ray(query)
		if hit:
			var t: float = ground_from.distance_to(hit.position) / maxf(ground_from.distance_to(ground_to), 0.0001)
			hit.position = from.lerp(to, t)
			best_hit = hit
	if wall_mask & ~WALL_LAYER:
		var query := PhysicsRayQueryParameters2D.create(from, to, wall_mask & ~WALL_LAYER)
		query.exclude = [get_rid()]
		query.collide_with_areas = true
		query.hit_from_inside = true
		var hit := space.intersect_ray(query)
		if hit and (best_hit.is_empty() or from.distance_squared_to(hit.position) < from.distance_squared_to(best_hit.position)):
			best_hit = hit
	return best_hit

func hit_target(collider: Object) -> void:
	var target: Node2D = collider.get_parent() if collider is Node else null
	if player and target is Enemy: for r in player.runes: r.on_bullet_hit(player, self, target)
	if target != null and target.has_method(&"take_damage"):
		var ctx = DamageContext.new()
		ctx.amount = damage
		ctx.source = player
		ctx.shield_broken = false
		target.take_damage(ctx)

func _draw():
	draw_tracer(global_position, velocity, tracer_length, traveled)

var color := Color("#FFF")
var faded := Color("#FFF", 0)

func draw_tracer(pos: Vector2, dir: Vector2, length: float, traveled1: float):
	var leng = min(length, traveled1)
	var head = pos.round()
	var tail = head - (dir.normalized() * leng).round()
	var pts = bresenham(head, tail)
	for i in pts.size():
		var t = float(i) / max(pts.size() - 1, 1)
		draw_rect(Rect2(to_local(pts[i]), Vector2.ONE), color.lerp(faded, t))

func bresenham(a: Vector2, b: Vector2) -> Array:
	var pts = []
	var x0 = int(a.x); var y0 = int(a.y)
	var x1 = int(b.x); var y1 = int(b.y)
	var dx = abs(x1 - x0); var dy = -abs(y1 - y0)
	var sx = 1 if x0 < x1 else -1
	var sy = 1 if y0 < y1 else -1
	var err = dx + dy
	while true:
		pts.append(Vector2(x0, y0))
		if x0 == x1 and y0 == y1: break
		var e2 = 2 * err
		if e2 >= dy: err += dy; x0 += sx
		if e2 <= dx: err += dx; y0 += sy
	return pts
