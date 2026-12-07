extends CanvasLayer
@export var gun: Gun
@onready var ammo_text = $VBoxContainer/HBoxContainer/AmmoCount
@onready var total_ammo_text = $VBoxContainer/HBoxContainer/TotalAmmo
@onready var progressbar = $VBoxContainer/TextureProgressBar

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	total_ammo_text.text = "/" + str(gun.magazine_size)
	if gun.reloading:
		progressbar.value = 100 - (gun.reload_timer / gun.reload_time * 100)
		ammo_text.text = "--"
		if gun.magazine_size >= 100: ammo_text.text += "-"
	else:
		progressbar.value = float(gun.ammo) / float(gun.magazine_size) * 100
		ammo_text.text = str(gun.ammo).pad_zeros(2 if gun.magazine_size < 100 else 3)
