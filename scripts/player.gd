extends CharacterBody2D
class_name Player

@export var speed := 110
var just_exited := false
@onready var dir : Vector2
@onready var lookdir : Vector2
@onready var off_hand: Sprite2D = $AnimatedSprite2D/LeftHand
@export var loadout: Array[PackedScene] = []  # drag your 2 gun scenes in here
var guns: Array[Node2D] = []
var gun_index := 0
var gun: Node2D
@export var max_shields := 7
@export var max_health := 200
@export var max_health_derived := -1
var shields := 2
var health := 200

@export_range(0.0, 100.0) var damage_modifier := 0
@export_range(0.0, 100.0) var mvmt_speed_modifier := 0
@export_range(0.0, 100.0) var firerate_modifier := 0
@export_range(0.0, 100.0) var max_health_modifier := 0
@export_range(0.0, 100.0) var damage_taken_modifier := 0
@export_range(0.0, 100.0) var damage_block_chance := 0
@export var reload_time_add := 0.0
@export var runes: Array[Rune] = []
signal rune_upgraded(rune: Rune, upgrade: RuneUpgrade)

func upgrade_rune(rune: Rune, option_index: int) -> void:
	if not rune.can_upgrade():
		return
	rune.choose(option_index)
	rune_upgraded.emit(rune, rune.chosen.back())

func get_upgradable_runes() -> Array[Rune]:
	var out: Array[Rune] = []
	out.assign(runes.filter(func(r): return r.can_upgrade()))
	return out

func _ready() -> void:
	var copies: Array[Rune] = []
	for r in runes:
		copies.append(r.duplicate())
	runes = copies
	max_health_derived = roundi(Util.apply_mods(max_health, Util.get_mods(runes, &"max_health_modifier")))
	health = max_health_derived
	$HUD.player = self
	for scene in loadout:
		var g: Node2D = scene.instantiate()
		g.position = $GunPoint.position
		add_child(g)
		guns.append(g)
		_set_gun_active(g, false)
	equip(0)

func equip(i: int) -> void:
	if guns.is_empty(): return
	if gun: _set_gun_active(gun, false)
	gun_index = wrapi(i, 0, guns.size())
	gun = guns[gun_index]
	_set_gun_active(gun, true)
	gun.start_draw()
	$HUD.gun = gun

func _set_gun_active(g: Node2D, on: bool) -> void:
	g.visible = on
	g.reloading = false
	g.reload_timer = 0.0
	g.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED

enum PlayerState { IDLE, RUN }
var state : PlayerState

const OFF_HAND := {
	"right": [Vector2(-1, 2), true],
	"left": [Vector2(-1, 2), false],
	"down": [Vector2(-5, 3), false],
	"up":   [Vector2(-6, 3), true],
}

func get_cardinal(sprite: Node2D) -> Vector2:
	var direction := get_global_mouse_position() - sprite.global_position
	return Vector2.from_angle(snappedf(direction.angle(), PI / 2)).round()

func _process(_delta: float) -> void:
	#if Input.is_action_just_pressed("debug 1"):
		#print("debug 1 pressed; upgrading rune 1, 0 index")
	#	upgrade_rune(runes[0], 0)
	#if Input.is_action_just_pressed("debug 2"):
#		print("debug 2 pressed; upgrading rune 1, 1 index")
#		upgrade_rune(runes[0], 1)
	
	off_hand.visible = not gun.two_handed
	dir = (get_global_mouse_position() - global_position).normalized()
	lookdir = get_cardinal($AnimatedSprite2D)
	var sprite_dir = "up" if lookdir == Vector2.UP else "down" if lookdir == Vector2.DOWN else "left" if lookdir == Vector2.LEFT else "right"
	$AnimatedSprite2D.flip_h = sprite_dir == "left"
	var animation_key = "side" if sprite_dir == "left" or sprite_dir == "right" else sprite_dir
	$AnimatedSprite2D.play("%s_%s" % [animation_key, "idle" if state == PlayerState.IDLE else "run"])
	off_hand.visible = not gun.two_handed
	if off_hand.visible:
		var data = OFF_HAND[sprite_dir]
		var p: Vector2 = data[0]
		if lookdir == Vector2.LEFT: p.x = -p.x
		if state == PlayerState.RUN: 
			p.y -= $AnimatedSprite2D.frame % 2
			MusicManager.play_sfx(preload("res://sounds/sfx/footsteps.mp3"), 1)
		off_hand.position = p
		off_hand.show_behind_parent = data[1]
	var behind := lookdir == Vector2.UP
	var is_behind = gun.get_index() < $AnimatedSprite2D.get_index()
	if behind != is_behind:
		move_child(gun, 0 if behind else get_child_count() - 1)

