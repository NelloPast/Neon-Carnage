@tool
extends StaticBody2D

enum Kind { WALL, CRATES, SHELVES, BENCH, CAR, LOCKERS, DESK }

@export var kind := Kind.WALL:
	set(value):
		kind = value
		queue_redraw()

func _draw() -> void:
	var collider := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collider == null or not collider.shape is RectangleShape2D:
		return
	var face := collider.shape.get_rect()
	draw_rect(Rect2(face.position + Vector2(6, 8), face.size), Color("#22203990"))
	if kind == Kind.CAR:
		_car(face)
		return
	draw_rect(face, Color("#20283c"))
	var trim := face.grow(-3)
	var palette: Array[Color] = [
		Color("#796c7c"), Color("#9b7663"), Color("#626966"), Color("#775666"),
		Color("#46566a"), Color("#555e6f"), Color("#8b5361"),
	]
	draw_rect(trim, palette[kind])
	draw_rect(Rect2(trim.position, Vector2(trim.size.x, 3)), palette[kind].lightened(0.34))
	match kind:
		Kind.WALL:
			if trim.size.x > trim.size.y:
				for x in range(int(trim.position.x) + 36, int(trim.end.x), 64):
					draw_rect(Rect2(x, trim.position.y + 4, 2, trim.size.y - 8), Color("#4b5a72"))
			else:
				for y in range(int(trim.position.y) + 32, int(trim.end.y), 64):
					draw_rect(Rect2(trim.position.x + 3, y, trim.size.x - 6, 2), Color("#4b5a72"))
		Kind.CRATES, Kind.SHELVES, Kind.LOCKERS:
			_storage(trim, palette[kind])
		Kind.BENCH, Kind.DESK:
			draw_rect(trim.grow(-9), Color("#403d56"))
			draw_rect(Rect2(trim.position + Vector2(16, 14), Vector2(23, 12)), Color("#ecd2a2"))
			draw_rect(Rect2(trim.get_center() + Vector2(9, -10), Vector2(31, 16)), Color("#726f84"))
			draw_rect(Rect2(trim.end - Vector2(30, 25), Vector2(14, 11)), Color("#cba477"))

func _storage(area: Rect2, base: Color) -> void:
	var columns := maxi(2, floori(area.size.x / 47.0))
	var width := area.size.x / columns
	for i in columns:
		var door := Rect2(area.position + Vector2(i * width + 2.0, 5), Vector2(width - 4.0, area.size.y - 10))
		draw_rect(door, base.darkened(0.20))
		draw_rect(door.grow(-3), base)
		draw_rect(Rect2(door.end - Vector2(12, 14), Vector2(7, 4)), Color("#d6b68b"))
		if kind == Kind.SHELVES:
			draw_rect(Rect2(door.position.x + 2, door.get_center().y, door.size.x - 4, 3), Color("#343d49"))

func _car(area: Rect2) -> void:
	var top := area.grow(-4)
	draw_rect(area.grow(-1), Color("#252336"))
	draw_rect(Rect2(top.position + Vector2(0, 4), top.size - Vector2(0, 8)), Color("#966578"))
	draw_rect(Rect2(top.position + Vector2(22, 1), Vector2(top.size.x - 44, top.size.y - 2)), Color("#b17a89"))
	var cabin := Rect2(top.position.x + top.size.x * 0.30, top.position.y + 4, top.size.x * 0.39, top.size.y - 8)
	draw_rect(cabin, Color("#2a394d"))
	draw_rect(cabin.grow(-4), Color("#688191"))
	draw_rect(Rect2(cabin.position.x + 8, cabin.position.y + 3, cabin.size.x - 22, cabin.size.y - 6), Color("#9e6576"))
	for y in [top.position.y + 7, top.end.y - 10]:
		draw_rect(Rect2(top.end.x - 8, y, 5, 3), Color("#f1daae"))
		draw_rect(Rect2(top.position.x + 3, y, 5, 3), Color("#ee8a93"))
