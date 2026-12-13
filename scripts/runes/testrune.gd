class_name Testrune extends Rune

func on_shoot(player: Player, bullet: Bullet) -> void:
	print("on_shoot ", player, bullet)

func on_bullet_hit(player: Player, bullet: Bullet, target: Node2D) -> void:
	print("on_bullet_hit ", player, bullet, target)

func on_damage_taken(player: Player, ctx: DamageContext) -> void:
	print("on_damage_taken ", player, ctx)

func on_kill(player: Player, enemy: Node2D) -> void:
	print("on_kill ", player, enemy)

func on_reload_start(player: Player) -> void:
	print("on_reload_start ", player)

func on_reload_end(player: Player) -> void:
	print("on_reload_end ", player)
