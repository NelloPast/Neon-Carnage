extends CharacterBody2D

signal caught_player(by_shot: bool)
signal disabled(guard: CharacterBody2D)

const RunnerArt = preload("res://scripts/runner_art.gd")
const Sprites = preload("res://scripts/runner_sprites.gd")
const WeaponArt = preload("res://scripts/weapon_art.gd")
const Sound = preload("res://scripts/warehouse_sound.gd")

const PATROL_SPEED := 94.0
const CHASE_SPEED := 185.0
const KNIFE_CHASE_SPEED := 270.0
const NOTICE_RANGE := 200.0
const KNIFE_TRACK_RANGE := 248.0
const CONTACT_RANGE := 30.0
const SEARCH_TIME := 2.3
const GUN_RANGE := 305.0
const AIM_TIME := 0.57
const AIM_LOCK_TIME := 0.24
const GUN_COOLDOWN := 1.05
const TRACER_TIME := 0.12
const FALL_TIME := 0.26
const GUN_CAPACITY := 6

@export var route: PackedVector2Array
@export var has_pistol := false
@export var outfit: Sprites.Outfit = Sprites.Outfit.FLOOR_GUARD
@onready var body_shape := $CollisionShape2D as CollisionShape2D

var player: CharacterBody2D
var grid: AStarGrid2D
var is_alert := false
var disabled_by_hit := false
var engaged := true

var body_art: RunnerArt
var stride := 0.0
var weapon_layer: Node2D
var shoot_delay := 0.0
var windup := 0.0
var shot_direction := Vector2.RIGHT
var tracer_left := 0.0
var tracer_from := Vector2.ZERO
var tracer_to := Vector2.ZERO
var aim_end := Vector2.ZERO
var gun_rounds := 0
var gun_spare := 0
var drop_position := Vector2.ZERO
var fall_offset := Vector2.ZERO
var fall_time := 0.0
var home := Vector2.ZERO
var route_index := 0
var heading := Vector2.RIGHT
var last_seen := Vector2.ZERO
var search_left := 0.0
var repath_left := 0.0
var path := PackedVector2Array()
var next_step := 0

func _ready() -> void:
	body_art = RunnerArt.new()
	body_art.outfit = outfit
	body_art.fall_variant = get_index()
	add_child(body_art)
	weapon_layer = Node2D.new()
	weapon_layer.z_index = -1
	weapon_layer.scale = Vector2.ONE * Sprites.DISPLAY_SCALE
	weapon_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(weapon_layer)
	weapon_layer.draw.connect(_draw_weapon)
	set_process(false)
	_sync_art(0.0)

func setup(target: CharacterBody2D, navigation: AStarGrid2D) -> void:
	player = target
	grid = navigation
	home = global_position
	reset_guard()

func reset_guard() -> void:
	disabled_by_hit = false
	fall_time = 0.0
	gun_rounds = GUN_CAPACITY if has_pistol else 0
	gun_spare = GUN_CAPACITY if has_pistol else 0
	set_process(false)
	if body_art != null:
		body_art.set_fall(Vector2.ZERO, 0.0)
	set_engaged(true)
	global_position = home
	velocity = Vector2.ZERO
	route_index = 0
	heading = global_position.direction_to(route[0]) if not route.is_empty() else Vector2.RIGHT
	last_seen = home
	search_left = 0.0
	repath_left = 0.0
	path.clear()
	next_step = 0
	is_alert = false
	shoot_delay = 0.0
	windup = 0.0
	tracer_left = 0.0
	stride = 0.0
	_sync_art(0.0)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if player == null:
		return
	tracer_left = maxf(0.0, tracer_left - delta)
	shoot_delay = maxf(0.0, shoot_delay - delta)
	if has_pistol and gun_rounds == 0 and gun_spare > 0 and shoot_delay <= 0.0:
		gun_rounds = mini(GUN_CAPACITY, gun_spare)
		gun_spare -= gun_rounds
	var distance := global_position.distance_to(player.global_position)
	var sight_range := NOTICE_RANGE
	if has_pistol:
		sight_range = GUN_RANGE
	elif is_alert:
		sight_range = KNIFE_TRACK_RANGE
	var sees_player := distance <= sight_range and _clear_view()
	if (not has_pistol or gun_rounds + gun_spare == 0) and sees_player and distance <= CONTACT_RANGE:
		caught_player.emit(false)
		return
	if sees_player:
		last_seen = player.global_position
		search_left = SEARCH_TIME
	else:
		search_left = maxf(0.0, search_left - delta)
	var alert_now := search_left > 0.0
	if alert_now != is_alert:
		is_alert = alert_now
		repath_left = 0.0

	if has_pistol and gun_rounds > 0 and _update_pistol(delta, sees_player):
		return

	var destination := home
	if is_alert:
		destination = last_seen
	elif not route.is_empty():
		if global_position.distance_to(route[route_index]) < 17.0:
			route_index = (route_index + 1) % route.size()
			repath_left = 0.0
		destination = route[route_index]

	repath_left -= delta
	if repath_left <= 0.0:
		_find_path(destination)
		repath_left = 0.24
	var direction := _follow_path(destination, sees_player)
	var chase_speed := CHASE_SPEED if has_pistol else KNIFE_CHASE_SPEED
	var speed := chase_speed if is_alert else PATROL_SPEED
	velocity = velocity.move_toward(direction * speed, delta * 1600.0)
	move_and_slide()
	if not has_pistol and sees_player:
		for hit_index in get_slide_collision_count():
			if get_slide_collision(hit_index).get_collider() == player:
				caught_player.emit(false)
				return
	if direction.length_squared() > 0.0:
		heading = direction
	_sync_art(delta)
	queue_redraw()

