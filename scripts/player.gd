extends CharacterBody2D
class_name Player

@export var speed := 110
@onready var dir := (get_global_mouse_position() - global_position).normalized()

func _process(_delta: float) -> void:
	dir = (get_global_mouse_position() - global_position).normalized()

func _physics_process(_delta: float) -> void:
	var input_direction = Input.get_vector(&"left", &"right", &"up", &"down")
	
	if Input.is_action_just_pressed(&"attack") if $Gun.semi_auto else Input.is_action_pressed(&"attack"):
		if $Gun.shoot(): $Camera.apply_noise_shake()
	
	if Input.is_action_just_pressed(&"reload"): $Gun.reload()
	velocity = input_direction * speed
	move_and_slide()
