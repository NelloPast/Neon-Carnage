@tool
extends StaticBody2D

const INK := Color("#33253b")
const METAL := Color("#686c81")
const LIME := Color("#e2d396")

@export_enum("Wall", "Crate", "Rack", "Barrel", "Desk", "Forklift") var kind: int = 0:
	set(value):
		kind = value
		queue_redraw()

func _draw() -> void:
	var collider := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collider == null:
		return
	var rect := collider.shape as RectangleShape2D
	if rect == null:
		_draw_barrel()
		return
	var face := Rect2(-rect.size / 2.0, rect.size)
	var shadow := Color(0.16, 0.095, 0.21, 0.55)
	draw_rect(Rect2(face.position + Vector2(8, 10), face.size), shadow)
	draw_rect(Rect2(face.position + Vector2(4, 14), face.size - Vector2(0, 4)), Color(shadow, 0.22))
	match kind:
		0: _draw_wall(face)
		1: _draw_crate(face)
		2: _draw_rack(face)
		4: _draw_desk(face)
		5: _draw_forklift(face)

func _draw_wall(face: Rect2) -> void:
	draw_rect(face, INK)
	draw_rect(face.grow(-3), METAL)
	draw_rect(Rect2(face.position + Vector2(3, 3), Vector2(face.size.x - 6, 3)), Color("#b3acad"))
	if face.size.x > face.size.y:
		draw_rect(Rect2(face.position.x + 3, face.end.y - 8, face.size.x - 6, 5), Color("#515065"))
		for x in range(int(face.position.x) + 14, int(face.end.x) - 8, 26):
			draw_rect(Rect2(x, face.position.y + 6, 2, face.size.y - 13), Color("#535367"))
			if x % 3 == 0:
				draw_rect(Rect2(x + 2, face.position.y + 8, 8, 2), Color("#9d8d9b"))
	else:
		draw_rect(Rect2(face.end.x - 8, face.position.y + 3, 5, face.size.y - 6), Color("#514c64"))
		for y in range(int(face.position.y) + 14, int(face.end.y) - 8, 26):
			draw_rect(Rect2(face.position.x + 4, y, face.size.x - 11, 2), Color("#555368"))
			if y % 3 == 0:
				draw_rect(Rect2(face.position.x + 6, y + 4, 3, 8), Color("#9d8d9b"))

func _draw_crate(face: Rect2) -> void:
	draw_rect(face, INK)
	draw_rect(face.grow(-3), Color("#bd9372"))
	draw_rect(face.grow(-8), Color("#805960"))
	for y in range(int(face.position.y) + 10, int(face.end.y) - 9, 11):
		draw_rect(Rect2(face.position.x + 8, y, face.size.x - 16, 3), Color("#9c7464"))
	for tick in range(13):
		var dot := face.position + Vector2(8, 7).lerp(face.size - Vector2(14, 12), float(tick) / 12.0)
		draw_rect(Rect2(dot.round(), Vector2(8, 5)), Color("#c49971"))
	draw_rect(Rect2(face.end - Vector2(25, 20), Vector2(17, 11)), Color("#e2cc9d"))
	draw_rect(Rect2(face.end - Vector2(22, 16), Vector2(11, 2)), Color("#906f6c"))
	_bolts(face)

func _draw_rack(face: Rect2) -> void:
	draw_rect(face, INK)
	draw_rect(face.grow(-3), Color("#536d70"))
	for x in range(int(face.position.x) + 7, int(face.end.x) - 15, 20):
		draw_rect(Rect2(x, face.position.y + 8, 14, face.size.y - 15), Color("#b09d78"))
		draw_rect(Rect2(x + 3, face.position.y + 9, 8, 3), Color("#e1bc89"))
		draw_rect(Rect2(x, face.end.y - 10, 14, 3), Color("#78606a"))
	draw_rect(Rect2(face.position + Vector2(3, 3), Vector2(face.size.x - 6, 3)), Color("#a7c4ad"))
	draw_rect(Rect2(face.position.x + 3, face.end.y - 6, face.size.x - 6, 3), Color("#79a19c"))
	_bolts(face)

func _draw_barrel() -> void:
	draw_colored_polygon(_barrel_outline(Vector2(6, 8)), Color(0.16, 0.095, 0.21, 0.52))
	draw_colored_polygon(_barrel_outline(Vector2.ZERO), INK)
	draw_circle(Vector2.ZERO, 19, Color("#b46e79"))
	draw_circle(Vector2.ZERO, 14, Color("#804b67"))
	draw_rect(Rect2(-10, -14, 15, 3), Color("#e8a28a"))
	draw_rect(Rect2(4, -7, 6, 6), Color("#e0be97"))
	draw_rect(Rect2(6, -5, 2, 2), INK)

func _barrel_outline(offset: Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		offset + Vector2(-10, -22), offset + Vector2(10, -22),
		offset + Vector2(22, -10), offset + Vector2(22, 10),
		offset + Vector2(10, 22), offset + Vector2(-10, 22),
		offset + Vector2(-22, 10), offset + Vector2(-22, -10),
	])

func _draw_desk(face: Rect2) -> void:
	draw_rect(face, INK)
	draw_rect(face.grow(-3), Color("#b99c84"))
	draw_rect(Rect2(face.position + Vector2(4, 4), Vector2(face.size.x - 8, 4)), Color("#e2c4a5"))
	draw_rect(Rect2(face.position.x + 4, face.end.y - 10, face.size.x - 8, 5), Color("#906e77"))
	var screen := Rect2(face.position + Vector2(10, 10), Vector2(24, 17))
	draw_rect(Rect2(screen.position + Vector2(3, 3), screen.size), Color("#826272"))
	draw_rect(screen, INK)
	draw_rect(screen.grow(-4), Color("#90c9ad"))
	draw_rect(Rect2(screen.position + Vector2(7, 6), Vector2(10, 2)), Color("#c6e6ab"))
	draw_rect(Rect2(face.end - Vector2(28, 25), Vector2(17, 13)), Color("#ebddbb"))
	draw_rect(Rect2(face.end - Vector2(25, 21), Vector2(10, 2)), Color("#98888b"))
	draw_rect(Rect2(face.end - Vector2(25, 17), Vector2(8, 2)), Color("#98888b"))

func _draw_forklift(face: Rect2) -> void:
	draw_rect(face, INK)
	draw_rect(face.grow(-4), Color("#ba7f64"))
	draw_rect(Rect2(-26, -face.size.y / 2.0 + 6, 52, face.size.y - 12), Color("#d0ab73"))
	draw_rect(Rect2(-19, -16, 30, 32), Color("#514054"))
	draw_rect(Rect2(12, -12, 6, 24), Color("#332a45"))
	for y in [-18, 12]:
		draw_rect(Rect2(face.end.x - 13, y, 13, 6), LIME)

func _bolts(face: Rect2) -> void:
	for offset in [Vector2(5, 5), Vector2(face.size.x - 9, 5), Vector2(5, face.size.y - 9), face.size - Vector2(9, 9)]:
		draw_rect(Rect2(face.position + offset, Vector2(4, 4)), Color("#4e3b51"))
