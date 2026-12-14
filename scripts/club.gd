extends "res://scripts/combat_level.gd"

const Floor = preload("res://scripts/club_floor.gd")
const SPAWN := Vector2(-1049, 850)
const AMMO: Array[Vector2] = [
	Vector2(-1058, 77), Vector2(-557, -597), Vector2(84, 526), Vector2(616, 318),
]

@onready var floor_art := $Floor as Floor

var guards: Array[Guard] = []
var room := -1
var remaining := 0

func _ready() -> void:
	for node in $Guards.get_children():
		var guard := node as Guard
		guard.aggressive = true
		guards.append(guard)
	_setup_combat(Floor.BOUNDS, Floor.ROOMS, guards, "КЛУБ «КОНТУР»")
	hud.large_map.passages = Floor.PASSAGES
	hud.large_map.exit_position = Floor.EXIT
	hud.menu_requested.connect(_open_menu)
	_restart_level()

func _process(_delta: float) -> void:
	_update_combat_hud()
	_update_room()
	if remaining == 0 and player.position.distance_squared_to(Floor.EXIT) <= 46.0 * 46.0:
		Sound.play(player, Sound.Cue.COMPLETE)
		get_tree().paused = true
		hud.show_club_complete()
		return
	var alerted := false
	for guard in guards:
		alerted = alerted or guard.is_alert
	hud.set_guard_alert(alerted)

func _update_room() -> void:
	for index in Floor.ROOMS.size():
		if not Floor.ROOMS[index].has_point(player.position):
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
		hud.set_lesson("Зачисти клуб", "", count)
	else:
		hud.set_lesson("Служебный выход", "Ищи зелёную дверь в правом нижнем углу.", count)

func _reset_encounter() -> void:
	_reset_player(SPAWN, Item.Kind.PISTOL)
	blaster.firing_enabled = true
	for location in AMMO:
		blaster.spawn_item(Item.Kind.AMMO, location, 0, 8)
	for guard in guards:
		guard.reset_guard()
	remaining = guards.size()
	room = -1
	_update_room()
	_update_objective()

func _restart_level() -> void:
	_reset_encounter()
	_resume()

func _open_menu() -> void:
	get_tree().change_scene_to_file.call_deferred("res://scenes/warehouse.tscn")
