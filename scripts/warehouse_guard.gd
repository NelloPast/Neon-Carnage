extends CharacterBody2D

signal caught_player(by_shot: bool)
signal disabled(guard: CharacterBody2D)

const RunnerArt = preload("res://scripts/runner_art.gd")
const Sprites = preload("res://scripts/runner_sprites.gd")
const Item = preload("res://scripts/ground_pickup.gd")
const Sound = preload("res://scripts/warehouse_sound.gd")
const ShotEffect = preload("res://scripts/gunfire_effect.gd")

const PATROL_SPEED := 94.0
const CHASE_SPEED := 185.0
const KNIFE_CHASE_SPEED := 270.0
const NOTICE_RANGE := 200.0
const KNIFE_TRACK_RANGE := 248.0
const FLAME_WINDUP := 0.85
const CONTACT_RANGE := 30.0
const SEARCH_TIME := 2.3
const GUN_RANGE := 305.0
const AIM_TIME := 0.57
const AIM_LOCK_TIME := 0.24
const GUN_COOLDOWN := 1.05
const RECOIL_VISUAL_TIME := 0.12
const FALL_TIME := 0.26
const BURST_SHOTS := 3
const BURST_INTERVAL := 0.095
const ALERT_SPEED_SCALE := 1.12
const ALERT_AIM_SCALE := 0.80
const ALERT_VIEW_SCALE := 1.12
const SHOT_SEARCH_TIME := 4.5

@export var route: PackedVector2Array
@export var has_pistol := false
@export var weapon := Item.Kind.KNIFE
@export var outfit: Sprites.Outfit = Sprites.Outfit.FLOOR_GUARD
@export var complexion := Sprites.Complexion.OUTFIT_DEFAULT
@export_range(1, 3) var hits_to_defeat := 1
@onready var body_shape := $CollisionShape2D as CollisionShape2D

var player: CharacterBody2D
var grid: AStarGrid2D
var is_alert := false
var disabled_by_hit := false
var hits_left := 1
var hit_flash := 0.0
var engaged := true
var aggressive := false

var body_art: RunnerArt
var stride := 0.0
var weapon_layer: Node2D
var shoot_delay := 0.0
var burst_left := 0
var windup := 0.0
var shot_direction := Vector2.RIGHT
var recoil_left := 0.0
var aim_end := Vector2.ZERO
var flame_edge := PackedVector2Array()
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
	hits_left = hits_to_defeat
	body_art = RunnerArt.new()
	body_art.outfit = outfit
	body_art.complexion = complexion
	body_art.fall_variant = get_index()
	add_child(body_art)
	weapon_layer = Node2D.new()
	weapon_layer.z_index = -1
	weapon_layer.scale = Vector2.ONE * Sprites.DISPLAY_SCALE
	weapon_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(weapon_layer)
	weapon_layer.draw.connect(_draw_weapon)
	if hits_to_defeat > 1:
		body_art.scale *= 1.24
		weapon_layer.scale *= 1.24
	set_process(false)
	_sync_art(0.0)

func setup(target: CharacterBody2D, navigation: AStarGrid2D) -> void:
	player = target
	grid = navigation
	home = global_position
	reset_guard()

func weapon_kind() -> Item.Kind:
	return Item.Kind.PISTOL if has_pistol and weapon == Item.Kind.KNIFE else weapon

func investigate_shot(origin: Vector2) -> void:
	if not engaged or disabled_by_hit:
		return
	if search_left <= 0.0 or last_seen.distance_squared_to(origin) >= 24.0 * 24.0:
		repath_left = 0.0
	last_seen = origin
	search_left = SHOT_SEARCH_TIME

