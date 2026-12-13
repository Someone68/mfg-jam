class_name Testrune extends Rune

func on_shoot(player: Player, bullet: Bullet) -> void:
	print("on_shoot", player, bullet)

func on_bullet_hit(player: Player, bullet: Bullet, target: Node2D) -> void:
	print("on_bullet_hit", player, bullet, target)

func on_damage_taken(player: Player, ctx: DamageContext) -> void:
	print("on_damage_taken", player, ctx)
