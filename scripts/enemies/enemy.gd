extends CharacterBody2D
class_name Enemy

@export var default_speed := 50
@export var health := 100
@export var damage := 25
@onready var player := $"../Player" as Player
@onready var nav := $NavigationAgent2D as NavigationAgent2D
@onready var ray := $RayCast2D as RayCast2D
@export var damage_stun := true
@export var damage_stun_time := 0.05
@export var flash_shader : Shader
var damage_stun_timer := 0.0
var current_speed := default_speed
var flash_tween: Tween

func _ready() -> void:
	ray.add_exception($Hitbox)
	var flashmat = ShaderMaterial.new()
	flashmat.shader = flash_shader
	$Sprite2D.material = flashmat

func flash_white() -> void:
	if flash_tween:
		flash_tween.kill()
	if (get_node_or_null("Sprite2D")):
		$Sprite2D.material.set_shader_parameter("flash_amount", 1.0)
		flash_tween = create_tween()
		flash_tween.tween_method(
			func(v): $Sprite2D.material.set_shader_parameter("flash_amount", v),
			1.0, 0.0, 0.15
		)

func damage_player(amt : int = damage) -> void:
	var ctx = DamageContext.new()
	ctx.amount = amt
	ctx.source = self
	ctx.shield_broken = player.shields > 0
	player.take_damage(ctx)

func _physics_process(delta: float) -> void:
	damage_stun_timer = clampf(damage_stun_timer - delta, 0, damage_stun_time)
	if $Hitbox.overlaps_area(player.get_node("Hitbox")) and $AttackCooldown.is_stopped():
		$AttackCooldown.start()
		damage_player(damage)
	
	ray.target_position = ray.to_local(player.get_node("Hitbox/CollisionShape2D").global_position)
	if ray.is_colliding():
		var hit := ray.get_collider()
		if hit != null and (hit == player or hit.get_parent() == player):
			nav.target_position = player.global_position
	if nav.is_navigation_finished():
		return
	
	if not damage_stun_timer > 0: velocity = - (global_position - nav.get_next_path_position()).normalized() * current_speed
	else: velocity = Vector2(0, 0)
	move_and_slide()

func take_damage(damage_taken: DamageContext):
	health -= damage_taken.amount
	if damage_stun:
		damage_stun_timer = damage_stun_time
	if health <= 0:
		for r in player.runes: r.on_kill(player, self)
		queue_free()
		return
	flash_white()
	
	var label := Label.new()
	label.position = Vector2([randi_range(-12, -8), randi_range(8, 12)].pick_random(), randi_range(-25, -15))
	label.text = str(damage_taken.amount)
	label.theme = preload("res://theme.tres")
	label.add_theme_font_size_override(&"font_size", 8)
	label.add_theme_color_override(&"font_color", Color(1, 1, 1, 1))
	add_child(label)
	
	var tween := label.create_tween().set_parallel()
	tween.tween_property(label, ^"global_position", label.global_position + Vector2(0, 6), 0.3)
	tween.tween_property(label, ^"theme_override_colors/font_color", Color(0.8, 0.8, 0.8, 0.4), 0.3).from(Color(1.0, 1.0, 1.0))
	await tween.finished
	label.queue_free()
