extends Camera2D
# not ai: copied from some website lmao

# How quickly to move through the noise
@export var noise_shake_speed: float = 12.0
# Multiplier for lerping the shake strength to zero
@export var shake_decay_rate: float = 15.0

@onready var rand = RandomNumberGenerator.new()
@onready var noise = FastNoiseLite.new()

# Used to keep track of where we are in the noise
# so that we can smoothly move through it
var noise_i: float = 0.0

var shake_strength: float = 0.0

func _ready() -> void:
	rand.randomize()
	# Randomize the generated noise
	noise.seed = rand.randi()
	# Period affects how quickly the noise changes values
	noise.frequency = 0.5
	await get_tree().process_frame
	reset_smoothing()

func apply_noise_shake(noise_strength := 5.0, noise_speed := 12.0, shake_decay := 15.0):
	shake_strength = max(noise_strength, shake_strength)
	noise_shake_speed = max(noise_shake_speed, noise_speed)
	shake_decay_rate = max(shake_decay_rate, shake_decay)

func _process(delta: float) -> void:
	# Fade out the intensity over time
	shake_strength = lerpf(shake_strength, 0.0, shake_decay_rate * delta)
	
	var mouse_offset = get_viewport().get_mouse_position() - get_viewport().get_visible_rect().size / 2
	self.position = mouse_offset.limit_length(50) * 0.5
	self.offset = get_noise_offset(delta)

func get_noise_offset(delta: float) -> Vector2:
	noise_i += delta * noise_shake_speed
	# Set the x values of each call to 'get_noise_2d' to a different value
	# so that our x and y vectors will be reading from unrelated areas of noise
	return Vector2(
		noise.get_noise_2d(1, noise_i) * shake_strength,
		noise.get_noise_2d(100, noise_i) * shake_strength
	)
