class_name AmmoProspensity extends Rune

@warning_ignore("unused_parameter")
func on_reload_start(player: Player) -> void:
	if has_upgrade("1b"):
		mods.set_mod(&"firerate_modifier", &"1b", -20, 5)
	if has_upgrade("3"):
		mods.set_mod(&"damage_taken_modifier", &"3", -50)

@warning_ignore("unused_parameter")
func on_reload_end(player: Player) -> void:
	if has_upgrade("3"):
		mods.set_mod(&"damage_taken_modifier", &"3", 0)

var _regen := 0.0

func tick(player: Player, delta: float) -> void:
	if has_upgrade("2"):
		_regen += delta
		while _regen >= 2.0:
			_regen -= 2.0
			for g in player.guns:
				if g != player.gun and g.ammo < g.magazine_size:
					g.ammo += 1
