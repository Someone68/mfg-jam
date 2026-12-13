extends Node

@onready var  music1: AudioStreamPlayer = $Music1
@onready var  music2: AudioStreamPlayer = $Music2

var active_player: AudioStreamPlayer
var transitioning:= false

func _ready():
	active_player = music1
	active_player.volume_db - 0

func change_music(new_stream: AudioStream): 
	if transitioning:
		return
	if active_player.stream == new_stream and active_player.playing:
		return
	transitioning = true
	var next_player = music2 if active_player == music1 else music1

	next_player.stream = new_stream
	next_player.volume_db = -20
	next_player.play()
