extends CanvasLayer
@export var gun: Gun
@export var player: Player
@export var health_bar_texture: CompressedTexture2D
@export var shield_bar_texture: CompressedTexture2D
@onready var ammo_text = $VBoxContainer/HBoxContainer/AmmoCount
@onready var name_text = $VBoxContainer/Name
@onready var total_ammo_text = $VBoxContainer/HBoxContainer/TotalAmmo
@onready var progressbar = $VBoxContainer/TextureProgressBar

@onready var health_bar = $MarginContainer/VBoxContainer2/TextureProgressBar
@onready var health_label = $MarginContainer/VBoxContainer2/Health
@onready var shield_indicator = $HBoxContainer/TextureRect

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if player != null:
		if player.shields > 0: health_bar.texture_progress = shield_bar_texture
		else: health_bar.texture_progress = health_bar_texture
		health_label.text = "%s/%s" % [player.health, player.max_health_derived]
		health_bar.value = float(player.health) / player.max_health_derived * 100
		shield_indicator.custom_minimum_size.x = 6 * player.shields
		shield_indicator.custom_maximum_size.x = 6 * player.shields
	if gun != null:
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

@export var runes := preload("res://scenes/runes_menu.tscn")
func _on_runes_pressed() -> void:
	get_tree().get_first_node_in_group(&"player").get_parent().just_exited = true # TODO: fix
	add_child(runes.instantiate())
	get_tree().paused = true
