class_name PainCycle extends Rune

@export var shbr_time := 2.0
@export var e_time := 4.0

func on_damage_taken(player: Player, ctx: DamageContext) -> void:
	if ctx.get_meta(&"pain_cycle", false):
		return

	if ctx.shield_broken:
		if has_upgrade("2"):
			mods.set_mod(&"damage_modifier", &"2", 100, shbr_time)
		if has_upgrade("3a"):
			player.shields = 0

	if has_upgrade("2") and ctx.shield_broken:
		var dmg := DamageContext.new()
		
		@warning_ignore("integer_division")
		dmg.amount = ctx.amount / 2
		dmg.source = ctx.source if ctx.source else player
		dmg.pierces_shields = true
		dmg.shield_broken = false
		dmg.set_meta(&"pain_cycle", true)
		player.take_damage(dmg)

	if has_upgrade("11"):
		mods.set_mod(&"damage_modifier", &"11", 300, e_time)

@warning_ignore("unused_parameter")
func tick(player: Player, delta: float) -> void:
	if has_upgrade("3a"):
		mods.set_mod(&"damage_modifier", &"3a", 40 if player.shields == 0 else 0)
	if has_upgrade("3b"):
		@warning_ignore("integer_division")
		var low := player.health < player.max_health_derived / 2
		mods.set_mod(&"mvmt_speed_modifier", &"3b_speed", 50 if low else 0)
		mods.set_mod(&"firerate_modifier", &"3b_attack", -50 if low else 0)
