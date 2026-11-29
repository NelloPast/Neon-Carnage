@tool
extends Node2D

const FLOOR := Rect2(-980, -680, 1960, 1360)
const SECTORS: Array[Rect2] = [
	Rect2(-750, -680, 440, 350), Rect2(310, -680, 440, 350),
	Rect2(-750, 280, 390, 400), Rect2(360, 280, 390, 400),
]
const TEAL := Color("#73e2d0")
const AMBER := Color("#e8af60")
const PINK := Color("#fc6c9f")

func _draw() -> void:
	draw_rect(Rect2(-1120, -820, 2240, 1640), Color("#090c16"))
	draw_rect(FLOOR, Color("#182031"))
	for y in range(-680, 680, 40):
		for x in range(-980, 980, 40):
			var light := float(posmod(x * 31 + y * 13 + x * y, 129)) / 129.0
			draw_rect(Rect2(x, y, 40, 40), Color("#28364a").lerp(Color("#323c50"), light))
	for i in SECTORS.size():
		var sector := SECTORS[i]
		var tint: Color = [Color("#315066"), Color("#51405d"), Color("#514641"), Color("#3d4960")][i]
		draw_rect(sector, Color(tint, 0.69))
	for y in range(-680, 681, 40):
		draw_line(Vector2(-980, y), Vector2(980, y), Color("#20293d"), 1)
	for x in range(-980, 981, 40):
		draw_line(Vector2(x, -680), Vector2(x, 680), Color("#20293d"), 1)

	for x in range(-955, 950, 60):
		draw_rect(Rect2(x, 56, 31, 3), Color(AMBER, 0.42))
		draw_rect(Rect2(x, -57, 31, 3), Color(AMBER, 0.30))
	for y in range(-640, 625, 64):
		draw_rect(Rect2(-21, y, 3, 29), Color(TEAL, 0.28))
		draw_rect(Rect2(21, y, 3, 29), Color(TEAL, 0.28))
	for x in [-510, 590]:
		_threshold(Vector2(x, -320))
	for x in [-505, 580]:
		_threshold(Vector2(x, 270))

	_bay(Rect2(-718, 480, 302, 180))
	_bay(Rect2(-960, -600, 158, 358))
	_bay(Rect2(800, 324, 152, 306))
	for i in 7:
		var x := -708 + i * 42
		draw_rect(Rect2(x, 649, 19, 5), Color(AMBER, 0.70))

	var font := ThemeDB.fallback_font
	_sign(font, Vector2(-728, -620), "01   RECEIVING", TEAL)
	_sign(font, Vector2(332, -620), "02   STAFF OFFICE", PINK)
	_sign(font, Vector2(-724, 639), "03   LOADING DOCK", AMBER)
	_sign(font, Vector2(382, 620), "04   BULK STORAGE", TEAL)
	_sign(font, Vector2(-130, 12), "CENTRAL AISLE", AMBER)

	for point in [Vector2(-706,-576), Vector2(694,-576), Vector2(-712,548), Vector2(694,550), Vector2(-850,0), Vector2(850,0), Vector2(0,-536), Vector2(0,540)]:
		var color := TEAL if point.x < 0 else PINK
		_lamp(point, color)
	for x in range(-930, 960, 120):
		draw_rect(Rect2(x, 710, 56, 4), Color("#1c2c3f"))
		draw_rect(Rect2(x, -725, 56, 4), Color("#1c2c3f"))

func _threshold(center: Vector2) -> void:
	draw_rect(Rect2(center - Vector2(57, 12), Vector2(114, 24)), Color("#263848"))
	for x in range(-52, 53, 13):
		draw_line(center + Vector2(x - 4, 8), center + Vector2(x + 4, -8), Color(AMBER, 0.62), 2)

func _bay(area: Rect2) -> void:
	draw_rect(area, Color("#171e2d"))
	draw_rect(area, Color(AMBER, 0.52), false, 2)
	for y in range(int(area.position.y) + 20, int(area.end.y) - 8, 23):
		draw_rect(Rect2(area.position.x + 7, y, 5, 11), Color(AMBER, 0.38))

func _sign(font: Font, pos: Vector2, value: String, color: Color) -> void:
	draw_string(font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color(color, 0.72))
	draw_line(pos + Vector2(0, 8), pos + Vector2(103, 8), Color(color, 0.48), 2)

func _lamp(pos: Vector2, color: Color) -> void:
	for radius in range(110, 10, -8):
		draw_circle(pos, radius, Color(color, 0.012 + float(110 - radius) * 0.00028))
	draw_rect(Rect2(pos - Vector2(18, 4), Vector2(36, 8)), Color("#172032"))
	draw_rect(Rect2(pos - Vector2(13, 2), Vector2(26, 4)), color)
