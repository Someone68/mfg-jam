class_name Rune
extends Resource

@export var name: String = ""
@export_multiline() var description: String = ""
@export var icon: Texture2D
@export var upgrades : Array[String] = [] # ex 1, 2a, 3, 11
@export var damage_modifier := 0 # 50 -> 50% increased base dmg, -50 -> 50% decreased base dmg
@export var mvmt_speed_modifier := 0 # same idea as damage_modifier
@export var firerate_modifier := 0 # same idea as damage_modifier, but inverse: -50% -> 50% increased firerate, vice versa
@export var max_health_modifier := 0 # same idea as damage_modifier
@export var damage_taken_modifier := 0 # same idea as damage_modifier
@export var damage_block_chance := 0 # 0 -> 0% chance, 100 -> 100% chance
@export var reload_time_add := 0.0 # same idea has damage_modifier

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
@warning_ignore("unused_parameter")
func tick(player: Player, delta: float) -> void: pass
