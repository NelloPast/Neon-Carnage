@tool
extends Node2D

const BOUNDS := Rect2(-1080, -648, 2160, 1296)
const ROOMS: Array[Rect2] = [
	Rect2(-1056, 12, 624, 612), Rect2(-1056, -624, 624, 612),
	Rect2(-408, -624, 816, 1248),
	Rect2(432, 12, 624, 612), Rect2(432, -624, 624, 612),
]
const PASSAGES: Array[Rect2] = [
	Rect2(-432, -396, 24, 168), Rect2(-432, 228, 24, 168),
	Rect2(408, -396, 24, 168), Rect2(408, 228, 24, 168),
	Rect2(-880, -12, 168, 24), Rect2(650, -12, 168, 24),
]
const EXIT := Vector2(948, -522)
const FLOORS: Array[Color] = [
	Color("#4e5159"), Color("#475a52"), Color("#4c4e60"),
	Color("#48495c"), Color("#7d505c"),
]
const INK := Color("#181c31")
const MINT := Color("#79cfca")
const AMBER := Color("#e5aa73")

var exit_open := false

func set_exit_open(enabled: bool) -> void:
	exit_open = enabled
	queue_redraw()

func _draw() -> void:
	draw_rect(BOUNDS.grow(110), Color("#221b37"))
	draw_rect(BOUNDS.grow(30), Color("#302b48"))
	draw_rect(BOUNDS, INK)
	for i in ROOMS.size():
		if i == 4:
			_office_floor(ROOMS[i])
		else:
			_concrete(ROOMS[i], FLOORS[i])
	_garage()
	_light_pool(Vector2(-1018, 491), Color("#f68c81"))
	_light_pool(Vector2(-499, 96), Color("#edaf75"))
	_light_pool(Vector2(-70, -505), Color("#75dacf"))
	_light_pool(Vector2(327, 491), Color("#f680b5"))
	_light_pool(Vector2(913, -537), Color("#f0a780"))
	_mark_bay(Rect2(-1008, -489, 247, 301), MINT)
	_mark_bay(Rect2(674, -425, 312, 150), AMBER)
	_mark_bay(Rect2(-320, 52, 218, 112), MINT)
	for passage in PASSAGES:
		_threshold(passage)
	_exit_door()
	for x in [-358, -142, 135, 354]:
		for y in [-590, 586]:
			draw_rect(Rect2(x - 15, y - 5, 30, 10), INK)
			draw_rect(Rect2(x - 9, y - 1, 18, 3), MINT)

func _threshold(passage: Rect2) -> void:
	var horizontal := passage.size.x > passage.size.y
	var half_span := maxf(passage.size.x, passage.size.y) * 0.5
	draw_set_transform(passage.get_center(), PI * 0.5 if horizontal else 0.0)
	draw_rect(Rect2(-12, -half_span, 24, half_span * 2.0), Color("#514b57"))
	for x in [-12, 9]:
		draw_rect(Rect2(x, -half_span, 3, half_span * 2.0), Color("#766674"))
	for y in [-half_span, half_span - 9.0]:
		draw_rect(Rect2(-15, y, 30, 9), INK)
		draw_rect(Rect2(-12, y + 3, 24, 2), Color("#a88b85"))
	draw_set_transform(Vector2.ZERO)

func _concrete(area: Rect2, base: Color) -> void:
	draw_rect(area, base)
	draw_rect(area.grow(-13), base.lightened(0.13), false, 2.0)
	for y in range(int(area.position.y) + 52, int(area.end.y) - 13, 52):
		draw_rect(Rect2(area.position.x + 14, y, area.size.x - 28, 2), base.darkened(0.20))
	for x in range(int(area.position.x) + 73, int(area.end.x) - 13, 73):
		draw_rect(Rect2(x, area.position.y + 14, 2, area.size.y - 28), base.darkened(0.16))
		for y in range(int(area.position.y) + 27, int(area.end.y) - 13, 104):
			var wear := posmod(x * 13 + y * 7, 17)
			if wear < 6:
				draw_rect(Rect2(x + 10, y, 10 + wear, 2), base.lightened(0.19))
				draw_rect(Rect2(x + 12, y + 3, 8, 2), base.lightened(0.10))

func _garage() -> void:
	_mark_bay(Rect2(-918, 451, 227, 132), AMBER)
	for x in [-842, -768]:
		for y in range(531, 602, 11):
			draw_rect(Rect2(x, y, 9, 6), Color("#26273590"))
	draw_rect(Rect2(-992, 606, 275, 16), Color("#262738"))
	for x in range(-982, -728, 13):
		draw_rect(Rect2(x, 609, 8, 6), Color("#aa7962"))
	draw_rect(Rect2(-1035, 463, 33, 54), Color("#292840"))
	draw_rect(Rect2(-1031, 467, 25, 4), Color("#a68068"))

func _office_floor(area: Rect2) -> void:
	var wood := FLOORS[4]
	draw_rect(area, wood)
	for row in int(area.size.y / 30.0):
		var y := area.position.y + row * 30.0
		draw_rect(Rect2(area.position.x, y, area.size.x, 2), wood.darkened(0.23))
		for x in range(52 + (row % 3) * 45, int(area.size.x), 136):
			draw_rect(Rect2(area.position.x + x, y, 2, 30), wood.darkened(0.16))
	var rug := Rect2(679, -424, 302, 171)
	draw_rect(rug, Color("#4c2b43"))
	draw_rect(rug.grow(-6), Color("#b67480"), false, 2.0)
	draw_rect(rug.grow(-12), Color("#73394e"), false, 2.0)

func _light_pool(at: Vector2, tint: Color) -> void:
	for step in 8:
		var span := 14.0 + step * 10.0
		draw_rect(Rect2(at.x - span, at.y + step * 12.0, span * 2.0, 12.0), Color(tint, 0.23 - step * 0.023))
	draw_rect(Rect2(at - Vector2(18, 5), Vector2(36, 10)), INK)
	draw_rect(Rect2(at - Vector2(14, 2), Vector2(28, 4)), tint)

func _mark_bay(area: Rect2, tint: Color) -> void:
	var paint := Color(tint, 0.49)
	for y in [area.position.y, area.end.y]:
		draw_rect(Rect2(area.position.x, y, 32, 3), paint)
		draw_rect(Rect2(area.end.x - 32, y, 32, 3), paint)
	for x in [area.position.x, area.end.x - 3]:
		draw_rect(Rect2(x, area.position.y, 3, 26), paint)
		draw_rect(Rect2(x, area.end.y - 23, 3, 26), paint)

func _exit_door() -> void:
	var light := Color("#9ff2b6") if exit_open else Color("#dc798c")
	draw_rect(Rect2(EXIT - Vector2(44, 37), Vector2(88, 74)), INK)
	draw_rect(Rect2(EXIT - Vector2(38, 31), Vector2(76, 62)), Color("#586077"))
	draw_rect(Rect2(EXIT - Vector2(33, 25), Vector2(66, 46)), Color("#38364c"))
	draw_rect(Rect2(EXIT + Vector2(-27, 8), Vector2(54, 4)), Color("#948b9a"))
	draw_rect(Rect2(EXIT + Vector2(-33, 25), Vector2(66, 4)), light)
