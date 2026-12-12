extends CanvasLayer
@export var gun: Gun
@onready var ammo_text = $VBoxContainer/HBoxContainer/AmmoCount
@onready var name_text = $VBoxContainer/Name
@onready var total_ammo_text = $VBoxContainer/HBoxContainer/TotalAmmo
@onready var progressbar = $VBoxContainer/TextureProgressBar

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if gun == null: return
	total_ammo_text.text = "/" + str(gun.magazine_size)
	name_text.text = gun.gun_name.to_upper()
	ammo_text.text = str(gun.ammo).pad_zeros(2 if gun.magazine_size < 100 else 3)

	if gun.is_drawing():
		progressbar.value = (float(gun.ammo) / gun.magazine_size - float(gun.pullout_timer) / gun.pullout_time) * 100
		return
	if gun.reloading:
		var t := 1.0 - gun.reload_timer / gun.reload_time

		if gun.reload_amount == gun.magazine_size:
			progressbar.value = t * 100
			ammo_text.text = "--"
			if gun.magazine_size >= 100: ammo_text.text += "-"
		else:
			var mag := float(gun.magazine_size)
			var from := gun.ammo / mag * 100.0
			var to := mini(gun.ammo + gun.reload_amount, gun.magazine_size) / mag * 100.0
			progressbar.value = lerpf(from, to, t)
	else:
		progressbar.value = float(gun.ammo) / float(gun.magazine_size) * 100
