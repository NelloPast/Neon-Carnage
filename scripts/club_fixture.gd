@tool
extends StaticBody2D

enum Kind { WALL, BAR, SOFA, TABLE, DECK, SPEAKER, SERVICE, CAR }

const INK := Color("#27203b")
const PINK := Color("#df8aae")
const TEAL := Color("#8bdccf")
const CREAM := Color("#ebc299")
const SHADOW := Color("#221b37", 0.53)

@export var kind := Kind.WALL:
	set(value):
		kind = value
		queue_redraw()

func _draw() -> void:
	var collider := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collider == null or not collider.shape is RectangleShape2D:
		return
	var face := Rect2(-collider.shape.size * 0.5, collider.shape.size)
	draw_rect(Rect2(face.position + Vector2(5, 7), face.size), SHADOW)
	draw_rect(face, INK)
	var area := face.grow(-3)
	match kind:
		Kind.WALL: _wall(area)
		Kind.BAR: _bar(area)
		Kind.SOFA: _sofa(area)
		Kind.TABLE: _table(area)
		Kind.DECK: _deck(area)
		Kind.SPEAKER: _speaker(area)
		Kind.SERVICE: _service(area)
		Kind.CAR: _car(area)

func _wall(area: Rect2) -> void:
	draw_rect(area, Color("#6a5a80"))
	draw_rect(Rect2(area.position, area.size - Vector2(4, 6)), Color("#8b759d"))
	_top_edge(area, Color("#b899b6"))
	if area.size.x > area.size.y:
		for x in range(int(area.position.x) + 35, int(area.end.x) - 6, 70):
			draw_rect(Rect2(x, area.position.y + 3, 2, area.size.y - 6), Color("#655676"))
	else:
		for y in range(int(area.position.y) + 28, int(area.end.y) - 5, 62):
			draw_rect(Rect2(area.position.x + 2, y, area.size.x - 4, 2), Color("#685777"))

func _bar(area: Rect2) -> void:
	draw_rect(area, Color("#82516e"))
	_top_edge(area, PINK)
	draw_rect(Rect2(area.position.x + 4, area.end.y - 7, area.size.x - 8, 3), Color("#be839c"))
	if area.size.x > area.size.y:
		var mat := Rect2(area.position + Vector2(12, 9), Vector2(area.size.x * 0.55, area.size.y - 21))
		draw_rect(mat, Color("#64455d"))
		for i in 7:
			var at := mat.position + Vector2(8 + i * 10, 4)
			var glass := CREAM if i % 2 == 0 else TEAL
			draw_rect(Rect2(at, Vector2(5, 9 + i % 3)), glass.darkened(0.27))
			draw_rect(Rect2(at + Vector2(1, 0), Vector2(3, 3)), glass)
		_till(Vector2(area.end.x - 37, area.position.y + 9))
	else:
		for y in range(int(area.position.y) + 9, int(area.end.y) - 14, 17):
			draw_rect(Rect2(area.position.x + 7, y, 11, 6), Color("#b6758d"))
			draw_rect(Rect2(area.position.x + 9, y + 1, 5, 3), CREAM)

func _till(at: Vector2) -> void:
	draw_rect(Rect2(at, Vector2(23, 18)), INK)
	draw_rect(Rect2(at + Vector2(2, 2), Vector2(19, 13)), Color("#787087"))
	draw_rect(Rect2(at + Vector2(4, 4), Vector2(14, 3)), TEAL)
	for x in range(5, 19, 4):
		draw_rect(Rect2(at + Vector2(x, 10), Vector2(2, 3)), CREAM)

func _sofa(area: Rect2) -> void:
	draw_rect(area, Color("#a35479"))
	_top_edge(area, Color("#d689a4"))
	draw_rect(Rect2(area.position.x + 4, area.position.y + 6, area.size.x - 8, 8), Color("#663e62"))
	draw_rect(Rect2(area.position + Vector2(8, 15), area.size - Vector2(16, 20)), Color("#cc7494"))
	var count := maxi(2, floori(area.size.x / 34.0))
	for i in range(1, count):
		var x := area.position.x + roundf(area.size.x * float(i) / count) - 1
		draw_rect(Rect2(x, area.position.y + 15, 2, area.size.y - 20), Color("#9c5279"))
	draw_rect(Rect2(area.position.x + 7, area.end.y - 6, area.size.x - 14, 2), Color("#e49ab2"))