func _update_pistol(delta: float, sees_player: bool) -> bool:
	if windup <= 0.0:
		if not sees_player or shoot_delay > 0.0:
			return false
		shot_direction = global_position.direction_to(player.global_position)
		windup = AIM_TIME
	if windup > AIM_LOCK_TIME and sees_player:
		shot_direction = global_position.direction_to(player.global_position)
	heading = shot_direction
	velocity = Vector2.ZERO
	move_and_slide()
	windup = maxf(0.0, windup - delta)
	if windup <= 0.0:
		_fire_pistol()
	else:
		aim_end = _shot_path().get("position", global_position + shot_direction * GUN_RANGE)
	_sync_art(delta)
	queue_redraw()
	return true

func _shot_path() -> Dictionary:
	var end := global_position + shot_direction * GUN_RANGE
	var query := PhysicsRayQueryParameters2D.create(global_position, end, 1, [get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(query)

func _fire_pistol() -> void:
	gun_rounds -= 1
	Sound.play(self, Sound.Cue.GUARD_PISTOL)
	shoot_delay = GUN_COOLDOWN
	var hit := _shot_path()
	tracer_to = hit.get("position", global_position + shot_direction * GUN_RANGE)
	var visual_direction := Sprites.snap_direction(shot_direction)
	var visual_muzzle := Sprites.weapon_offset(visual_direction) + WeaponArt.HELD_PISTOL_MUZZLE.rotated(visual_direction.angle())
	var muzzle := global_position + visual_muzzle * Sprites.DISPLAY_SCALE
	tracer_from = muzzle if global_position.distance_squared_to(tracer_to) > global_position.distance_squared_to(muzzle) else tracer_to
	tracer_left = TRACER_TIME
	if hit.get("collider") == player:
		caught_player.emit(true)

func _draw_weapon() -> void:
	if disabled_by_hit:
		return
	var direction := Sprites.snap_direction(heading)
	var sprite := WeaponArt.held_pistol() if has_pistol else WeaponArt.knife()
	var origin := WeaponArt.HELD_PISTOL_ORIGIN if has_pistol else Vector2(10.7, -4.8)
	var size := Vector2(sprite.get_size()) * (1.0 if has_pistol else WeaponArt.HELD_KNIFE_SCALE)
	weapon_layer.draw_set_transform(Sprites.weapon_offset(direction), direction.angle())
	weapon_layer.draw_texture_rect(sprite, Rect2(origin, size), false)

func _clear_view() -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, player.global_position, 1)
	query.exclude = [get_rid(), player.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _clear_knife_approach(motion: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body_shape.shape
	query.transform = body_shape.global_transform
	query.motion = motion
	query.collision_mask = collision_mask
	query.exclude = [get_rid(), player.get_rid()]
	return get_world_2d().direct_space_state.cast_motion(query)[0] == 1.0

func _find_path(destination: Vector2) -> void:
	var from := _nearest_cell(global_position)
	var to := _nearest_cell(destination)
	path = grid.get_point_path(from, to, true)
	next_step = 1 if path.size() > 1 else 0

func _nearest_cell(point: Vector2) -> Vector2i:
	var origin := Vector2i((point / grid.cell_size).round())
	var nearest := origin.clamp(grid.region.position, grid.region.end - Vector2i.ONE)
	var best := INF
	for y in range(nearest.y - 2, nearest.y + 3):
		for x in range(nearest.x - 2, nearest.x + 3):
			var cell := Vector2i(x, y)
			if not grid.region.has_point(cell) or grid.is_point_solid(cell):
				continue
			var distance := point.distance_squared_to(grid.get_point_position(cell))
			if distance < best:
				best = distance
				origin = cell
	return nearest if best == INF else origin

func _follow_path(destination: Vector2, sees_player: bool) -> Vector2:
	if sees_player:
		var offset := destination - global_position
		var distance := offset.length()
		var direct := offset.normalized()
		if has_pistol:
			if distance < 47.0:
				return direct
		elif _clear_knife_approach(offset):
			return direct
	while next_step < path.size() and global_position.distance_to(path[next_step]) < 9.0:
		next_step += 1
	if next_step < path.size():
		return global_position.direction_to(path[next_step])
	if global_position.distance_to(destination) > 5.0 and global_position.distance_to(destination) < 19.0:
		return global_position.direction_to(destination)
	return Vector2.ZERO

func set_engaged(enabled: bool) -> void:
	engaged = enabled
	if not enabled:
		windup = 0.0
		tracer_left = 0.0
	collision_layer = 2 if engaged and not disabled_by_hit else 0
	set_physics_process(engaged and not disabled_by_hit)
	_sync_art(0.0)
	queue_redraw()

func receive_melee() -> void:
	receive_shot()

func receive_shot() -> void:
	if not engaged or disabled_by_hit:
		return
	disabled_by_hit = true
	windup = 0.0
	tracer_left = 0.0
	is_alert = false
	velocity = Vector2.ZERO
	set_deferred("collision_layer", 0)
	set_physics_process(false)
	var away := player.global_position.direction_to(global_position) if player != null else -heading
	if away == Vector2.ZERO:
		away = -heading
	fall_offset = _floor_offset(away, 19.0)
	var loot_offset := _floor_offset(away.orthogonal(), 26.0)
	if loot_offset.length() < 10.0:
		loot_offset = _floor_offset(-away.orthogonal(), 26.0)
	drop_position = global_position + loot_offset
	fall_time = 0.0
	body_art.set_fall(fall_offset / Sprites.DISPLAY_SCALE, 0.0)
	_sync_art(0.0)
	queue_redraw()
	set_process(true)
	disabled.emit(self)

func _floor_offset(direction: Vector2, distance: float) -> Vector2:
	var exclusions: Array[RID] = [get_rid()]
	if player != null:
		exclusions.append(player.get_rid())
	var target := global_position + direction * distance
	var query := PhysicsRayQueryParameters2D.create(global_position, target, 1, exclusions)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return direction * distance
	var contact: Vector2 = hit.position
	return direction * maxf(0.0, global_position.distance_to(contact) - 6.0)

func _process(delta: float) -> void:
	fall_time = minf(FALL_TIME, fall_time + delta)
	body_art.set_fall(fall_offset / Sprites.DISPLAY_SCALE, fall_time / FALL_TIME)
	if fall_time >= FALL_TIME:
		Sound.play(self, Sound.Cue.FALL, fall_offset)
		set_process(false)

func _sync_art(delta: float) -> void:
	if body_art == null:
		return
	var motion := get_real_velocity() if engaged and not disabled_by_hit else Vector2.ZERO
	var pace := clampf(motion.length() / CHASE_SPEED, 0.0, 1.0)
	stride = fposmod(stride + motion.length() * delta * 0.095, TAU)
	var stance := Sprites.Stance.IDLE if disabled_by_hit else (Sprites.Stance.PISTOL if has_pistol else Sprites.Stance.KNIFE)
	body_art.set_pose(heading, motion, pace, stride, stance)
	body_art.set_guard_state(disabled_by_hit, not engaged)
	if weapon_layer != null:
		weapon_layer.queue_redraw()

func _draw() -> void:
	if windup > 0.0:
		var tint := Color("#ff816f")
		var strength := 0.72 if windup <= AIM_LOCK_TIME else 0.42
		var start := shot_direction * minf(22.0, global_position.distance_to(aim_end))
		draw_dashed_line(start, to_local(aim_end), Color(tint, strength), 2.0, 9.0)
	if tracer_left > 0.0:
		var flash := Color(Color("#ffbb82"), tracer_left / TRACER_TIME)
		draw_line(to_local(tracer_from), to_local(tracer_to), flash, 2.5)
		draw_rect(Rect2(to_local(tracer_from) - Vector2(4, 4), Vector2(8, 8)), flash)
	if is_alert:
		draw_rect(Rect2(-5, -35, 10, 16), Color("#352640"))
		draw_rect(Rect2(-1, -33, 3, 7), Color("#ffbb8a"))
		draw_rect(Rect2(-1, -24, 3, 2), Color("#ffbb8a"))
