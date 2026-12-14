extends "res://scripts/combat_level.gd"

signal alert_changed(active: bool)

var alarm_active := false

@export var location := ""
@export var objective_title := ""
@export var exit_hint := ""
@export var spawn := Vector2.ZERO
@export var ammo_positions := PackedVector2Array()
@export_file("*.tscn") var next_scene := ""

@onready var floor_art = $Floor

var guards: Array[Guard] = []
var room := -1
var remaining := 0

func _ready() -> void:
	for node in $Guards.get_children():
		var guard := node as Guard
		guard.aggressive = true
		guards.append(guard)
	_setup_combat(floor_art.BOUNDS, floor_art.ROOMS, guards, location)
	hud.large_map.passages = floor_art.PASSAGES
	hud.large_map.exit_position = floor_art.EXIT
	hud.arena_continue_requested.connect(_continue)
	_restart_level()

func _process(_delta: float) -> void:
	_update_combat_hud()
	_update_room()
	if remaining == 0 and player.position.distance_squared_to(floor_art.EXIT) <= 46.0 * 46.0:
		Sound.play(player, Sound.Cue.COMPLETE)
		get_tree().paused = true
		if next_scene.is_empty():
			hud.show_final_complete()
		else:
			hud.show_club_complete()
		return
	var alerted := false
	for guard in guards:
		alerted = alerted or guard.is_alert
	_set_alert(alerted)

func _set_alert(active: bool) -> void:
	if alarm_active != active:
		alarm_active = active
		alert_changed.emit(active)
	hud.set_guard_alert(active)

func _update_room() -> void:
	for index in floor_art.ROOMS.size():
		if not floor_art.ROOMS[index].has_point(player.position):
			continue
		if room != index:
			room = index
			hud.set_station(index)
		return

func _guard_defeated() -> void:
	remaining -= 1
	_update_objective()

func _update_objective() -> void:
	var count := "%d / %d" % [guards.size() - remaining, guards.size()]
	floor_art.set_exit_open(remaining == 0)
	hud.large_map.exit_open = remaining == 0
	if remaining > 0:
		hud.set_lesson(objective_title, "", count)
	else:
		hud.set_lesson("Выход открыт", exit_hint, count)

func _reset_encounter() -> void:
	_set_alert(false)
	_reset_player(spawn, Item.Kind.PISTOL)
	blaster.firing_enabled = true
	for spot in ammo_positions:
		blaster.spawn_item(Item.Kind.AMMO, spot, 0, 8)
	for guard in guards:
		guard.reset_guard()
	remaining = guards.size()
	room = -1
	_update_room()
	_update_objective()

func _restart_level() -> void:
	_reset_encounter()
	_resume()

func _continue() -> void:
	var destination := "res://scenes/warehouse.tscn" if next_scene.is_empty() else next_scene
	get_tree().change_scene_to_file.call_deferred(destination)
