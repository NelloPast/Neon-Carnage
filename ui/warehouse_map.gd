extends Control

const MINT := Color("#c4e7ad")
const ROOM_COLOR := Color("#43344a")
const ACTIVE_COLOR := Color("#6c666a")

var bounds := Rect2()
var walls: Array[Rect2] = []
var rooms: Array[Rect2] = []
var player_position := Vector2.ZERO
var active_room := 0

func _draw() -> void:
	if bounds.size == Vector2.ZERO:
		return
	var ratio := minf((size.x - 2.0) / bounds.size.x, (size.y - 2.0) / bounds.size.y)
	var map_size := bounds.size * ratio
	var origin := (size - map_size) * 0.5
	draw_rect(Rect2(origin, map_size), Color("#33283e"))
	for i in rooms.size():
		var room := rooms[i]
		var area := Rect2(_plot(room.position, origin, ratio), room.size * ratio)
		draw_rect(area, ACTIVE_COLOR if i == active_room else ROOM_COLOR)
		if i == active_room:
			draw_rect(area.grow(-1.0), Color(MINT, 0.58), false, 1.0)
	for obstacle in walls:
		var pos := _plot(obstacle.get_center(), origin, ratio)
		var thickness := Vector2(maxf(1.0, obstacle.size.x * ratio), maxf(1.0, obstacle.size.y * ratio))
		draw_rect(Rect2(pos - thickness / 2, thickness), Color("#b89186"))
	if size.x >= 300.0:
		for i in rooms.size():
			var label := _plot(rooms[i].position, origin, ratio) + Vector2(9, 21)
			draw_string(ThemeDB.fallback_font, label, "%02d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, MINT)
	var point := _plot(player_position, origin, ratio)
	draw_circle(point, 5.0, Color("#101322"), true, -1.0, true)
	draw_circle(point, 3.0, MINT, true, -1.0, true)

func _plot(position_on_map: Vector2, origin: Vector2, ratio: float) -> Vector2:
	return origin + (position_on_map - bounds.position) * ratio
