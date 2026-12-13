class_name Rune
extends Resource

@export var name: String = ""
@export var icon: Texture2D
@export var upgrades : Array[String] = [] # ex 1, 2a, 3, 11

@warning_ignore("unused_parameter")
func on_shoot(player: Player, bullet: Bullet) -> void: pass
@warning_ignore("unused_parameter")
func on_bullet_hit(player: Player, bullet: Bullet, target: Node2D) -> void: pass
@warning_ignore("unused_parameter")
func on_damage_taken(player: Player, ctx: DamageContext) -> void: pass
@warning_ignore("unused_parameter")
func on_kill(player: Player, enemy: Node2D) -> void: pass
@warning_ignore("unused_parameter")
func on_reload_start(player: Player) -> void: pass
@warning_ignore("unused_parameter")
func on_reload_end(player: Player) -> void: pass
