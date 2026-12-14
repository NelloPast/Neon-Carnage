extends Node2D

const Guard = preload("res://scripts/warehouse_guard.gd")
const Item = preload("res://scripts/ground_pickup.gd")
const Sound = preload("res://scripts/warehouse_sound.gd")
const Player = preload("res://scenes/player.gd")

@onready var player := $Player as Player
@onready var hud = $HUD
@onready var camera := player.camera
@onready var blaster := player.blaster

func _setup_combat(bounds: Rect2, rooms: Array[Rect2], guards: Array[Guard], location := "ПОЛИГОН") -> void:
	blaster.drops = $Pickups
	camera.limit_left = int(bounds.position.x)
	camera.limit_top = int(bounds.position.y)
	camera.limit_right = int(bounds.end.x)
	camera.limit_bottom = int(bounds.end.y)
	var walls := _solid_rects($Walls)
	var cover := _solid_rects($Cover)
	var navigation := _build_navigation(bounds, walls + cover)
	for guard in guards:
		guard.setup(player, navigation)
		guard.caught_player.connect(_on_player_caught)
		guard.disabled.connect(_on_guard_disabled)
	blaster.shot_fired.connect(_on_player_shot.bind(guards))
	hud.setup(bounds, walls, cover, rooms, location)
	hud.start_requested.connect(_resume)
	hud.resume_requested.connect(_resume)
	hud.restart_requested.connect(_restart_level)
	hud.quit_requested.connect(get_tree().quit)
	hud.pause_requested.connect(_pause)
	player.respawn_wait_changed.connect(hud.set_respawn_wait)

func _update_combat_hud() -> void:
	hud.set_player(player.position)
	hud.set_equipment(blaster.weapon, blaster.rounds, blaster.reserve, blaster.reload_left, blaster.nearby_item())

func _reset_player(spawn: Vector2, loadout: Item.Kind) -> void:
	player.clear_respawn_wait()
	player.reset_camera_kick()
	for effect in get_tree().get_nodes_in_group(&"gunfire_effect"):
		effect.queue_free()
	for item in $Pickups.get_children():
		item.queue_free()
	blaster.reset_loadout(loadout)
	player.position = spawn
	player.velocity = Vector2.ZERO
	camera.position = Vector2.ZERO
	camera.reset_smoothing()
	hud.set_player(player.position)

func _on_guard_disabled(body: CharacterBody2D) -> void:
	var guard := body as Guard
	blaster.spawn_item(guard.weapon_kind(), guard.drop_position, guard.gun_rounds, guard.gun_spare, true)
	_guard_defeated()

func _on_player_shot(origin: Vector2, hearing_radius: float, guards: Array[Guard]) -> void:
	var radius_squared := hearing_radius * hearing_radius
	for guard in guards:
		if guard.global_position.distance_squared_to(origin) <= radius_squared:
			guard.investigate_shot(origin)

func _on_player_caught(_by_shot: bool) -> void:
	if get_tree().paused:
		return
	Sound.play(player, Sound.Cue.CAUGHT)
	get_tree().paused = true
	_respawn.call_deferred()

func _respawn() -> void:
	_reset_encounter()
	hud.set_equipment(blaster.weapon, blaster.rounds, blaster.reserve, blaster.reload_left, null)
	hud.show_play()
	hud.flash_respawn()
	player.wait_for_first_action()

func _pause() -> void:
	blaster.clear_requests()
	player.reset_camera_kick()
	player.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().paused = true
	hud.show_pause()

func _resume() -> void:
	hud.show_play()
	if player.waiting_for_action:
		player.wait_for_first_action()
	else:
		get_tree().paused = false

func _guard_defeated() -> void:
	pass

func _reset_encounter() -> void:
	pass

func _restart_level() -> void:
	pass

func _solid_rects(group: Node2D) -> Array[Rect2]:
	var areas: Array[Rect2] = []
	for body in group.get_children():
		var collider := body.get_node("CollisionShape2D") as CollisionShape2D
		var shape_transform := global_transform.affine_inverse() * collider.global_transform
		var area := shape_transform * collider.shape.get_rect()
		areas.append(area)
	return areas

func _build_navigation(bounds: Rect2, solids: Array[Rect2]) -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	grid.cell_size = Vector2(24, 24)
	var start := Vector2i((bounds.position / grid.cell_size).ceil())
	var end := Vector2i((bounds.end / grid.cell_size).floor()) + Vector2i.ONE
	grid.region = Rect2i(start, end - start)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for solid in solids:
		var area := solid.grow(15.0)
		var first := Vector2i((area.position / grid.cell_size).ceil()).max(start)
		var last := Vector2i((area.end / grid.cell_size).floor()).min(end - Vector2i.ONE)
		for y in range(first.y, last.y + 1):
			for x in range(first.x, last.x + 1):
				grid.set_point_solid(Vector2i(x, y))
	return grid
