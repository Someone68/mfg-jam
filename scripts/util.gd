extends Node

func sum(array: Array) -> float:
	var sm := 0.0
	for element in array:
		sm += element
	return sm

func apply_modifier(value: float, mod: float) -> float:
	return value * (1.0 + mod / 100.0)

func apply_mods(value: float, mods: Array) -> float:
	return value * (1.0 + sum(mods) / 100.0)

func get_mods(runes: Array[Rune], prop: StringName) -> Array[float]:
	var modifiers: Array[float] = []
	for rune in runes:
		for e in rune.get_effects():
			modifiers.append(e.get_mod(prop))
	return modifiers

func get_mods_sum(runes: Array[Rune], prop: StringName) -> float:
	return sum(get_mods(runes, prop))
