extends Control

const INK := Color("#211a2d")
const FLOOR := Color("#514359")
const ACTIVE_FLOOR := Color("#586866")
const WALL := Color("#c7b2c4")
const COVER := Color("#918097")
const MINT := Color("#b4ebc9")
const CLOSED := Color("#ff9d99")

var bounds := Rect2()
var walls: Array[Rect2] = []
var cover: Array[Rect2] = []
var rooms: Array[Rect2] = []
var passages: Array[Rect2] = []
var gates: Array[Rect2] = []
var open_gates := 0
var player_position := Vector2.ZERO
var active_room := 0
var show_player := true
var exit_position := Vector2.INF
var exit_open := false

func _draw() -> void:
	if not bounds.has_area() or size.x <= 16.0 or size.y <= 16.0:
		return
	var available := size - Vector2(16.0, 16.0)
	var ratio := minf(available.x / bounds.size.x, available.y / bounds.size.y)
	var origin := (size - bounds.size * ratio) * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	for i in rooms.size():
		var active := show_player and i == active_room
		draw_rect(_project(rooms[i], origin, ratio), ACTIVE_FLOOR if active else FLOOR)
	for passage in passages:
		draw_rect(_project(passage, origin, ratio), FLOOR)
	for i in gates.size():
		var gate_tint := FLOOR
		if show_player:
			gate_tint = ACTIVE_FLOOR if i < open_gates else CLOSED
		draw_rect(_project(gates[i], origin, ratio), gate_tint)
	for obstacle in cover:
		draw_rect(_project(obstacle, origin, ratio), COVER)
	for wall in walls:
		draw_rect(_project(wall, origin, ratio), WALL)
	if exit_position.is_finite():
		var point := _project(Rect2(exit_position, Vector2.ZERO), origin, ratio).position
		draw_rect(Rect2(point - Vector2(5, 3), Vector2(10, 6)), MINT if exit_open else CLOSED)
	if show_player:
		var point := _project(Rect2(player_position, Vector2.ZERO), origin, ratio).position
		draw_circle(point, 5.0, INK, true, -1.0, true)
		draw_circle(point, 3.0, MINT, true, -1.0, true)

func _project(area: Rect2, origin: Vector2, ratio: float) -> Rect2:
	return Rect2(origin + (area.position - bounds.position) * ratio, area.size * ratio)