func _emit(hook: StringName, args: Array = []) -> void:
	var full := [self] + args
	for rune in runes:
		for e in rune.get_effects():
			e.callv(hook, full)

func _physics_process(delta: float) -> void:
	for r in runes:
		r.mods.update(delta)
	_emit(&"tick", [delta])
	var input_direction = Input.get_vector(&"left", &"right", &"up", &"down")

	if velocity.length() > 0.1: state = PlayerState.RUN
	else: state = PlayerState.IDLE

	var wants_shoot: bool = Input.is_action_just_pressed(&"attack") if gun.semi_auto else Input.is_action_pressed(&"attack")
	if not just_exited and wants_shoot:
		if gun.shoot(): $Camera.apply_noise_shake()
	just_exited = false

	max_health_derived = roundi(Util.apply_mods(max_health, Util.get_mods(runes, &"max_health_modifier")))
	health = mini(health, max_health_derived)

	if Input.is_action_just_pressed(&"reload"): gun.reload()
	if Input.is_action_just_pressed(&"weapon_1") and gun_index != 0: equip(0)
	if Input.is_action_just_pressed(&"weapon_2") and gun_index != 1: equip(1)
	velocity = input_direction * Util.apply_mods(speed, Util.get_mods(runes, &"mvmt_speed_modifier"))
	move_and_slide()

func gain_shields(amt: int) -> void:
	shields = clampi(shields + amt, 0, max_shields)

func heal(heal_amt: int):
	health = clampi(health + heal_amt, 0, max_health_derived)

func take_damage(damage: DamageContext) -> void:
	var block_chance := Util.get_mods_sum(runes, &"damage_block_chance") / 100.0
	var modified_damage: int = roundi(Util.apply_mods(damage.amount, Util.get_mods(runes, &"damage_taken_modifier")))
	var blocked := randf() < block_chance
	var shield_used := false

	if not blocked:
		if shields > 0 and not damage.pierces_shields:
			shields -= 1
			shield_used = true
		else:
			health -= modified_damage

	_spawn_damage_label(blocked, shield_used, modified_damage)

	if blocked:
		return

	damage.amount = modified_damage
	damage.shield_broken = shield_used
	_emit(&"on_damage_taken", [damage])

	if health <= 0:
		get_tree().change_scene_to_file.call_deferred("res://scenes/game_over.tscn")

func _spawn_damage_label(blocked: bool, shield_used: bool, amount: int) -> void:
	var label := Label.new()
	label.z_index = 64
	label.position = Vector2([randi_range(-12, -8), randi_range(8, 12)].pick_random(), randi_range(-25, -15))
	label.text = "NULLIFIED" if blocked else "BROKEN" if shield_used else str(amount)
	label.theme = preload("res://theme.tres")
	label.add_theme_font_size_override(&"font_size", 8)
	label.add_theme_color_override(&"font_color", Color(1, 0, 1, 1) if blocked else Color(1, 1, 0) if shield_used else Color(1, 0, 0, 1))
	add_child(label)

	var tween := label.create_tween().set_parallel()
	tween.tween_property(label, ^"global_position", label.global_position + Vector2(0, 6), 0.3)
	if blocked:
		tween.tween_property(label, ^"theme_override_colors/font_color", Color(0.75, 0.0, 0.75, 0.4), 0.3).from(Color(1.0, 0.0, 1.0))
	elif shield_used:
		tween.tween_property(label, ^"theme_override_colors/font_color", Color(0.75, 0.8, 0, 0.4), 0.3).from(Color(1.0, 1.0, 0.0))
	else:
		tween.tween_property(label, ^"theme_override_colors/font_color", Color(0.75, 0, 0, 0.4), 0.3).from(Color(1.0, 0.0, 0.0))
	tween.finished.connect(label.queue_free)
