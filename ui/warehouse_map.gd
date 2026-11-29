extends Control

const MINT := Color("#91f7df")
const PINK := Color("#ff8bb1")
const ROOM_COLOR := Color("#222f43")

var bounds := Rect2()
var walls: Array[Rect2] = []
var targets: Array[Vector2] = []
var player_position := Vector2.ZERO
var checkpoint := 0
var show_player := true

func _draw() -> void:
	if bounds.size == Vector2.ZERO:
		return
	var scale_to_fit := minf((size.x - 2.0) / bounds.size.x, (size.y - 2.0) / bounds.size.y)
	var map_size := bounds.size * scale_to_fit
	var origin := (size - map_size) * 0.5
	draw_rect(Rect2(origin, map_size), Color("#121a29"))
	for center in [Vector2(-530, -505), Vector2(530, -505), Vector2(-555, 475), Vector2(555, 475)]:
		var room_size := Vector2(395, 310) * scale_to_fit
		draw_rect(Rect2(_plot(center, origin, scale_to_fit) - room_size / 2, room_size), ROOM_COLOR)
	for x in range(-800, 801, 200):
		draw_line(_plot(Vector2(x, -700), origin, scale_to_fit), _plot(Vector2(x, 700), origin, scale_to_fit), Color("#253047"))
	for y in range(-600, 601, 200):
		draw_line(_plot(Vector2(-1000, y), origin, scale_to_fit), _plot(Vector2(1000, y), origin, scale_to_fit), Color("#253047"))
	for wall in walls:
		var pos := _plot(wall.get_center(), origin, scale_to_fit)
		var thickness := Vector2(maxf(1.0, wall.size.x * scale_to_fit), maxf(1.0, wall.size.y * scale_to_fit))
		draw_rect(Rect2(pos - thickness / 2, thickness), Color("#7592a0"))
	for i in targets.size():
		var point := _plot(targets[i], origin, scale_to_fit)
		var color := Color("#789f9f") if i < checkpoint else Color("#46536d")
		if i == checkpoint:
			color = PINK
			draw_arc(point, 7, 0.0, TAU, 20, Color(PINK, 0.52), 1.0, true)
		draw_circle(point, 2.8 if i == checkpoint else 2.0, color, true, -1.0, true)
	if show_player:
		var point := _plot(player_position, origin, scale_to_fit)
		draw_circle(point, 5.0, Color("#101322"), true, -1.0, true)
		draw_circle(point, 3.0, MINT, true, -1.0, true)

func _plot(position_on_map: Vector2, origin: Vector2, scale_to_fit: float) -> Vector2:
	return origin + (position_on_map - bounds.position) * scale_to_fit
