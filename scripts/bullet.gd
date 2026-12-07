extends Area2D

var lifetime := 4.0
var velocity := Vector2.ZERO
var traveled := 0
@export var tracer_length := 20

func _physics_process(delta):
	var step = velocity * delta
	global_position += step
	traveled += step.length()
	lifetime -= delta
	if lifetime <= 0:
		queue_free()
	queue_redraw()

func _draw():
	draw_tracer(global_position, velocity, tracer_length, traveled)

var color := Color("#FFF")
var faded := Color("#FFF", 0)

func draw_tracer(pos: Vector2, dir: Vector2, length: float, traveled: float):
	var leng = min(length, traveled)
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
