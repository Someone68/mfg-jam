class_name Room extends Node2D
func _ready():
	MusicManager.change_music(preload("res://Sounds/MFG_GJ-final-v1-loop.mp3"))
var doors : Array[Dictionary]
var size : Vector2i

func init() -> void:
	var rect: Rect2i = $Floor.get_used_rect()
	var start := rect.position
	var end := rect.end - Vector2i.ONE
	size = rect.size
	
	check_for_door(start, Vector2i.RIGHT, size.x, Vector2i.UP, start)
	check_for_door(Vector2i(start.x, end.y), Vector2i.RIGHT, size.x, Vector2i.DOWN, start)
	check_for_door(start, Vector2i.DOWN, size.y, Vector2i.LEFT, start)
	check_for_door(Vector2i(end.x, start.y), Vector2i.DOWN, size.y, Vector2i.RIGHT, start)

func check_for_door(from: Vector2i, step: Vector2i, length: int, out: Vector2i, origin: Vector2i) -> void:
	var i := 0
	while i < length - 1:
		var a := from + step * i
		if $Walls.get_cell_source_id(a) == -1 and $Walls.get_cell_source_id(a + step) == -1:
			doors.append({"pos": a - origin, "dir": out})
			i += 2
		else:
			i += 1

func get_patterns() -> Array[TileMapPattern]:
	return [$Floor.get_pattern($Floor.get_used_cells()), $Walls.get_pattern($Walls.get_used_cells())]
