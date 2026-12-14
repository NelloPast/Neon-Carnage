@tool
extends StaticBody2D

enum Kind { WALL, CRATE, RACK, BARREL, DESK, FORKLIFT }
enum Finish { RANGE, WORKSHOP, SERVICE, LOADING }

const INK := Color("#272030")
const PAPER := Color("#ebd5aa")
const OCHRE := Color("#e6a85c")
const BOLT := Color("#383046")
const SHADOW := Color("#252037", 0.43)
const WALL_TOP: Array[Color] = [Color("#71908e"), Color("#9581a4"), Color("#78a394"), Color("#9f849f")]
const WALL_SIDE: Array[Color] = [Color("#4b616b"), Color("#5e526f"), Color("#476a70"), Color("#654b6e")]

@export var kind := Kind.WALL:
	set(value):
		kind = value
		queue_redraw()

@export var finish := Finish.RANGE:
	set(value):
		finish = value
		queue_redraw()

func _draw() -> void:
	var collider := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collider == null or collider.shape == null:
		return
	if kind == Kind.BARREL:
		_draw_barrel()
		return
	var shape := collider.shape as RectangleShape2D
	if shape == null:
		return
	var face := Rect2(collider.position - shape.size * 0.5, shape.size)
	draw_rect(Rect2(face.position + Vector2(5, 7), face.size), SHADOW)
	match kind:
		Kind.WALL: _draw_wall(face)
		Kind.CRATE: _draw_crate(face)
		Kind.RACK: _draw_rack(face)
		Kind.DESK: _draw_desk(face)
		Kind.FORKLIFT: _draw_forklift(face)

func _draw_wall(face: Rect2) -> void:
	var top := WALL_TOP[finish]
	var side := WALL_SIDE[finish]
	var inner := face.grow(-2)
	draw_rect(face, INK)
	draw_rect(inner, side)
	var cap := Rect2(inner.position, inner.size - Vector2(2, 7))
	draw_rect(cap, top)
	draw_rect(Rect2(cap.position, Vector2(cap.size.x, 2)), top.lightened(0.25))
	draw_rect(Rect2(cap.position + Vector2(0, 2), Vector2(2, cap.size.y - 2)), top.lightened(0.15))
	draw_rect(Rect2(cap.position.x, cap.end.y - 2, cap.size.x, 2), side.darkened(0.13))

	if face.size.x > face.size.y:
		for x in range(int(cap.position.x) + 62, int(cap.end.x) - 25, 88):
			draw_rect(Rect2(x, cap.position.y + 3, 2, cap.size.y - 5), side)
			draw_rect(Rect2(x - 20, face.end.y - 5, 34, 2), side.lightened(0.08))
			if x % 3 == 0:
				draw_rect(Rect2(x + 6, cap.position.y + 5, 19, 2), top.lightened(0.15))
	else:
		for y in range(int(cap.position.y) + 33, int(cap.end.y) - 25, 64):
			draw_rect(Rect2(cap.position.x + 3, y, cap.size.x - 5, 2), side)
			draw_rect(Rect2(cap.end.x - 6, y + 7, 3, 18), top.darkened(0.11))
	if finish == Finish.LOADING and face.size.x < 220 and face.size.y < 330:
		for at in [face.position + Vector2(5, 6), face.end - Vector2(10, 13)]:
			draw_rect(Rect2(at, Vector2(5, 6)), Color("#e2a564"))
			draw_rect(Rect2(at + Vector2(2, 2), Vector2(2, 2)), BOLT)

func _draw_crate(face: Rect2) -> void:
	if finish == Finish.WORKSHOP or finish == Finish.SERVICE:
		_transit_case(face)
		return

	draw_rect(face, INK)
	var box := face.grow(-3)
	draw_rect(box, Color("#8e594f"))
	var top := Rect2(box.position, box.size - Vector2(0, 8))
	draw_rect(top, Color("#bb8661"))
	for x in range(int(top.position.x) + 18, int(top.end.x) - 5, 18):
		draw_rect(Rect2(x, top.position.y + 2, 2, top.size.y - 4), Color("#965a51"))
		draw_rect(Rect2(x + 2, top.position.y + 5, 2, top.size.y * 0.48), Color("#cc986b"))
	for y in [top.position.y + 3, top.end.y - 7]:
		draw_rect(Rect2(top.position.x + 3, y, top.size.x - 6, 5), Color("#e0ae77"))
		draw_rect(Rect2(top.position.x + 7, y + 4, top.size.x - 14, 1), Color("#8a5a51"))
	if finish == Finish.LOADING:
		for x in [top.position.x + 13, top.end.x - 18]:
			draw_rect(Rect2(x, box.position.y, 5, box.size.y), Color("#56516a"))
			draw_rect(Rect2(x + 1, top.position.y + 2, 2, top.size.y - 2), Color("#8b7581"))
	draw_rect(Rect2(box.position.x + 3, box.end.y - 6, box.size.x - 6, 2), Color("#695064"))
	_label(Rect2(box.position + Vector2(23, 13), Vector2(23, 13)))

