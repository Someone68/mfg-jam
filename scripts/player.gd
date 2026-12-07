extends CharacterBody2D

@export var bullet : PackedScene
@export var bullet_spd := 450.0
@export var speed = 80
var dir = (get_global_mouse_position() - global_position).normalized()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _process(_delta: float) -> void:
	dir = (get_global_mouse_position() - global_position).normalized()

func shoot():
	var mouse = get_global_mouse_position()
	var from = $Gun/GunSprite/Muzzle.global_position
	var d = mouse - from
	var pivot_d = mouse - $Gun.global_position
	if pivot_d.length() < (from - $Gun.global_position).length() + 4:
		d = pivot_d
	if d == Vector2.ZERO:
		return
	var b = bullet.instantiate()
	b.global_position = from
	b.velocity = d.normalized() * bullet_spd
	$Camera.apply_noise_shake()
	get_tree().current_scene.add_child(b)

# Called every frame. 'delta' is the elapsed time since the previoudws frame.
func _physics_process(_delta: float) -> void:
	var input_direction = Input.get_vector("left", "right", "up", "down")
	
	if Input.is_action_just_pressed("attack"): shoot()
	velocity = input_direction * speed
	move_and_slide()
