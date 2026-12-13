class_name Gun
extends Node2D
@onready var gun: AnimatedSprite2D = $GunSprite
@export var gun_name : String
@export var bullet : PackedScene
@export var bullet_spd := 900.0
@export var fire_delay := 0.15
var fire_delay_derived := -1.0
@export var semi_auto := true 
@export var magazine_size := 12
@export var reload_time := 1.5
var reload_time_derived := -1.0
@export var reload_amount := -1
@export var reload_interruptable := false
@export var damage := 50
@export var hold_radius := 4.0
@export var shoulder := Vector2(-1, -9)
@export var two_handed := false
@export var pullout_time := 0.5
@export var player : Player
var reloading := false:
	set(value):
		if value == reloading: return
		reloading = value
		if reloading: reload_started.emit()
var ammo := 0
var aim_dir := Vector2.RIGHT
var aiming_left := false
var firing_timer := 0.0
var reload_timer := 0.0
var pullout_timer := 0.0
const STEPS = 16

signal reload_started

@export var GRIP := Vector2(11, 19)
@export var MUZZLE_PX : Array[Vector2] = [
	Vector2(23, 14),   # 0°
	Vector2(20, 10),   # 22.5°
	Vector2(16, 6),   # 45°
	Vector2(11, 5),   # 67.5°
	Vector2(6, 6),   # 90°
]

func _start_reload_rune() -> void:
	for r in player.runes: r.on_reload_start(player)
func _end_reload_rune() -> void:
	for r in player.runes: r.on_reload_end(player)

func _ready():
	if get_node_or_null("../") != null: player = get_node_or_null("../")
	else: push_error("no player found; will crash on shoot!")
	reload_started.connect(_start_reload_rune)
	ammo = magazine_size
	if reload_amount == -1: reload_amount = magazine_size
	gun.animation = "aim"
	gun.centered = false
	gun.offset = -GRIP
	gun.position = Vector2.ZERO
	gun.stop()

func _process(delta: float) -> void:
	fire_delay_derived = Util.apply_mods(fire_delay, Util.get_mods(player.runes, "firerate_modifier"))
	reload_time_derived = reload_time + Util.get_mods_sum(player.runes, &"reload_time_add")
	firing_timer = max(0, firing_timer - delta)
	reload_timer = max(0, reload_timer - delta)
	pullout_timer = max(0, pullout_timer - delta)
	if reload_timer == 0 and reloading: on_reload_finish()
	var origin = get_parent().global_position + shoulder
	var to_mouse = get_global_mouse_position() - origin
	if to_mouse != Vector2.ZERO:
		aim_dir = to_mouse.normalized()
	
	var a = -aim_dir.angle()
	
	# trig to aim left :sob:
	aiming_left = abs(a) > PI / 2
	if aiming_left:
		a = PI - a if a > 0 else -PI - a
	var k = int(round(a / (TAU / STEPS)))
	
	scale.x = -1 if aiming_left else 1
	var snapped_dir = Vector2.from_angle(snappedf(aim_dir.angle(), TAU / STEPS))
	position = (shoulder + snapped_dir * hold_radius).round()
	if k >= 0:
		gun.frame = k
		gun.rotation = 0
	else:
		gun.frame = 4 + k
		gun.rotation = PI / 2
	
	$GunSprite/Muzzle.position = MUZZLE_PX[gun.frame] - GRIP + Vector2(0.5, 0.5)

func start_draw() -> void:
	pullout_timer = pullout_time
	rotation_degrees = -60
	create_tween().tween_property(self, "rotation_degrees", 0.0, pullout_time) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func is_drawing() -> bool:
	return pullout_timer > 0.0

func reload() -> void:
	if is_drawing(): return
	if ammo == magazine_size or reloading: return
	reload_timer = reload_time_derived
	reloading = true

func shoot() -> bool:
	if is_drawing(): return false
	if ammo <= 0:
		reload()
		return false
	if (reloading and not reload_interruptable) or firing_timer > 0: return false
	if reloading:
		reloading = false
		reload_timer = 0.0
	
	var mouse = get_global_mouse_position()
	var from = $GunSprite/Muzzle.global_position
	var d = mouse - from
	var pivot_d = mouse - global_position
	if pivot_d.length() < (from - global_position).length() + 4:
		d = pivot_d
		from = global_position
	if d == Vector2.ZERO:
		return false
	var b = bullet.instantiate()
	b.global_position = from
	b.origin = global_position
	var feet_y: float = get_parent().global_position.y
	b.height = feet_y - from.y
	b.origin_height = feet_y - global_position.y
	b.velocity = d.normalized() * bullet_spd
	b.damage = Util.apply_mods(damage, Util.get_mods(player.runes, "damage_modifier"))
	b.player = player
	for r in player.runes:
		r.on_shoot(player, b)
	get_tree().current_scene.add_child(b)
	firing_timer = fire_delay_derived
	ammo -= 1
	return true

func on_reload_finish() -> void:
	ammo = min(magazine_size, ammo + reload_amount)
	reloading = false
	if not ammo == magazine_size:
		reload()
	else:
		_end_reload_rune()
