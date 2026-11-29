@tool
extends StaticBody2D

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
	var size := rect.size
	var face := Rect2(-size / 2, size)
	draw_rect(Rect2(face.position + Vector2(7, 11), size), Color(0.02, 0.03, 0.08, 0.60))
	match kind:
		0: _draw_wall(face)
		1: _draw_crate(face)
		2: _draw_rack(face)
		4: _draw_desk(face)
		5: _draw_forklift(face)

func _draw_wall(face: Rect2) -> void:
	draw_rect(face, Color("#14192a"))
	draw_rect(face.grow(-2), Color("#39485d"))
	draw_rect(Rect2(face.position + Vector2(2, 2), Vector2(face.size.x - 4, 3)), Color("#76829a"))
	if face.size.x > face.size.y:
		for x in range(int(face.position.x) + 16, int(face.end.x) - 8, 52):
			draw_rect(Rect2(x, face.end.y - 4, 25, 2), Color("#63b6b6"))
	else:
		for y in range(int(face.position.y) + 16, int(face.end.y) - 8, 52):
			draw_rect(Rect2(face.end.x - 4, y, 2, 25), Color("#63b6b6"))

func _draw_crate(face: Rect2) -> void:
	draw_rect(face, Color("#30243b"))
	draw_rect(face.grow(-3), Color("#815247"))
	draw_rect(face.grow(-9), Color("#58404a"))
	for x in range(int(face.position.x) + 16, int(face.end.x) - 8, 12):
		draw_line(Vector2(x, face.position.y + 9), Vector2(x, face.end.y - 9), Color("#694953"), 2)
	draw_line(face.position + Vector2(8, 7), face.end - Vector2(8, 7), Color("#a16e56"), 4)
	draw_rect(Rect2(face.end - Vector2(24, 17), Vector2(15, 8)), Color("#d5ad76"))

func _draw_rack(face: Rect2) -> void:
	draw_rect(face, Color("#17263c"))
	draw_rect(face.grow(-3), Color("#3d6974"))
	for x in range(int(face.position.x) + 8, int(face.end.x) - 5, 22):
		draw_rect(Rect2(x, face.position.y + 6, 15, face.size.y - 12), Color("#637f78"))
	draw_rect(Rect2(face.position, Vector2(face.size.x, 3)), Color("#72cbc6"))
	draw_rect(Rect2(Vector2(face.position.x, face.end.y - 4), Vector2(face.size.x, 4)), Color("#22324a"))

func _draw_barrel() -> void:
	draw_circle(Vector2(5, 7), 24, Color(0.02, 0.03, 0.08, 0.60))
	draw_circle(Vector2.ZERO, 23, Color("#2c263b"))
	draw_circle(Vector2.ZERO, 20, Color("#a05760"))
	draw_circle(Vector2.ZERO, 16, Color("#704252"))
	draw_arc(Vector2.ZERO, 17, 2.9, 5.8, 20, Color("#ec9c88"), 2, true)
	draw_circle(Vector2(6, -5), 3, Color("#d49a83"))

func _draw_desk(face: Rect2) -> void:
	draw_rect(face, Color("#25263b"))
	draw_rect(face.grow(-3), Color("#78607a"))
	draw_rect(Rect2(face.position + Vector2(7, 6), Vector2(face.size.x - 14, 3)), Color("#ac859b"))
	var screen := Rect2(face.position + Vector2(16, 11), Vector2(26, 17))
	draw_rect(screen, Color("#172538"))
	draw_rect(screen.grow(-4), Color("#85e5d4"))
	draw_rect(Rect2(face.end - Vector2(38, 29), Vector2(22, 18)), Color("#d3bcaa"))
	draw_rect(Rect2(face.end - Vector2(35, 24), Vector2(14, 2)), Color("#987b81"))

func _draw_forklift(face: Rect2) -> void:
	draw_rect(face, Color("#242638"))
	draw_rect(face.grow(-5), Color("#ab7445"))
	draw_rect(Rect2(-26, -face.size.y / 2 + 6, 52, face.size.y - 12), Color("#d5a457"))
	draw_rect(Rect2(-19, -16, 30, 32), Color("#383749"))
	draw_rect(Rect2(12, -12, 6, 24), Color("#232635"))
	for y in [-18, 12]:
		draw_rect(Rect2(face.end.x - 9, y, 9, 6), Color("#ddd0a1"))
