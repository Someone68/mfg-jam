extends CharacterBody2D
class_name Enemy

@onready var player := $"../Player" as Player
@onready var nav := $NavigationAgent2D as NavigationAgent2D

func _physics_process(_delta: float) -> void:
	nav.target_position = player.global_position
	velocity = - (global_position - nav.get_next_path_position()).normalized() * player.speed
	move_and_slide()