func _transit_case(face: Rect2) -> void:
	var box := face.grow(-3)
	var top := Rect2(box.position, box.size - Vector2(0, 8))
	var muted_green := Color("#747289") if finish == Finish.WORKSHOP else Color("#6d8e89")
	draw_rect(face, INK)
	draw_rect(box, muted_green.darkened(0.23))
	draw_rect(top, muted_green)
	draw_rect(Rect2(top.position + Vector2(3, 2), Vector2(top.size.x - 6, 2)), muted_green.lightened(0.27))
	draw_rect(top.grow(-7), muted_green.darkened(0.14), false, 2)
	draw_rect(Rect2(top.position.x + 15, top.end.y - 16, top.size.x - 30, 2), muted_green.lightened(0.09))
	for x in [box.position.x + 13, box.end.x - 19]:
		draw_rect(Rect2(x, top.end.y - 4, 6, 8), Color("#4d475c"))
		draw_rect(Rect2(x + 1, top.end.y - 3, 4, 2), Color("#c2b596"))
	var handle := Rect2(box.get_center().x - 12, box.end.y - 6, 24, 4)
	draw_rect(handle, INK)
	draw_rect(handle.grow(-1), Color("#8a889a"))
	_corners(top, 5)
	_label(Rect2(top.position + Vector2(14, 13), Vector2(20, 11)))

func _draw_rack(face: Rect2) -> void:
	var area := face.grow(-3)
	draw_rect(face, INK)
	draw_rect(area, Color("#474255"))
	for x in range(int(area.position.x) + 9, int(area.end.x) - 4, 10):
		draw_rect(Rect2(x, area.position.y + 2, 2, area.size.y - 4), Color("#5c5266"))
	var cargo := Rect2(area.position + Vector2(8, 6), area.size - Vector2(16, 12))
	_carton(Rect2(cargo.position, Vector2(cargo.size.x * 0.30, cargo.size.y - 3)), Color("#b68c6a"))
	_carton(Rect2(cargo.position + Vector2(cargo.size.x * 0.36, 2), Vector2(cargo.size.x * 0.24, cargo.size.y - 2)), Color("#c5a37a"))
	_carton(Rect2(cargo.position + Vector2(cargo.size.x * 0.68, 0), Vector2(cargo.size.x * 0.32, cargo.size.y - 5)), Color("#839b8b"))
	draw_rect(Rect2(area.position, Vector2(area.size.x, 3)), Color("#9bb9a7"))
	draw_rect(Rect2(area.position.x, area.end.y - 3, area.size.x, 3), Color("#71908d"))
	_corners(area, 4)

func _carton(area: Rect2, color: Color) -> void:
	draw_rect(area, color.darkened(0.34))
	var lid := Rect2(area.position.round(), area.size.round() - Vector2(2, 4))
	draw_rect(lid, color)
	draw_rect(Rect2(lid.position, Vector2(lid.size.x, 2)), color.lightened(0.19))
	draw_rect(Rect2(roundf(lid.get_center().x) - 1, lid.position.y + 2, 3, lid.size.y - 2), Color("#cab185"))
	draw_rect(Rect2(lid.position + Vector2(3, 4), Vector2(6, 3)), PAPER)

func _draw_barrel() -> void:
	_octagon(Vector2(4, 7), 23, SHADOW)
	_octagon(Vector2.ZERO, 21, INK)
	_octagon(Vector2(0, 1), 19, Color("#8d4d62"))
	_octagon(Vector2(0, -3), 17, Color("#c26c78"))
	_octagon(Vector2(0, -3), 14, Color("#9f5a6f"))
	draw_rect(Rect2(-10, -16, 15, 2), Color("#e49394"))
	draw_rect(Rect2(-6, 9, 18, 2), Color("#bf7587"))
	draw_rect(Rect2(5, -11, 6, 5), Color("#e7c391"))
	draw_rect(Rect2(6, -10, 4, 2), INK)
	draw_rect(Rect2(-14, 7, 2, 4), Color("#774456"))

func _octagon(at: Vector2, radius: int, color: Color) -> void:
	var cut := roundf(radius * 0.48)
	var points := PackedVector2Array([
		Vector2(-cut, -radius), Vector2(cut, -radius), Vector2(radius, -cut), Vector2(radius, cut),
		Vector2(cut, radius), Vector2(-cut, radius), Vector2(-radius, cut), Vector2(-radius, -cut),
	])
	for i in points.size():
		points[i] += at
	draw_colored_polygon(points, color)

