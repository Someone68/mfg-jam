# warning! if you decide to edit this code, you will regret it! i went through like 2 billion ways to implement this and theres a bunch of unused stuff.

class_name Level extends Node2D
@export var map_size := Vector2i(96, 96)
@export var corridor_size := 2
@export var rooms : Array[RoomEntry]
@export var floor_source := 0
@export var floor_atlas := Vector2i(1, 0)
@export var min_leaf := 16
@export var max_depth := 5
@export var leaf_padding := 1
@export var wall_source := 0
@export var wall_atlas := Vector2i(0, 0)
@export var player: PackedScene
@export var enemies: Array[Dictionary] = [{
	"scene": preload("res://scenes/enemies/melee_enemy.tscn"),
	"count": 5
}, {
	"scene": preload("res://scenes/enemies/sprinter_enemy.tscn"),
	"count": 5
}, {
	"scene": preload("res://scenes/enemies/ranged_enemy.tscn"),
	"count": 5 }]
@onready var floor_layer: TileMapLayer = $Floor
@onready var walls_layer: TileMapLayer = $Walls
var room_sizes := {}
var counts := {}
var spawn_index := -1
var exit_index := -1
var corridor_cells := {}  # Vector2i -> true
var room_data: Array[Dictionary] = []
var astar := AStarGrid2D.new()
var placed : Array[Rect2i] = []
var connected_all_rooms := true

func find_terrain(layer: TileMapLayer, terrain_name: String) -> Vector2i:
	var ts := layer.tile_set
	for s in ts.get_terrain_sets_count():
		for t in ts.get_terrains_count(s):
			if ts.get_terrain_name(s, t) == terrain_name:
				return Vector2i(s, t)
	push_error("terrain not found: " + terrain_name)
	return Vector2i(-1, -1)

func is_wall(c: Vector2i) -> bool:
	return walls_layer.get_cell_source_id(c) != -1

func is_floor(c: Vector2i) -> bool:
	return floor_layer.get_cell_source_id(c) != -1 and not is_wall(c)

func retile_walls() -> void:
	for c in walls_layer.get_used_cells():
		if is_floor(c + Vector2i.DOWN):
			var up := c + Vector2i.UP
			if not is_wall(up) and floor_layer.get_cell_source_id(up) == -1:
				walls_layer.set_cell(up, wall_source, wall_atlas)

	var t := find_terrain(walls_layer, "Wall")
	var cells := walls_layer.get_used_cells()
	walls_layer.clear()
	walls_layer.set_cells_terrain_connect(cells, t.x, t.y)

func retile_floor() -> void:
	var t := find_terrain(floor_layer, "Floor")
	var cells := floor_layer.get_used_cells()
	floor_layer.clear()
	floor_layer.set_cells_terrain_connect(cells, t.x, t.y)

class BSPSplit:
	var rect: Rect2i
	var left: BSPSplit
	var right: BSPSplit
	var room_index := -1

func init_size() -> void:
	for e in rooms:
		var r := e.scene.instantiate() as Room
		r.init()
		room_sizes[e] = r.size
		r.free()

func init_astar() -> void:
	astar.region = Rect2i(Vector2i.ZERO, map_size)
	astar.cell_size = Vector2.ONE
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astar.update()
	for x in map_size.x:
		for y in map_size.y:
			var c := Vector2i(x, y)
			astar.set_point_solid(c, not corridor_fits(c))

func astar_shape(i: int, j: int) -> Dictionary:
	var best := {}
	for ea in room_data[i].exits:
		var a := exit_start(ea)
		if not astar.is_in_boundsv(a) or astar.is_point_solid(a):
			continue
		for eb in room_data[j].exits:
			var b := exit_start(eb)
			if not astar.is_in_boundsv(b) or astar.is_point_solid(b):
				continue
			var path := astar.get_id_path(a, b)
			if not path.is_empty() and (best.is_empty() or path.size() < best.path.size()):
				best = {"path": path, "a": ea, "b": eb}
	return best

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