func _table(area: Rect2) -> void:
	draw_rect(area, Color("#987d8e"))
	_top_edge(area, Color("#d1a1af"))
	draw_rect(Rect2(area.position.x + 4, area.end.y - 6, area.size.x - 8, 3), Color("#6d576e"))
	var at := area.get_center()
	draw_rect(Rect2(at - Vector2(9, 6), Vector2(12, 9)), Color("#69566d"))
	draw_rect(Rect2(at - Vector2(7, 5), Vector2(8, 6)), CREAM)
	draw_rect(Rect2(at + Vector2(10, -5), Vector2(5, 7)), Color("#6a9c9b"))
	draw_rect(Rect2(at + Vector2(11, -5), Vector2(3, 2)), TEAL)

func _deck(area: Rect2) -> void:
	draw_rect(area, Color("#695775"))
	_top_edge(area, PINK)
	var radius := floorf(minf(area.size.x * 0.135, area.size.y * 0.32))
	var spacing := roundf(area.size.x * 0.29)
	for side in [-1, 1]:
		var platter := area.get_center() + Vector2(side * spacing, 0)
		draw_circle(platter, radius, INK)
		draw_circle(platter, radius - 3, Color("#504565"))
		draw_circle(platter, roundf(radius * 0.38), Color("#bd77a6"))
		draw_rect(Rect2(platter - Vector2(2, 2), Vector2(4, 4)), CREAM)
	var tracks := 2 if area.size.x >= 120 else 1
	for i in range(-tracks, tracks + 1):
		var x := i * 7
		draw_rect(Rect2(x - 1, -12, 2, 24), INK)
		draw_rect(Rect2(x - 2, -8 + posmod(i * 5, 12), 4, 5), TEAL)

func _speaker(area: Rect2) -> void:
	draw_rect(area, Color("#524663"))
	_top_edge(area, Color("#887195"))
	var diameter := minf(area.size.x, area.size.y * 0.5)
	for y in [-0.24, 0.24]:
		var at := area.get_center() + Vector2(0, roundf(area.size.y * y))
		draw_circle(at, diameter * 0.36, INK)
		draw_circle(at, diameter * 0.25, Color("#766587"))
		draw_circle(at, diameter * 0.12, Color("#4c405e"))

func _service(area: Rect2) -> void:
	draw_rect(area, Color("#687789"))
	_top_edge(area, TEAL)
	draw_rect(Rect2(area.position.x + 5, area.end.y - 6, area.size.x - 10, 3), Color("#4b596c"))
	var doors := maxi(1, roundi(area.size.x / 30.0))
	for i in doors:
		var left := roundf(area.size.x * i / doors)
		var right := roundf(area.size.x * (i + 1) / doors)
		if i > 0:
			draw_rect(Rect2(area.position + Vector2(left - 1, 6), Vector2(2, area.size.y - 14)), Color("#526478"))
		var handle := roundf((left + right) * 0.5) - 5
		draw_rect(Rect2(area.position + Vector2(handle, 8), Vector2(10, 2)), Color("#a9acb4"))

func _car(area: Rect2) -> void:
	var center := area.get_center()
	for x in [-48, 48]:
		for side in [-1, 1]:
			draw_rect(Rect2(center + Vector2(x, side * 28) - Vector2(11, 5), Vector2(22, 10)), INK)
	var shell := area.grow(-3)
	draw_rect(shell, Color("#764667"))
	_top_edge(shell, Color("#de8d9c"))
	draw_rect(Rect2(shell.position.x + 5, shell.end.y - 6, shell.size.x - 10, 3), Color("#533a56"))
	var glass := Rect2(center - Vector2(40, 23), Vector2(86, 46))
	draw_rect(glass, INK)
	draw_rect(glass.grow(-3), Color("#55738a"))
	draw_rect(Rect2(center - Vector2(21, 19), Vector2(49, 38)), Color("#a05c76"))
	draw_rect(Rect2(center - Vector2(18, 19), Vector2(43, 3)), Color("#d88aa2"))
	draw_rect(Rect2(center + Vector2(31, -15), Vector2(8, 4)), Color("#91c7ca"))
	for y in [-22, 16]:
		draw_rect(Rect2(shell.end.x - 5, y, 5, 8), CREAM)
		draw_rect(Rect2(shell.position.x, y, 5, 8), PINK)
	draw_rect(Rect2(shell.end.x - 3, -10, 4, 20), Color("#594f64"))

func _top_edge(area: Rect2, color: Color) -> void:
	draw_rect(Rect2(area.position, Vector2(area.size.x, 3)), color)