func reset_guard() -> void:
	disabled_by_hit = false
	hits_left = hits_to_defeat
	hit_flash = 0.0
	fall_time = 0.0
	gun_rounds = Item.capacity_for(weapon_kind())
	gun_spare = gun_rounds
	set_process(false)
	if body_art != null:
		body_art.modulate = Color.WHITE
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
	burst_left = 0
	windup = 0.0
	recoil_left = 0.0
	stride = 0.0
	_sync_art(0.0)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if player == null:
		return
	recoil_left = maxf(0.0, recoil_left - delta)
	if hit_flash > 0.0:
		hit_flash = maxf(0.0, hit_flash - delta)
		if hit_flash == 0.0:
			body_art.modulate = Color.WHITE
	shoot_delay = maxf(0.0, shoot_delay - delta)
	var capacity := Item.capacity_for(weapon_kind())
	var has_gun := capacity > 0
	if has_gun and gun_rounds == 0 and gun_spare > 0 and shoot_delay <= 0.0:
		gun_rounds = mini(capacity, gun_spare)
		gun_spare -= gun_rounds
	var distance := global_position.distance_to(player.global_position)
	var sight_range := NOTICE_RANGE
	if has_gun:
		sight_range = GUN_RANGE
	elif is_alert:
		sight_range = KNIFE_TRACK_RANGE
	if aggressive:
		sight_range *= ALERT_VIEW_SCALE
	var sees_player := distance <= sight_range and _clear_view()
	if (not has_gun or gun_rounds + gun_spare == 0) and sees_player and distance <= CONTACT_RANGE:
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

	if has_gun and gun_rounds > 0 and _update_gun(delta, sees_player and distance <= _gun_range()):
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
	var chase_speed := CHASE_SPEED if has_gun else KNIFE_CHASE_SPEED
	var speed := chase_speed if is_alert else PATROL_SPEED
	if aggressive:
		speed *= ALERT_SPEED_SCALE
	if hits_to_defeat > 1:
		speed *= 0.78
	velocity = velocity.move_toward(direction * speed, delta * 1600.0)
	move_and_slide()
	if not has_gun and sees_player:
		for hit_index in get_slide_collision_count():
			if get_slide_collision(hit_index).get_collider() == player:
				caught_player.emit(false)
				return
	if direction.length_squared() > 0.0:
		heading = direction
	_sync_art(delta)
	queue_redraw()

func _update_gun(delta: float, sees_player: bool) -> bool:
	if burst_left > 0:
		if shoot_delay <= 0.0:
			_fire_gun()
		queue_redraw()
		return true
	var aim_scale := ALERT_AIM_SCALE if aggressive else 1.0
	if windup <= 0.0:
		if not sees_player or shoot_delay > 0.0:
			return false
		shot_direction = global_position.direction_to(player.global_position)
		match weapon_kind():
			Item.Kind.FLAMER: windup = FLAME_WINDUP
			Item.Kind.MICRO_SMG: windup = 0.49
			Item.Kind.SHOTGUN: windup = 0.72
			_: windup = AIM_TIME
		windup *= aim_scale
	var lock_time := 0.4 if weapon_kind() == Item.Kind.FLAMER else AIM_LOCK_TIME * aim_scale
	if windup > lock_time and sees_player:
		shot_direction = global_position.direction_to(player.global_position)
	heading = shot_direction
	velocity = Vector2.ZERO
	move_and_slide()
	windup = maxf(0.0, windup - delta)
	if windup <= 0.0:
		if weapon_kind() == Item.Kind.MICRO_SMG:
			burst_left = mini(BURST_SHOTS, gun_rounds)
		elif weapon_kind() == Item.Kind.FLAMER:
			burst_left = mini(5, gun_rounds)
		_fire_gun()
	elif weapon_kind() == Item.Kind.FLAMER:
		flame_edge.clear()
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position, 1, [get_rid(), player.get_rid()])
		for i in Item.Jet.RAYS:
			var ray := shot_direction.rotated(Item.Jet.ray_angle(i))
			query.to = global_position + ray * Item.Jet.REACH
			var wall := get_world_2d().direct_space_state.intersect_ray(query)
			flame_edge.append(to_local(wall.get("position", query.to)))
	else:
		aim_end = _shot_path(shot_direction).get("position", global_position + shot_direction * _gun_range())
	_sync_art(delta)
	queue_redraw()
	return true

func _gun_range() -> float:
	match weapon_kind():
		Item.Kind.MICRO_SMG: return 282.0
		Item.Kind.SHOTGUN: return 236.0
		Item.Kind.FLAMER: return Item.Jet.REACH
	return GUN_RANGE

