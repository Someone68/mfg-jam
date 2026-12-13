class_name Modifiers
extends RefCounted

# prop -> { source -> [value, time_left] }   time_left < 0 = permanent
var _data := {}

func set_mod(prop: StringName, source: StringName, value: float, duration := -1.0) -> void:
	if not _data.has(prop):
		_data[prop] = {}
	_data[prop][source] = [value, duration]

func remove(prop: StringName, source: StringName) -> void:
	if _data.has(prop):
		_data[prop].erase(source)

func get_total(prop: StringName) -> float:
	var total := 0.0
	for entry in _data.get(prop, {}).values():
		total += entry[0]
	return total

func update(delta: float) -> void:
	for prop in _data:
		var sources: Dictionary = _data[prop]
		for source in sources.keys():
			var entry: Array = sources[source]
			if entry[1] < 0.0:
				continue
			entry[1] -= delta
			if entry[1] <= 0.0:
				sources.erase(source)
