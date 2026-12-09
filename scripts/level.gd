# warning! if you decide to edit this code, you will regret it! i went through like 2 billion ways to implement this and theres a bunch of unused stuff.

class_name Level extends Node2D
@export var map_size := Vector2i(96, 96)
@export var corridor_size := 2
@export var rooms : Array[PackedScene]
@export var floor_source := 0
@export var floor_atlas := Vector2i(0, 0)
@export var min_leaf := 16
@export var max_depth := 5
@export var leaf_padding := 1
@export var wall_source := 0
@export var wall_atlas := Vector2i(0, 0)
var corridor_cells := {}  # Vector2i -> true
var room_data: Array[Dictionary] = []
var astar := AStarGrid2D.new()
var placed : Array[Rect2i] = []

class BSPSplit:
	var rect: Rect2i
	var left: BSPSplit
	var right: BSPSplit
	var room_index := -1

func split(node: BSPSplit, depth: int) -> void:
	if depth >= max_depth:
		return
	var rect := node.rect
	var cut_x: bool
	if rect.size.x > rect.size.y * 1.25:
		cut_x = true
	elif rect.size.y > rect.size.x * 1.25:
		cut_x = false
	else:
		cut_x = randi() % 2 == 0
	
	var length := rect.size.x if cut_x else rect.size.y
	if length < min_leaf * 2: return
	var cut := rand_step(min_leaf, length - min_leaf)
	
	node.left = BSPSplit.new()
	node.right = BSPSplit.new()
	if cut_x:
		node.left.rect = Rect2i(rect.position, Vector2i(cut, rect.size.y))
		node.right.rect = Rect2i(rect.position + Vector2i(cut, 0), Vector2i(rect.size.x - cut, rect.size.y))
	else:
		node.left.rect = Rect2i(rect.position, Vector2i(rect.size.x, cut))
		node.right.rect = Rect2i(rect.position + Vector2i(0, cut), Vector2i(rect.size.x, rect.size.y - cut))
	split(node.left, depth + 1)
	split(node.right, depth + 1)

func place_rooms(node: BSPSplit) -> void:
	if node.left:
		place_rooms(node.left)
		place_rooms(node.right)
		return
	var inner := node.rect.grow(-leaf_padding)
	var scenes := rooms.duplicate()
	scenes.shuffle()
	for scene in scenes:
		var room := scene.instantiate() as Room
		room.init()
		if room.size.x > inner.size.x or room.size.y > inner.size.y:
			room.free()
			continue
		var pos := Vector2i(rand_step(inner.position.x, inner.end.x - room.size.x), rand_step(inner.position.y, inner.end.y - room.size.y))
		spawn_room(room, pos)
		node.room_index = room_data.size() - 1
		return

func connect_tree(node: BSPSplit) -> Array:
	if node.left == null:
		return [node.room_index] if node.room_index != -1 else []
	var a := connect_tree(node.left)
	var b := connect_tree(node.right)
	if not a.is_empty() and not b.is_empty():
		connect_groups(a, b)
	var all := a.duplicate()
	all.append_array(b)
	return all

func connect_groups(a: Array, b: Array) -> void:
	var pairs := []
	for i in a:
		for j in b:
			pairs.append([i, j])
	pairs.sort_custom(func(p, q):
		return room_center(p[0]).distance_squared_to(room_center(p[1])) \
			< room_center(q[0]).distance_squared_to(room_center(q[1])))
	for pr in pairs:
		var path := l_shape(pr[0], pr[1])
		if not path.is_empty():
			paint_corridor(path)
			return

func l_shape(i: int, j: int) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	for ea in room_data[i].exits:
		for eb in room_data[j].exits:
			var a := exit_start(ea)
			var b := exit_start(eb)
			var h_first: bool = ea.dir.x != 0
			for order in [h_first, not h_first]:
				var path := l_path(a, b, order)
				if path_clear(path) and (best.is_empty() or path.size() < best.size()):
					best = path
	return best

func rand_step(min_val: int, max_val: int, step: int = corridor_size) -> int:
	var count := (max_val - min_val) / step
	return min_val + randi_range(0, count) * step

