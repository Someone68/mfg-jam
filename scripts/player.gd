extends CharacterBody2D
class_name Player

@export var speed := 110
@onready var dir : Vector2
@onready var lookdir : Vector2
@onready var off_hand: Sprite2D = $AnimatedSprite2D/LeftHand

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
	off_hand.visible = not $Gun.two_handed
	dir = (get_global_mouse_position() - global_position).normalized()
	lookdir = get_cardinal($AnimatedSprite2D)
	var sprite_dir = "up" if lookdir == Vector2.UP else "down" if lookdir == Vector2.DOWN else "left" if lookdir == Vector2.LEFT else "right"
	$AnimatedSprite2D.flip_h = sprite_dir == "left"
	var animation_key = "side" if sprite_dir == "left" or sprite_dir == "right" else sprite_dir
	$AnimatedSprite2D.play("%s_%s" % [animation_key, "idle" if state == PlayerState.IDLE else "run"])
	off_hand.visible = not $Gun.two_handed
	if off_hand.visible:
		var data = OFF_HAND[sprite_dir]
		var p: Vector2 = data[0]
		if lookdir == Vector2.LEFT: p.x = -p.x
		if state == PlayerState.RUN: p.y -= $AnimatedSprite2D.frame % 2
		off_hand.position = p
		off_hand.show_behind_parent = data[1]
	var behind := lookdir == Vector2.UP
	var is_behind = $Gun.get_index() < $AnimatedSprite2D.get_index()
	if behind != is_behind:
		move_child($Gun, 0 if behind else get_child_count() - 1)

func _physics_process(_delta: float) -> void:
	var input_direction = Input.get_vector(&"left", &"right", &"up", &"down")
	
	if velocity.length() > 0.1: state = PlayerState.RUN
	else: state = PlayerState.IDLE
	
	if Input.is_action_just_pressed(&"attack") if $Gun.semi_auto else Input.is_action_pressed(&"attack"):
		if $Gun.shoot(): $Camera.apply_noise_shake()
	
	if Input.is_action_just_pressed(&"reload"): $Gun.reload()
	velocity = input_direction * speed
	move_and_slide()
