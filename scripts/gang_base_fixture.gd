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
				for x in range(int(trim.position.x) + 36, int(trim.end.x) - 5, 64):
					draw_rect(Rect2(x, trim.position.y + 4, 2, trim.size.y - 8), Color("#4b5a72"))
			else:
				for y in range(int(trim.position.y) + 32, int(trim.end.y) - 5, 64):
					draw_rect(Rect2(trim.position.x + 3, y, trim.size.x - 6, 2), Color("#4b5a72"))
		Kind.CRATES:
			_crates(trim)
		Kind.SHELVES, Kind.LOCKERS:
			_storage(trim, palette[kind])
		Kind.DESK:
			_office(trim)
		Kind.BENCH:
			draw_rect(trim.grow(-9), Color("#403d56"))
			var surface := trim.grow(-12)
			var left := surface.position.x + 5
			draw_rect(Rect2(left, -6, 22, 12), Color("#ecd2a2"))
			draw_rect(Rect2(-14, -8, 28, 16), Color("#726f84"))
			draw_rect(Rect2(surface.end.x - 19, -5, 14, 10), Color("#cba477"))

func _crates(area: Rect2) -> void:
	var cols := maxi(1, roundi(area.size.x / 72.0))
	var rows := maxi(1, roundi(area.size.y / 72.0))
	var cell := area.size / Vector2(cols, rows)
	for row in rows:
		for col in cols:
			var box := Rect2(area.position + Vector2(col, row) * cell, cell).grow(-2)
			draw_rect(box, Color("#543849"))
			draw_rect(box.grow(-3), Color("#ae7358") if (col + row) % 2 else Color("#bc8962"))
			for i in [1, 2, 3]:
				draw_rect(Rect2(box.position.x + 4, box.position.y + roundf(box.size.y * i / 4.0), box.size.x - 8, 2), Color("#89544b"))
			for x in [box.position.x + 6, box.end.x - 12]:
				draw_rect(Rect2(x, box.position.y, 6, box.size.y), Color("#463548"))
				draw_rect(Rect2(x + 1, box.position.y, 2, box.size.y), Color("#766073"))
			draw_rect(Rect2(box.get_center().x - 8, box.position.y + 7, 16, 10), Color("#f0c998"))
			for i in [0, 3, 5, 9]:
				draw_rect(Rect2(box.get_center().x - 5 + i, box.position.y + 9, 1, 6), Color("#634255"))

func _office(area: Rect2) -> void:
	draw_rect(area.grow(-6), Color("#492f46"))
	draw_rect(area.grow(-9), Color("#63374d"))
	for x in [-87, -60, -33]:
		for y in [-21, -3, 15]:
			draw_rect(Rect2(x, y, 22, 14), Color("#283042"))
			draw_rect(Rect2(x, y, 21, 11), Color("#86bc94"))
			draw_rect(Rect2(x + 8, y, 5, 11), Color("#ffdc99"))
	draw_rect(Rect2(15, -24, 66, 34), Color("#211e35"))
	draw_rect(Rect2(19, -20, 58, 25), Color("#396679"))
	for i in [0, 1, 2]:
		draw_rect(Rect2(23, -16 + i * 6, 32 - i * 7, 2), Color("#85f1d7"))
	draw_rect(Rect2(24, 13, 48, 12), Color("#292337"))
	for i in 7:
		draw_rect(Rect2(28 + i * 6, 16, 4, 6), Color("#95849c"))

func _storage(area: Rect2, base: Color) -> void:
	var columns := maxi(2, floori(area.size.x / 47.0))
	for i in columns:
		var left := roundf(area.size.x * i / columns)
		var right := roundf(area.size.x * (i + 1) / columns)
		var door := Rect2(area.position + Vector2(left + 2, 5), Vector2(right - left - 4, area.size.y - 10))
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
	var cabin := Rect2(top.position.x + roundf(top.size.x * 0.30), top.position.y + 4, roundf(top.size.x * 0.39), top.size.y - 8)
	draw_rect(cabin, Color("#2a394d"))
	draw_rect(cabin.grow(-4), Color("#688191"))
	draw_rect(Rect2(cabin.position.x + 8, cabin.position.y + 3, cabin.size.x - 22, cabin.size.y - 6), Color("#9e6576"))
	for y in [area.position.y, area.end.y - 6]:
		for x in [-72, 48]:
			draw_rect(Rect2(x, y, 24, 6), Color("#181c31"))
	for y in [-21, 15]:
		draw_rect(Rect2(44, y, 36, 5), Color("#804460"))
		draw_rect(Rect2(44, y, 36, 2), Color("#eda891"))
	for x in [-76, -70, -64]:
		draw_rect(Rect2(x, -18, 3, 36), Color("#673954"))
	for y in [top.position.y + 7, top.end.y - 10]:
		draw_rect(Rect2(top.end.x - 8, y, 5, 3), Color("#f1daae"))
		draw_rect(Rect2(top.position.x + 3, y, 5, 3), Color("#ee8a93"))