func place_rooms(root: BSPSplit) -> void:
	var leaves: Array[BSPSplit] = []
	get_leaves_recursive(root, leaves)
	leaves.shuffle()
	counts.clear()
	for entry in rooms:
		counts[entry] = 0

	var spawn_e := find_role(RoomEntry.RoomType.SPAWN)
	var exit_e := find_role(RoomEntry.RoomType.EXIT)
	if spawn_e and exit_e:
		var pair := farthest_leaves(leaves, spawn_e, exit_e)
		if pair.is_empty():
			push_error("cant spawn the spawn and exit room")
		else:
			place_in_leaf(spawn_e, pair[0])
			place_in_leaf(exit_e, pair[1])
			spawn_index = pair[0].room_index
			exit_index = pair[1].room_index
			leaves.erase(pair[0])
			leaves.erase(pair[1])
	else:
		push_error("no spawn or exit")

	var required: Array[RoomEntry] = []
	for entry in rooms:
		if entry.type != RoomEntry.RoomType.NORMAL:
			continue
		for i in entry.min_count:
			required.append(entry)
	required.sort_custom(func(a, b): return area(a) > area(b))
	for entry in required:
		var leaf := pick_leaf(leaves, entry)
		if leaf == null:
			continue
		place_in_leaf(entry, leaf)
		leaves.erase(leaf)

	for leaf in leaves:
		var entry := pick_weighted(leaf)
		if entry:
			place_in_leaf(entry, leaf)

func pick_leaf(leaves: Array[BSPSplit], entry: RoomEntry) -> BSPSplit:
	var best: BSPSplit = null
	for leaf in leaves:
		if fits(entry, leaf) and (best == null or leaf.rect.get_area() < best.rect.get_area()):
			best = leaf
	return best

func area(entry: RoomEntry) -> int:
	var size: Vector2i = room_sizes[entry]
	return size.x * size.y

func fits(entry: RoomEntry, leaf: BSPSplit) -> bool:
	var inner := leaf.rect.grow(-leaf_padding)
	var size: Vector2i = room_sizes[entry]
	return size.x <= inner.size.x and size.y <= inner.size.y

func pick_weighted(leaf: BSPSplit) -> RoomEntry:
	var pool: Array[RoomEntry] = []
	var total := 0.0
	for en in rooms:
		if en.type == RoomEntry.RoomType.SPAWN or en.type == RoomEntry.RoomType.EXIT:
			continue
		if en.weight <= 0.0:
			continue
		if en.max_count >= 0 and counts[en] >= en.max_count:
			continue
		if not fits(en, leaf):
			continue
		pool.append(en)
		total += en.weight
	if pool.is_empty():
		return null
	var rnd := randf() * total
	for entry in pool:
		rnd -= entry.weight
		if rnd <= 0.0:
			return entry
	return pool.back()

func place_in_leaf(entry: RoomEntry, leaf: BSPSplit) -> void:
	var inner := leaf.rect.grow(-leaf_padding)
	var room := entry.scene.instantiate() as Room
	room.init()
	var pos := Vector2i(rand_step(inner.position.x, inner.end.x - room.size.x), rand_step(inner.position.y, inner.end.y - room.size.y))
	spawn_room(room, pos)
	leaf.room_index = room_data.size() - 1
	room_data[leaf.room_index]["entry"] = entry
	room_data[leaf.room_index]["node"] = room
	counts[entry] += 1

func find_role(role: RoomEntry.RoomType) -> RoomEntry:
	for entry in rooms:
		if entry.type == role:
			return entry
	return null

func farthest_leaves(leaves: Array[BSPSplit], a: RoomEntry, b: RoomEntry) -> Array:
	var best := -1.0
	var out := []
	for la in leaves:
		if not fits(a, la):
			continue
		var ca := Vector2(la.rect.get_center())
		for lb in leaves:
			if lb == la or not fits(b, lb):
				continue
			var d := ca.distance_squared_to(Vector2(lb.rect.get_center()))
			if d > best:
				best = d
				out = [la, lb]
	return out

func spawn_player() -> void:
	if spawn_index == -1:
		return
	var room: Room = room_data[spawn_index].node
	var marker := room.get_node("Spawn") as Marker2D
	var _player := player.instantiate() as Player
	add_child(_player)
	_player.global_position = marker.global_position

