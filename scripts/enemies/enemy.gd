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
var damage_stun_timer := 0.0
var current_speed := default_speed

func _ready() -> void:
	ray.add_exception($Hitbox)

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
		queue_free()
