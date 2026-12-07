extends Node2D
@onready var gun: AnimatedSprite2D = $GunSprite

@export var bullet_speed := 300.0
var aim_dir := Vector2.RIGHT
var aiming_left := false
const STEPS = 16

const GRIP := Vector2(7, 14)
const MUZZLE_PX := [
	Vector2(17, 11),   # 0°
	Vector2(15, 7),   # 22.5°
	Vector2(12, 4),   # 45°
	Vector2(8, 3),   # 67.5°
	Vector2(4, 3),   # 90°
]


func _ready():
	gun.animation = "aim"
	gun.centered = false
	gun.offset = -GRIP
	gun.position = Vector2.ZERO
	gun.stop()

func _process(_delta):
	var to_mouse = get_global_mouse_position() - global_position
	if to_mouse != Vector2.ZERO:
		aim_dir = to_mouse.normalized()
	
	var a = -aim_dir.angle()
	
	# trig to aim left :sob:
	aiming_left = abs(a) > PI / 2
	if aiming_left:
		a = PI - a if a > 0 else -PI - a
	var k = int(round(a / (TAU / STEPS)))
	
	scale.x = -1 if aiming_left else 1
	if k >= 0:
		gun.frame = k
		gun.rotation = 0
	else:
		gun.frame = 4 + k
		gun.rotation = PI / 2
		z_index = -1 if k > 0 else 0
	
	$GunSprite/Muzzle.position = MUZZLE_PX[gun.frame] - GRIP + Vector2(0.5, 0.5)

	