func _draw_desk(face: Rect2) -> void:
	draw_rect(face, INK)
	var top := face.grow(-3)
	draw_rect(top, Color("#695268"))
	top.size.y -= 7
	var color := Color("#b18f78") if finish == Finish.RANGE else Color("#9f8f9f")
	draw_rect(top, color)
	draw_rect(Rect2(top.position, Vector2(top.size.x, 2)), color.lightened(0.36))
	draw_rect(Rect2(top.position.x, top.end.y - 3, top.size.x, 3), color.darkened(0.18))
	if finish == Finish.RANGE:
		var mat := Rect2(top.position + Vector2(11, 7), Vector2(52, top.size.y - 12))
		draw_rect(mat, Color("#555568"))
		draw_rect(mat.grow(-2), Color("#6c6879"))
		draw_rect(Rect2(mat.position + Vector2(9, 7), Vector2(22, 4)), Color("#c6ae8b"))
		draw_rect(Rect2(mat.position + Vector2(26, 11), Vector2(5, 7)), Color("#484357"))
	else:
		_console(top.position + Vector2(7, 6))
	var paper_at := Vector2(top.end.x - 27, top.position.y + 9)
	_label(Rect2(paper_at, Vector2(16, 17)))
	draw_rect(Rect2(paper_at + Vector2(14, -1), Vector2(2, 16)), Color("#b6755e"))

func _console(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(2, 2), Vector2(30, 17)), SHADOW)
	draw_rect(Rect2(at, Vector2(30, 17)), INK)
	draw_rect(Rect2(at + Vector2(2, 2), Vector2(26, 11)), Color("#767c89"))
	draw_rect(Rect2(at + Vector2(4, 3), Vector2(20, 9)), Color("#3d5863"))
	draw_rect(Rect2(at + Vector2(6, 5), Vector2(13, 2)), Color("#a7dfba"))
	draw_rect(Rect2(at + Vector2(6, 8), Vector2(9, 1)), Color("#76bca8"))
	draw_rect(Rect2(at + Vector2(25, 13), Vector2(2, 2)), Color("#e6a673"))
	draw_rect(Rect2(at + Vector2(5, 19), Vector2(24, 6)), Color("#777567"))
	for x in range(7, 26, 4):
		draw_rect(Rect2(at + Vector2(x, 20), Vector2(2, 3)), Color("#c2b295"))

func _draw_forklift(face: Rect2) -> void:
	var body := Rect2(face.position + Vector2(2, 7), Vector2(face.size.x - 24, face.size.y - 14))
	for y in [face.position.y + 1, face.end.y - 11]:
		for x in [body.position.x + 12, body.end.x - 20]:
			draw_rect(Rect2(x, y, 13, 10), INK)
			draw_rect(Rect2(x + 2, y + 2, 9, 6), Color("#56455c"))
	for y in [face.position.y + 14, face.end.y - 18]:
		var fork := Rect2(body.end.x - 1, y, 22, 4)
		draw_rect(fork.grow(1), INK)
		draw_rect(fork, Color("#a398a6"))
	draw_rect(body, INK)
	draw_rect(body.grow(-3), Color("#d49455"))
	draw_rect(Rect2(body.position + Vector2(5, 3), Vector2(body.size.x - 10, 4)), OCHRE.lightened(0.18))
	draw_rect(Rect2(body.position + Vector2(8, 12), Vector2(27, 20)), Color("#ba7853"))
	for x in range(int(body.position.x) + 12, int(body.position.x) + 31, 4):
		draw_rect(Rect2(x, body.position.y + 17, 2, 9), Color("#805764"))
	var cab := Rect2(body.position + Vector2(37, 8), Vector2(20, body.size.y - 16))
	draw_rect(cab, INK)
	draw_rect(cab.grow(-3), Color("#6d6278"))
	draw_rect(Rect2(cab.position + Vector2(4, 8), Vector2(7, 11)), Color("#8a8194"))
	draw_rect(Rect2(cab.position + Vector2(13, 7), Vector2(3, 13)), Color("#463852"))
	draw_rect(Rect2(body.end.x - 7, body.position.y + 1, 5, body.size.y - 2), Color("#5f526c"))
	draw_rect(Rect2(body.position + Vector2(1, 10), Vector2(3, 7)), Color("#f39a7d"))
	draw_rect(Rect2(body.position + Vector2(1, 26), Vector2(3, 7)), Color("#f39a7d"))

func _label(area: Rect2) -> void:
	draw_rect(Rect2(area.position + Vector2(1, 1), area.size), SHADOW)
	draw_rect(area, PAPER)
	draw_rect(Rect2(area.position + Vector2(3, 3), Vector2(area.size.x - 8, 2)), Color("#837664"))
	draw_rect(Rect2(area.position + Vector2(3, 7), Vector2(area.size.x - 10, 1)), Color("#9d907b"))
	if area.size.y > 14:
		draw_rect(Rect2(area.position + Vector2(3, 10), Vector2(area.size.x - 7, 1)), Color("#9d907b"))

func _corners(area: Rect2, inset: int) -> void:
	for x in [area.position.x + inset, area.end.x - inset - 2]:
		for y in [area.position.y + inset, area.end.y - inset - 2]:
			draw_rect(Rect2(x, y, 2, 2), BOLT)