func spawn_enemies() -> void:
	var valid_rooms: Array[Dictionary] = []
	var enemies_left := enemies.duplicate(true)
	for i in room_data.size():
		if i != spawn_index and i != exit_index:
			valid_rooms.append(room_data[i])
	while true:
		if valid_rooms.is_empty() or enemies_left.is_empty():
			return
		var type: Dictionary = enemies_left.pick_random()
		var _enemy := type.scene.instantiate() as Enemy
		add_child(_enemy)
		var random_room := randi_range(0, valid_rooms.size() - 1)
		_enemy.global_position = floor_layer.to_global(floor_layer.map_to_local(valid_rooms[random_room]["rect"].get_center()))
		valid_rooms.pop_at(random_room)
		
		type.count -= 1
		if type.count <= 0:
			enemies_left.erase(type)

func add_nav_data() -> void:
	for layer in [floor_layer, walls_layer]:
		for c in layer.get_used_cells():
			if layer.get_cell_tile_data(c) == null:
				print(layer.name, " bad cell ", c, " atlas ", layer.get_cell_atlas_coords(c))
				break
	var polygon := NavigationPolygon.new()
	polygon.agent_radius = 10.0
	polygon.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	var geo_data := NavigationMeshSourceGeometryData2D.new()
	NavigationServer2D.parse_source_geometry_data(polygon, geo_data, self)
	NavigationServer2D.bake_from_source_geometry_data(polygon, geo_data)
	floor_layer.navigation_enabled = false
	var region := NavigationRegion2D.new()
	region.name = "Navigation"
	region.navigation_polygon = polygon
	add_child(region)

func get_leaves_recursive(node: BSPSplit, out: Array[BSPSplit]) -> void:
	if node.left:
		get_leaves_recursive(node.left, out)
		get_leaves_recursive(node.right, out)
	else:
		out.append(node)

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
	for shape in [l_shape, astar_shape]:
		for pr in pairs:
			var res: Dictionary = shape.call(pr[0], pr[1])
			if not res.is_empty():
				paint_corridor(res.path)
				res.a["used"] = true
				res.b["used"] = true
				return
	connected_all_rooms = false

func seal_unused_exits() -> void:
	for r in room_data:
		for ex in r.exits:
			if ex.get("used", false):
				continue
			var d: Vector2i = ex.dir
			# a corridor passing right outside the door counts as a connection
			if corridor_cells.has(ex.pos + d):
				continue
			var perp := Vector2i(abs(d.y), abs(d.x))
			for k in corridor_size:
				walls_layer.set_cell(ex.pos + perp * k, wall_source, wall_atlas)

func l_shape(i: int, j: int) -> Dictionary:
	var best := {}
	for ea in room_data[i].exits:
		for eb in room_data[j].exits:
			var a := exit_start(ea)
			var b := exit_start(eb)
			var h_first: bool = ea.dir.x != 0
			for order in [h_first, not h_first]:
				var path := l_path(a, b, order)
				if path_clear(path) and (best.is_empty() or path.size() < best.path.size()):
					best = {"path": path, "a": ea, "b": eb}
	return best

func rand_step(min_val: int, max_val: int, step: int = corridor_size) -> int:
	@warning_ignore("integer_division")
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
	rfloor.free()
	rwalls.free()

	var exits := []
	for d in room.doors:
		exits.append({"pos": pos + d.pos, "dir": d.dir})
	room_data.append({"rect": Rect2i(pos, room.size), "exits": exits})

func clear_level() -> void:
	for r in room_data:
		r.node.queue_free()
	room_data.clear()
	corridor_cells.clear()
	floor_layer.clear()
	walls_layer.clear()
	spawn_index = -1
	exit_index = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	init_size()
	for att in range(50):
		connected_all_rooms = true
		var root := BSPSplit.new()
		root.rect = Rect2i(Vector2i.ZERO, map_size)
		split(root, 0)
		place_rooms(root)
		init_astar()
		connect_tree(root)
		if not connected_all_rooms or spawn_index == -1 or exit_index == -1:
			clear_level()
			continue
		seal_unused_exits()
		wall_corridors()
		retile_walls()
		retile_floor()
		add_nav_data()
		spawn_player()
		spawn_enemies()
		return
	push_error("level gen cooked")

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


# non-crazy game menu code
@export var game_menu: PackedScene
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		var canvas := CanvasLayer.new()
		add_child(canvas)
		canvas.add_child(game_menu.instantiate())
		get_tree().paused = true
