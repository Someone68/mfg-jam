class_name RoomEntry extends Resource

@export var scene: PackedScene
@export var weight := 1.0
@export var min_count := 0
@export var max_count := -1
enum RoomType { NORMAL, SPAWN, EXIT }
@export var type := RoomType.NORMAL
