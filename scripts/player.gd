extends CharacterBody2D

@export var bullet : PackedScene
@export var bullet_spd := 450.0
@export var speed = 80

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func shoot():
	var dir = (get_global_mouse_position() - global_position).normalized()
	if dir == Vector2.ZERO:
		return
	var b = bullet.instantiate()
	b.global_position = global_position
	b.velocity = dir * bullet_spd
	get_tree().current_scene.add_child(b)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var input_direction = Input.get_vector("left", "right", "up", "down")
	
	if Input.is_action_just_pressed("attack"): shoot()
	velocity = input_direction * speed
	move_and_slide()
