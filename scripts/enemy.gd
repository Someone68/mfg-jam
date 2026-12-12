extends CharacterBody2D
class_name Enemy

@export var health := 100

@onready var player := $"../Player" as Player
@onready var nav := $NavigationAgent2D as NavigationAgent2D
@onready var ray := $RayCast2D as RayCast2D

func _physics_process(_delta: float) -> void:
	ray.target_position = to_local(player.global_position)
	if ray.get_collider() == player:
		nav.target_position = player.global_position
	if nav.is_target_reached():
		return
	velocity = - (global_position - nav.get_next_path_position()).normalized() * player.speed / 2
	move_and_slide()

func take_damage(damage: int):
	health -= damage
	if health <= 0:
		queue_free()
