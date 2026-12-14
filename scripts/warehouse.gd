extends "res://scripts/combat_level.gd"

const Blaster = preload("res://scripts/player_blaster.gd")
const Target = preload("res://scripts/range_target.gd")
const Gate = preload("res://scripts/training_gate.gd")
const Floor = preload("res://scripts/warehouse_floor.gd")

const STATION_COUNT := 4
const STARTS: Array[Vector2] = [
	Vector2(-1075, 101), Vector2(-633, 161), Vector2(-52, -169), Vector2(552, 126),
]

@onready var gates: Array[Gate] = [$Gates/Gate1 as Gate, $Gates/Gate2 as Gate, $Gates/Gate3 as Gate]

var basic_targets: Array[Target] = []
var cover_targets: Array[Target] = []
var patrol: Array[Guard] = []
var squad: Array[Guard] = []
var station := 0
var waiting_for_entry := false
var finish_left := 0.0
enum Basics { PICKUP, AIM, FIRE, RELOAD, DROP, RECOVER }

var basics := Basics.PICKUP
var aim_time := 0.0

func _ready() -> void:
	for node in $BasicTargets.get_children():
		basic_targets.append(node as Target)
	for node in $CoverTargets.get_children():
		cover_targets.append(node as Target)
	for target in basic_targets + cover_targets:
		target.hit.connect(_on_target_hit)

	for node in $Warmup.get_children():
		patrol.append(node as Guard)
	for node in $Squad.get_children():
		squad.append(node as Guard)
	var all_guards: Array[Guard] = patrol + squad
	_setup_combat(Floor.BOUNDS, Floor.ROOMS, all_guards)
	hud.large_map.gates = _solid_rects($Gates)
	hud.club_requested.connect(_open_club)
	_prepare_station(0)
	get_tree().paused = true
	hud.show_title()

func _process(delta: float) -> void:
	_update_combat_hud()
	if finish_left > 0.0:
		finish_left = maxf(0.0, finish_left - delta)
		if finish_left <= 0.0:
			Sound.play(player, Sound.Cue.COMPLETE)
			get_tree().paused = true
			hud.show_complete()
		return
	if waiting_for_entry:
		if player.position.x >= STARTS[station + 1].x - 12.0:
			_enter_station(station + 1)
		return

	if station == 0:
		_update_basics(delta)
	elif station >= 2:
		var under_pursuit := false
		for guard in _current_guards():
			under_pursuit = under_pursuit or guard.is_alert
		hud.set_guard_alert(under_pursuit)

func _update_basics(delta: float) -> void:
	match basics:
		Basics.PICKUP:
			if blaster.weapon == Item.Kind.PISTOL:
				basics = Basics.AIM
				basic_targets[1].set_active(true)
				hud.set_lesson("Наведи прицел", "Мышь · наведи прицел на среднюю мишень.", "0 / 3")
		Basics.AIM:
			var middle := basic_targets[1]
			var aligned := blaster.weapon == Item.Kind.PISTOL and blaster.aimed_body == middle and blaster.crosshair.distance_to(middle.global_position) < 25.0
			aim_time = aim_time + delta if aligned else 0.0
			if aim_time >= 0.20:
				basics = Basics.FIRE
				for target in basic_targets:
					target.set_active(true)
				blaster.firing_enabled = true
				_update_targets(basic_targets)
		Basics.RELOAD:
			if blaster.weapon == Item.Kind.PISTOL and blaster.rounds == Blaster.CAPACITY:
				basics = Basics.DROP
				hud.set_lesson("Брось оружие", "G · брось пистолет на пол.", "")
		Basics.DROP:
			if blaster.weapon == Item.Kind.UNARMED:
				basics = Basics.RECOVER
				hud.set_lesson("Верни пистолет", "E · подойди к оружию и подбери его.", "")
		Basics.RECOVER:
			if blaster.weapon == Item.Kind.PISTOL:
				_open_next("")

