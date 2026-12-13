class_name TickRune
extends Rune

@export var interval := 1.0
@export var pulse_scene: PackedScene

var _t := 0.0

func tick(player: Player, delta: float) -> void:
	_t += delta
	while _t >= interval:
		_t -= interval
		on_interval(player)

@warning_ignore("unused_parameter")
func on_interval(player: Player) -> void: pass
