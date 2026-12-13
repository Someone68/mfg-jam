extends Node

@onready var music1: AudioStreamPlayer = $Music1
@onready var music2: AudioStreamPlayer = $Music2

var active_player: AudioStreamPlayer
var transitioning:= false
var sfx_cooldown := {}
var sfx_players: Array[AudioStreamPlayer] = []

const sfx_pool:= 8
const fade_length:= 2
const silent:= -80

func _ready():
	active_player = music1
	active_player.volume_db = 0
	music2.volume_db = silent
	for i in range(sfx_pool):
		var player = AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		sfx_players.append(player)

func play_sfx(sound: AudioStream, cooldown:= 0.1, volume_db:= 0):
	var current_time = Time.get_ticks_msec() / 250
	if sfx_cooldown.has(sound):
		if current_time	 - sfx_cooldown[sound] < cooldown:
			return
	for player in sfx_players:
		if not player.playing:
			player.stream = sound
			player.volume_db = volume_db
			player.play()
			sfx_cooldown[sound] = current_time
			return

func change_music(new_stream: AudioStream, fade_time:= fade_length): 
	if transitioning:
		return
	if active_player.stream == new_stream and active_player.playing:
		return
	transitioning = true
	var next_player = music2 if active_player == music1 else music1

	next_player.stop()
	next_player.stream = new_stream
	next_player.volume_db = silent
	
	if active_player.playing:
		var fade_out = create_tween()
		fade_out.tween_property(active_player, "volume_db", silent, fade_time)
		await fade_out.finished
	active_player.stop()
	next_player.play()
	var fade_in = create_tween()
	fade_in.tween_property(next_player, "volume_db", 0, fade_time)
	await fade_in.finished
	
	active_player = next_player
	transitioning = false