func find_spot(room_size: Vector2i, padding := 1, attempts := 50) -> Variant:
	for _a in attempts:
		var pos := Vector2i(
			rand_step(0, map_size.x - room_size.x),
			rand_step(0, map_size.y - room_size.y))
		var rect := Rect2i(pos, room_size).grow(padding)
		var ok := true
		for r in placed:
			if r.intersects(rect):
				ok = false
				break
		if ok:
			placed.append(rect)
			return pos
	return null

func spawn_room(room: Room, pos: Vector2i) -> void:
	var patterns := room.get_patterns()
	$Floor.set_pattern(pos, patterns[0])
	$Walls.set_pattern(pos, patterns[1])
	var rfloor: TileMapLayer = room.get_node("Floor")
	var rwalls: TileMapLayer = room.get_node("Walls")
	var rect := rfloor.get_used_rect()
	room.position = $Floor.map_to_local(pos) - rfloor.map_to_local(rect.position)
	add_child(room)
	rfloor.queue_free()
	rwalls.queue_free()

	var exits := []
	for d in room.doors:
		exits.append({"pos": pos + d.pos, "dir": d.dir})
	room_data.append({"rect": Rect2i(pos, room.size), "exits": exits})

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var root := BSPSplit.new()
	root.rect = Rect2i(Vector2i.ZERO, map_size)
	split(root, 0)
	place_rooms(root)
	connect_tree(root)
	wall_corridors()

# tbh i have no clue how this shit works lmao
func l_path(a: Vector2i, b: Vector2i, horizontal_first: bool) -> Array[Vector2i]:
	var corner := Vector2i(b.x, a.y) if horizontal_first else Vector2i(a.x, b.y)
	var path: Array[Vector2i] = []
	_line(a, corner, path)
	_line(corner, b, path)
	return path

func _line(from: Vector2i, to: Vector2i, out: Array[Vector2i]) -> void:
	var step := (to - from).sign()
	var p := from
	out.append(p)
	while p != to:
		p += step
		out.append(p)

func path_clear(path: Array[Vector2i]) -> bool:
	for p in path:
		if not corridor_fits(p):
			return false
	return true

func corridor_fits(c: Vector2i) -> bool:
	var cor := Rect2i(c, Vector2i.ONE * corridor_size)
	if not Rect2i(Vector2i.ZERO, map_size).encloses(cor):
		return false
	for r in room_data:
		if r.rect.intersects(cor):
			return false
	return true

func connect_rooms() -> void:
	for i in range(1, room_data.size()):
		var others := range(i)
		var c := room_center(i)
		others.sort_custom(func(x, y): return room_center(x).distance_squared_to(c) < room_center(y).distance_squared_to(c))

		var best: Array[Vector2i] = []
		for j in others:
			for ea in room_data[i].exits:
				for eb in room_data[j].exits:
					var a := exit_start(ea)
					var b := exit_start(eb)
					var h_first: bool = ea.dir.x != 0
					for order in [h_first, not h_first]:
						var path := l_path(a, b, order)
						if path_clear(path) and (best.is_empty() or path.size() < best.size()):
							best = path
			if not best.is_empty():
				break
		if not best.is_empty():
			paint_corridor(best)

func paint_corridor(path: Array[Vector2i]) -> void:
	for p in path:
		for dx in corridor_size:
			for dy in corridor_size:
				var c := p + Vector2i(dx, dy)
				$Floor.set_cell(c, floor_source, floor_atlas)
				corridor_cells[c] = true

const NEIGHBORS_8 := [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
	Vector2i(-1, 0),                   Vector2i(1, 0),
	Vector2i(-1, 1),  Vector2i(0, 1),  Vector2i(1, 1),
]

func wall_corridors() -> void:
	for c in corridor_cells:
		for n in NEIGHBORS_8:
			var w: Vector2i = c + n
			if $Floor.get_cell_source_id(w) == -1 and $Walls.get_cell_source_id(w) == -1:
				$Walls.set_cell(w, wall_source, wall_atlas)

func room_center(i: int) -> Vector2:
	return Rect2(room_data[i].rect).get_center()

func exit_start(ex: Dictionary) -> Vector2i:
	var d: Vector2i = ex.dir
	if d == Vector2i.UP or d == Vector2i.LEFT:
		return ex.pos + d * corridor_size
	return ex.pos + d
