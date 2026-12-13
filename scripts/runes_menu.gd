extends Control
# VERY MESSY. me at 4 am. fix later. do not recommend


@onready var player := get_tree().get_first_node_in_group(&"player").get_parent() as Player

func _on_runes_pressed() -> void:
	get_tree().paused = false
	queue_free()

func _ready() -> void:
	update()


func _on_panel_pressed() -> void:
	if not player.runes[0].has_upgrade("1"):
		player.upgrade_rune(player.runes[0], 0)
	update()

func update() -> void:
	if player.runes[0].has_upgrade("1"):
		%Panel.add_theme_stylebox_override(&"panel", preload("res://misc/panel_has.tres"))
		%Panel2.add_theme_stylebox_override(&"panel", preload("res://misc/panel_avail.tres"))
	else:
		%Panel.add_theme_stylebox_override(&"panel", preload("res://misc/panel_avail.tres"))
	
	if player.runes[0].has_upgrade("2"):
		%Panel2.add_theme_stylebox_override(&"panel", preload("res://misc/panel_has.tres"))
		%Panel3.add_theme_stylebox_override(&"panel", preload("res://misc/panel_avail.tres"))
		%Panel4.add_theme_stylebox_override(&"panel", preload("res://misc/panel_avail.tres"))
	
	if player.runes[0].has_upgrade("3a"):
		%Panel3.add_theme_stylebox_override(&"panel", preload("res://misc/panel_has.tres"))
		%Panel4.add_theme_stylebox_override(&"panel", preload("res://misc/panel_non_avail.tres"))
		%Panel5.add_theme_stylebox_override(&"panel", preload("res://misc/panel_avail.tres"))
	
	if player.runes[0].has_upgrade("3b"):
		%Panel3.add_theme_stylebox_override(&"panel", preload("res://misc/panel_non_avail.tres"))
		%Panel4.add_theme_stylebox_override(&"panel", preload("res://misc/panel_has.tres"))
		%Panel5.add_theme_stylebox_override(&"panel", preload("res://misc/panel_avail.tres"))
	
	if player.runes[0].has_upgrade("11"):
		%Panel5.add_theme_stylebox_override(&"panel", preload("res://misc/panel_has.tres"))


func _on_panel_2_pressed() -> void:
	if player.runes[0].has_upgrade("1") and not player.runes[0].has_upgrade("2"):
		player.upgrade_rune(player.runes[0], 0)
	update()


func _on_panel_3_pressed() -> void:
	if player.runes[0].has_upgrade("2") and not (player.runes[0].has_upgrade("3a") or player.runes[0].has_upgrade("3b")):
		player.upgrade_rune(player.runes[0], 0)
	update()

func _on_panel_4_pressed() -> void:
	if player.runes[0].has_upgrade("2") and not (player.runes[0].has_upgrade("3a") or player.runes[0].has_upgrade("3b")):
		player.upgrade_rune(player.runes[0], 1)
	update()


func _on_panel_5_pressed() -> void:
	if (player.runes[0].has_upgrade("3a") or player.runes[0].has_upgrade("3b") and not player.runes[0].has_upgrade("11")):
		player.upgrade_rune(player.runes[0], 0)
	update()
