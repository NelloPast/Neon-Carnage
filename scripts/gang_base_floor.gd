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
	Rect2(-828, -12, 168, 24), Rect2(660, -12, 168, 24),
]
const EXIT := Vector2(960, -528)
const FLOORS: Array[Color] = [
	Color("#4e5159"), Color("#475a52"), Color("#4c4e60"),
	Color("#48495c"), Color("#7d505c"),
]
const INK := Color("#181c31")
const MINT := Color("#79cfca")
const AMBER := Color("#e5aa73")

var exit_open := false
var alarm := false

func _ready() -> void:
	if not Engine.is_editor_hint():
		get_parent().alert_changed.connect(_on_alert)

func _on_alert(active: bool) -> void:
	alarm = active
	queue_redraw()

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
	for x in [-696, 648]:
		_light_pool(Vector2(x, -612), MINT if x < 0 else AMBER)
	for x in [-192, 192]:
		_light_pool(Vector2(x, -612), MINT)
	_mark_bay(Rect2(-1020, -492, 264, 312), MINT)
	for x in [-192, 192]:
		_mark_bay(Rect2(x - 96, -408, 192, 216), AMBER)
	for x in [-204, 204]:
		_mark_bay(Rect2(x - 102, 66, 204, 108), MINT)
	_loading_zone()
	for passage in PASSAGES:
		_threshold(passage)
	_exit_door()
	for x in [-360, 360]:
		_fan(Vector2(x, 576))

func _loading_zone() -> void:
	for x in [-300, 288]:
		for y in range(-396, -216, 18):
			for i in 4:
				draw_rect(Rect2(x + i * 3, y + i * 3, 4, 5), Color("#e8ab68aa"))
	for y in [276, 420]:
		for x in range(-396, 388, 24):
			draw_rect(Rect2(x, y, 14, 3), Color("#88dbcf66"))

func _fan(at: Vector2) -> void:
	draw_set_transform(at)
	draw_rect(Rect2(-30, -30, 60, 60), INK)
	draw_rect(Rect2(-27, -27, 54, 54), Color("#747688"))
	draw_circle(Vector2.ZERO, 24, Color("#242339"))
	for i in 4:
		draw_set_transform(at, i * PI / 2)
		draw_rect(Rect2(3, -9, 15, 9), Color("#53596e"))
		draw_rect(Rect2(9, -12, 6, 3), Color("#53596e"))
	draw_set_transform(at)
	draw_circle(Vector2.ZERO, 6, INK)
	for y in range(-20, 21, 8):
		draw_rect(Rect2(-24, y, 48, 2), Color("#9495a7"))
	draw_set_transform(Vector2.ZERO)

func _threshold(passage: Rect2) -> void:
	var horizontal := passage.size.x > passage.size.y
	var half_span := maxf(passage.size.x, passage.size.y) * 0.5
	draw_set_transform(passage.get_center(), PI * 0.5 if horizontal else 0.0)
	draw_rect(Rect2(-12, -half_span, 24, half_span * 2.0), Color("#514b57"))
	for x in [-12, 9]:
		draw_rect(Rect2(x, -half_span, 3, half_span * 2.0), Color("#766674"))
	for y in [-half_span, half_span - 9.0]:
		draw_rect(Rect2(-15, y, 30, 9), INK)
		draw_rect(Rect2(-12, y + 3, 24, 2), Color("#ff495e") if alarm else MINT)
		var center := Vector2(0, y + 4)
		var tint := Color("#ff334c") if alarm else MINT
		for i in 5:
			draw_circle(center, 10 + i * 7, Color(tint, 0.095 if alarm else 0.035))
		draw_rect(Rect2(-9, y + 3, 18, 2), Color("#ffe4c5") if alarm else Color("#bcfff0"))
	draw_set_transform(Vector2.ZERO)

func _concrete(area: Rect2, base: Color) -> void:
	draw_rect(area, base)
	draw_rect(area.grow(-13), base.lightened(0.13), false, 2.0)
	var columns := 11 if area.size.x > 700 else 8
	var rows := 17 if area.size.y > 700 else 8
	var inner := area.grow(-14)
	for row in range(1, rows):
		var y := roundf(inner.position.y + inner.size.y * row / rows)
		draw_rect(Rect2(inner.position.x, y - 1, inner.size.x, 2), base.darkened(0.20))
	for col in range(1, columns):
		var x := roundf(inner.position.x + inner.size.x * col / columns)
		draw_rect(Rect2(x - 1, inner.position.y, 2, inner.size.y), base.darkened(0.16))

func _garage() -> void:
	_mark_bay(Rect2(-912, 444, 240, 120), AMBER)
	for y in [456, 540]:
		draw_rect(Rect2(-900, y, 216, 12), INK)
		draw_rect(Rect2(-897, y + 3, 210, 6), Color("#b57654"))
		for x in [-888, -720]:
			draw_rect(Rect2(x, y + 3, 24, 6), AMBER)
	for x in [-852, -756]:
		for y in range(564, 600, 9):
			draw_rect(Rect2(x, y, 12, 6), Color("#26273590"))
	draw_rect(Rect2(-924, 606, 264, 16), Color("#262738"))
	for x in range(-918, -666, 12):
		draw_rect(Rect2(x, 609, 6, 6), Color("#aa7962"))
	draw_rect(Rect2(-1035, 463, 33, 54), Color("#292840"))
	draw_rect(Rect2(-1031, 467, 25, 4), Color("#a68068"))

func _office_floor(area: Rect2) -> void:
	var wood := FLOORS[4]
	draw_rect(area, wood)
	for row in 18:
		var y := area.position.y + row * 34
		draw_rect(Rect2(area.position.x, y, area.size.x, 2), wood.darkened(0.23))
		for x in range(52 + (row % 3) * 45, int(area.size.x), 136):
			draw_rect(Rect2(area.position.x + x, y, 2, 34), wood.darkened(0.16))
	var rug := Rect2(648, -432, 336, 192)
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
	for y in [area.position.y, area.end.y - 3]:
		draw_rect(Rect2(area.position.x, y, 32, 3), paint)
		draw_rect(Rect2(area.end.x - 32, y, 32, 3), paint)
	for x in [area.position.x, area.end.x - 3]:
		draw_rect(Rect2(x, area.position.y, 3, 26), paint)
		draw_rect(Rect2(x, area.end.y - 26, 3, 26), paint)

func _exit_door() -> void:
	var light := Color("#9ff2b6") if exit_open else Color("#dc798c")
	draw_rect(Rect2(EXIT - Vector2(44, 37), Vector2(88, 74)), INK)
	draw_rect(Rect2(EXIT - Vector2(38, 31), Vector2(76, 62)), Color("#586077"))
	draw_rect(Rect2(EXIT - Vector2(33, 25), Vector2(66, 46)), Color("#38364c"))
	draw_rect(Rect2(EXIT + Vector2(-27, 8), Vector2(54, 4)), Color("#948b9a"))
	draw_rect(Rect2(EXIT + Vector2(-33, 25), Vector2(66, 4)), light)