func _shot_path(direction: Vector2) -> Dictionary:
	var end := global_position + direction * _gun_range()
	var query := PhysicsRayQueryParameters2D.create(global_position, end, 1, [get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(query)

func _fire_gun() -> void:
	var equipped := weapon_kind()
	var direction := shot_direction
	gun_rounds -= 1
	if equipped == Item.Kind.FLAMER:
		burst_left -= 1
		shoot_delay = 0.14 if burst_left > 0 else 1.15
		if Item.Jet.cast(self, direction, player):
			caught_player.emit(false)
		return
	Sound.play(self, Item.fire_cue(equipped, true))
	shoot_delay = GUN_COOLDOWN
	match equipped:
		Item.Kind.MICRO_SMG:
			direction = direction.rotated(float(BURST_SHOTS - burst_left - 1) * 0.062)
			burst_left -= 1
			shoot_delay = BURST_INTERVAL if burst_left > 0 else 1.18
		Item.Kind.SHOTGUN:
			shoot_delay = 1.43
	var hit := _shot_path(direction)
	var endpoint: Vector2 = hit.get("position", global_position + direction * _gun_range())
	var visual_direction := Sprites.snap_direction(shot_direction)
	var visual_muzzle := Sprites.weapon_offset(visual_direction) + Item.muzzle(equipped).rotated(visual_direction.angle())
	var muzzle := global_position + visual_muzzle * weapon_layer.scale.x
	if global_position.distance_squared_to(endpoint) < global_position.distance_squared_to(muzzle):
		muzzle = endpoint
	var effect := ShotEffect.spawn(self, muzzle, visual_direction, equipped, true)
	recoil_left = RECOIL_VISUAL_TIME
	var caught: bool = hit.get("collider") == player
	effect.add_ray(endpoint, hit, caught)
	if equipped == Item.Kind.SHOTGUN:
		for angle in Item.SHOTGUN_SIDE_RAYS:
			var pellet := direction.rotated(angle)
			var pellet_hit := _shot_path(pellet)
			var pellet_caught: bool = pellet_hit.get("collider") == player
			effect.add_ray(pellet_hit.get("position", global_position + pellet * _gun_range()), pellet_hit, pellet_caught)
			caught = caught or pellet_caught
	if caught:
		caught_player.emit(true)

func _draw_weapon() -> void:
	if disabled_by_hit:
		return
	var direction := Sprites.snap_direction(heading)
	var equipped := weapon_kind()
	var sprite := Item.held_texture(equipped)
	var origin := Item.held_origin(equipped)
	var size := Vector2(sprite.get_size()) * Item.held_scale(equipped)
	var kick := recoil_left / RECOIL_VISUAL_TIME
	var grip := Sprites.weapon_grip(Item.stance_for(equipped))
	var anchor := Sprites.weapon_offset(direction) + grip.rotated(direction.angle())
	var tilt := -0.10 * kick
	anchor -= direction * (3.0 if equipped == Item.Kind.SHOTGUN else 1.8) * kick
	weapon_layer.draw_set_transform(anchor, direction.angle() + tilt)
	weapon_layer.draw_texture_rect(sprite, Rect2(origin - grip, size), false)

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
		if Item.is_firearm(weapon_kind()):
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
		burst_left = 0
		recoil_left = 0.0
	collision_layer = 2 if engaged and not disabled_by_hit else 0
	set_physics_process(engaged and not disabled_by_hit)
	_sync_art(0.0)
	queue_redraw()

func receive_melee() -> void:
	receive_shot()

func receive_shot() -> bool:
	if not engaged or disabled_by_hit:
		return false
	hits_left -= 1
	if hits_left > 0:
		hit_flash = 0.13
		body_art.modulate = Color("#ffaaa1")
		if player != null:
			investigate_shot(player.global_position)
		queue_redraw()
		return true
	body_art.modulate = Color.WHITE
	disabled_by_hit = true
	windup = 0.0
	burst_left = 0
	recoil_left = 0.0
	is_alert = false
	velocity = Vector2.ZERO
	set_deferred("collision_layer", 0)
	set_physics_process(false)
	var away := player.global_position.direction_to(global_position) if player != null else -heading
	if away == Vector2.ZERO:
		away = -heading
	fall_offset = _choose_fall(away)
	drop_position = global_position + _choose_drop(fall_offset.normalized())
	fall_time = 0.0
	body_art.set_fall(fall_offset / body_art.scale.x, 0.0)
	_sync_art(0.0)
	queue_redraw()
	set_process(true)
	disabled.emit(self)
	return true

func _choose_fall(away: Vector2) -> Vector2:
	# Test the whole prone sprite, including the larger guards.
	var shape := RectangleShape2D.new()
	var frame := RunnerArt.Prone.frame(outfit, body_art.fall_variant % RunnerArt.Prone.POSES.size(), complexion)
	shape.size = frame.get_size() * Sprites.PIXEL_SIZE * body_art.scale.x
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 1
	query.exclude = [get_rid(), player.get_rid()]
	var space := get_world_2d().direct_space_state
	for turn in [0, 1, -1, 2, -2, 3, -3, 4]:
		var angle := snappedf(away.angle(), TAU / 16.0) + float(turn) * PI / 4.0
		var direction := Vector2.from_angle(angle)
		for travel in [19.0, 30.0, 6.0]:
			var offset := direction * float(travel)
			query.transform = Transform2D(angle, global_position + offset)
			if space.intersect_shape(query, 1).is_empty():
				return offset
	return away * 3.0

func _choose_drop(direction: Vector2) -> Vector2:
	var shape := CircleShape2D.new()
	shape.radius = Item.held_texture(weapon_kind()).get_width() * Item.held_scale(weapon_kind()) * Sprites.DISPLAY_SCALE * 0.5
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 1
	query.exclude = [get_rid(), player.get_rid()]
	var space := get_world_2d().direct_space_state
	for turn in [2, -2, 3, -3, 4, 1, -1, 0]:
		var offset := direction.rotated(float(turn) * PI / 4.0) * 32.0
		query.transform = Transform2D(0.0, global_position + offset)
		if space.intersect_shape(query, 1).is_empty():
			return offset
	return Vector2.ZERO

func _process(delta: float) -> void:
	fall_time = minf(FALL_TIME, fall_time + delta)
	body_art.set_fall(fall_offset / body_art.scale.x, fall_time / FALL_TIME)
	if fall_time >= FALL_TIME:
		Sound.play(self, Sound.Cue.FALL, fall_offset)
		set_process(false)

func _sync_art(delta: float) -> void:
	if body_art == null:
		return
	var motion := get_real_velocity() if engaged and not disabled_by_hit else Vector2.ZERO
	var pace := clampf(motion.length() / CHASE_SPEED, 0.0, 1.0)
	stride = fposmod(stride + motion.length() * delta * 0.095, TAU)
	var stance := Sprites.Stance.IDLE if disabled_by_hit else Item.stance_for(weapon_kind())
	body_art.set_pose(heading, motion, pace, stride, stance)
	body_art.set_guard_state(disabled_by_hit, not engaged)
	if weapon_layer != null:
		weapon_layer.queue_redraw()

func _draw() -> void:
	if hits_to_defeat > 1 and engaged and not disabled_by_hit:
		draw_rect(Rect2(-13, -35, 26, 8), Color("#241b31"))
		for i in hits_to_defeat:
			var pip := Color("#ffd086") if i < hits_left else Color("#5e4d60")
			draw_rect(Rect2(-10 + 7 * i, -33, 6, 4), pip)
	if windup > 0.0 and weapon_kind() == Item.Kind.FLAMER:
		var tint := Color("#ffb039") if windup > 0.4 else Color("#ff603e")
		if flame_edge.size() >= 2:
			for tip in [flame_edge[0], flame_edge[-1]]:
				draw_dashed_line(tip.limit_length(32), tip, tint, 2, 7)
			draw_polyline(flame_edge, tint, 2)
	elif windup > 0.0:
		var tint := Color("#ff816f")
		var strength := 0.72 if windup <= AIM_LOCK_TIME else 0.42
		var start := shot_direction * minf(22.0, global_position.distance_to(aim_end))
		draw_dashed_line(start, to_local(aim_end), Color(tint, strength), 2.0, 9.0)
	if is_alert:
		var top := -53 if hits_to_defeat > 1 else -35
		draw_rect(Rect2(-5, top, 10, 16), Color("#352640"))
		draw_rect(Rect2(-1, top + 2, 3, 7), Color("#ffbb8a"))
		draw_rect(Rect2(-1, top + 11, 3, 2), Color("#ffbb8a"))
