extends CharacterBody2D

signal caught_player

const PATROL_SPEED := 86.0
const CHASE_SPEED := 170.0
const NOTICE_RANGE := 200.0
const CONTACT_RANGE := 30.0
const SEARCH_TIME := 2.3

@export var route: PackedVector2Array

var player: CharacterBody2D
var grid: AStarGrid2D
var is_alert := false

var home := Vector2.ZERO
var route_index := 0
var heading := Vector2.RIGHT
var last_seen := Vector2.ZERO
var search_left := 0.0
var repath_left := 0.0
var path := PackedVector2Array()
var next_step := 0

func setup(target: CharacterBody2D, navigation: AStarGrid2D) -> void:
	player = target
	grid = navigation
	home = global_position
	reset_guard()

func reset_guard() -> void:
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
	queue_redraw()

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var distance := global_position.distance_to(player.global_position)
	var sees_player := distance <= NOTICE_RANGE and _clear_view()
	if sees_player and distance <= CONTACT_RANGE:
		caught_player.emit()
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
	var speed := CHASE_SPEED if is_alert else PATROL_SPEED
	velocity = velocity.move_toward(direction * speed, delta * 1600.0)
	move_and_slide()
	if direction.length_squared() > 0.0:
		heading = direction
	queue_redraw()

func _clear_view() -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, player.global_position, 1)
	query.exclude = [get_rid(), player.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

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

func _follow_path(destination: Vector2, close_and_visible: bool) -> Vector2:
	if close_and_visible and global_position.distance_to(destination) < 47.0:
		return global_position.direction_to(destination)
	while next_step < path.size() and global_position.distance_to(path[next_step]) < 9.0:
		next_step += 1
	if next_step < path.size():
		return global_position.direction_to(path[next_step])
	if global_position.distance_to(destination) > 5.0 and global_position.distance_to(destination) < 19.0:
		return global_position.direction_to(destination)
	return Vector2.ZERO

func _draw() -> void:
	var accent := Color("#ff7b9e") if is_alert else Color("#f4bf73")
	draw_circle(Vector2(3, 5), 17, Color(0.02, 0.03, 0.08, 0.58))
	draw_arc(Vector2.ZERO, 17.5, 0.0, TAU, 32, Color(accent, 0.73), 1.5, true)
	draw_set_transform(Vector2.ZERO, heading.angle())
	draw_rect(Rect2(-10, -12, 18, 24), Color("#312338"))
	draw_rect(Rect2(-8, -10, 15, 20), Color("#a35d53"))
	draw_rect(Rect2(-8, -10, 4, 20), accent)
	draw_rect(Rect2(-3, -6, 14, 12), Color("#382339"))
	draw_rect(Rect2(5, -5, 6, 10), Color("#f6ccb2"))
	draw_set_transform(Vector2.ZERO)
	if is_alert:
		draw_rect(Rect2(-1.5, -32, 3, 8), accent)
		draw_rect(Rect2(-1.5, -22, 3, 3), accent)