func _prepare_station(index: int) -> void:
	finish_left = 0.0
	_reset_player(STARTS[index], Item.Kind.KNIFE if index == 0 else Item.Kind.PISTOL)
	if index == 0:
		blaster.spawn_item(Item.Kind.PISTOL, Vector2(-988, 142), Blaster.CAPACITY, Blaster.STARTING_RESERVE)
		blaster.spawn_item(Item.Kind.AMMO, Vector2(-747, 307), 0, 12)
	if index <= 1:
		blaster.spawn_item(Item.Kind.AMMO, Vector2(-610, 104), 0, 12)
	if index <= 2:
		blaster.spawn_item(Item.Kind.AMMO, Vector2(-56, -236), 0, 12)
	blaster.spawn_item(Item.Kind.AMMO, Vector2(546, 186), 0, 12)
	for i in gates.size():
		gates[i].set_open(i < index)
	hud.large_map.open_gates = index
	if index <= 1:
		for target in cover_targets:
			target.reset()
	if index == 0:
		for target in basic_targets:
			target.reset()
	if index <= 2:
		for guard in patrol:
			guard.reset_guard()
			guard.set_engaged(false)
	for guard in squad:
		guard.reset_guard()
		guard.set_engaged(false)
	_enter_station(index)

func _enter_station(index: int) -> void:
	station = index
	waiting_for_entry = false
	hud.set_station(index)
	blaster.firing_enabled = index > 0
	match index:
		0:
			basics = Basics.PICKUP
			aim_time = 0.0
			hud.set_lesson("Найди пистолет", "WASD · подойди к оружию. E · поднять.", "")
		1:
			for target in cover_targets:
				target.set_active(true)
			_update_targets(cover_targets)
		2, 3:
			for guard in _current_guards():
				guard.set_engaged(true)
			_update_guards()

func _on_target_hit(target: StaticBody2D) -> void:
	if waiting_for_entry or station > 1:
		return
	var targets := basic_targets if station == 0 else cover_targets
	if target in targets:
		_update_targets(targets)

func _update_targets(targets: Array[Target]) -> void:
	var hits := 0
	for target in targets:
		if target.knocked_down:
			hits += 1
	var count := "%d / %d" % [hits, targets.size()]
	if hits == targets.size():
		if station == 0:
			basics = Basics.RELOAD
			hud.set_lesson("Перезаряди пистолет", "R · пополни магазин из запаса.", "")
		else:
			_open_next(count)
	elif station == 0:
		hud.set_lesson("Сбей три мишени", "ЛКМ · стреляй, когда прицел на мишени.", count)
	else:
		hud.set_lesson("Обойди перегородку", "Смени позицию, чтобы увидеть вторую мишень.", count)

func _guard_defeated() -> void:
	if station >= 2 and not waiting_for_entry:
		_update_guards()

func _update_guards() -> void:
	var guards := _current_guards()
	var hits := 0
	for guard in guards:
		if guard.disabled_by_hit:
			hits += 1
	var count := "%d / %d" % [hits, guards.size()]
	if hits == guards.size():
		if station == STATION_COUNT - 1:
			finish_left = Guard.FALL_TIME + 0.08
		else:
			_open_next(count)
	elif station == 2:
		hud.set_lesson("Останови патруль", "Стреляй на ходу и обходи укрытия.", count)
	else:
		hud.set_lesson("Разбери группу", "Красный прицел · уйди за укрытие.", count)

func _current_guards() -> Array[Guard]:
	return patrol if station == 2 else squad

func _open_next(count: String) -> void:
	waiting_for_entry = true
	gates[station].set_open(true)
	hud.large_map.open_gates = station + 1
	Sound.play(gates[station], Sound.Cue.GATE)
	hud.set_guard_alert(false)
	hud.set_lesson("Дверь открыта", "Войди в следующий зал через светящийся проход.", count)

func _reset_encounter() -> void:
	_prepare_station(station)

func _restart_level() -> void:
	_prepare_station(0)
	_resume()

func _open_club() -> void:
	get_tree().change_scene_to_file.call_deferred("res://scenes/club.tscn")
