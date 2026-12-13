class_name Rune
extends RuneEffect

@export var name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var tiers: Array[RuneTier] = []

var chosen: Array[RuneUpgrade] = []
var mods := Modifiers.new()

func get_mod(prop: StringName) -> float:
	return super(prop) + mods.get_total(prop)

func can_upgrade() -> bool:
	return chosen.size() < tiers.size()

func next_options() -> Array[RuneUpgrade]:
	if not can_upgrade():
		return [] as Array[RuneUpgrade]
	return tiers[chosen.size()].options

func choose(index: int) -> void:
	var up := next_options()[index]
	chosen.append(up)
	up.on_chosen(self)

func has_upgrade(id: String) -> bool:
	return chosen.any(func(u): return u.id == id)

func get_effects() -> Array[RuneEffect]:
	var out: Array[RuneEffect] = [self]
	out.append_array(chosen)
	return out
